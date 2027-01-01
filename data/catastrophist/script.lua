-- Freeciv - Copyright (C) 2007 - The Freeciv Project
--   This program is free software; you can redistribute it and/or modify
--   it under the terms of the GNU General Public License as published by
--   the Free Software Foundation; either version 2, or (at your option)
--   any later version.
--
--   This program is distributed in the hope that it will be useful,
--   but WITHOUT ANY WARRANTY; without even the implied warranty of
--   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
--   GNU General Public License for more details.

-- This file is for lua-functionality that is specific to a given
-- ruleset. When freeciv loads a ruleset, it also loads script
-- file called 'default.lua'. The one loaded if your ruleset
-- does not provide an override is default/default.lua.


-- Place Ruins at the location of the destroyed city.
-- The id of a player, city or unit as a whole number, for the names of
-- globals kept for each of them ("wicked_3"). The id itself is a floating
-- point number, and "wicked_3.0" cannot be read back from a saved game.
function id_of(thing)
  return math.floor(thing.id)
end

-- (Connected here so that it runs before all else in the turn; it is
-- defined at the end of this file.)
signal.connect("turn_begin", "rescue_lost_state")

function city_destroyed_callback(city, loser, destroyer)
  city.tile:create_extra("Ruins", NIL)
  city.tile:remove_extra("Maglev")
  city.tile:remove_extra("Railroad")
  -- continue processing
  return false
end

signal.connect("city_destroyed", "city_destroyed_callback")

-- Check if there is certain terrain in ANY CAdjacent tile.
function adjacent_to(tile, terrain_name)
  for adj_tile in tile:circle_iterate(1) do
    if adj_tile.id ~= tile.id then
      local adj_terr = adj_tile.terrain
      local adj_name = adj_terr:rule_name()
      if adj_name == terrain_name then
        return true
      end
    end
  end
  return false
end

-- Check if there is certain terrain in ALL CAdjacent tiles.
function surrounded_by(tile, terrain_name)
  for adj_tile in tile:circle_iterate(1) do
    if adj_tile.id ~= tile.id then
      local adj_terr = adj_tile.terrain
      local adj_name = adj_terr:rule_name()
      if adj_name ~= terrain_name then
        return false
      end
    end
  end
  return true
end

-- Add random labels to the map.
function place_map_labels()
  local rivers = 0
  local deeps = 0
  local oceans = 0
  local lakes = 0
  local swamps = 0
  local glaciers = 0
  local tundras = 0
  local deserts = 0
  local plains = 0
  local grasslands = 0
  local jungles = 0
  local forests = 0
  local hills = 0
  local mountains = 0

  local selected_river = 0
  local selected_deep = 0
  local selected_ocean = 0
  local selected_lake = 0
  local selected_swamp = 0
  local selected_glacier = 0
  local selected_tundra = 0
  local selected_desert = 0
  local selected_plain = 0
  local selected_grassland = 0
  local selected_jungle = 0
  local selected_forest = 0
  local selected_hill = 0
  local selected_mountain = 0

  -- Count the tiles that has a terrain type that may get a label.
  for place in whole_map_iterate() do
    local terr = place.terrain
    local tname = terr:rule_name()

    if place:has_extra("River") then
      rivers = rivers + 1
    elseif tname == "Deep Ocean" then
      deeps = deeps + 1
    elseif tname == "Ocean" then
      oceans = oceans + 1
    elseif tname == "Lake" then
      lakes = lakes + 1
    elseif tname == "Swamp" then
      swamps = swamps + 1
    elseif tname == "Glacier" then
      glaciers = glaciers + 1
    elseif tname == "Tundra" then
      tundras = tundras + 1
    elseif tname == "Desert" then
      deserts = deserts + 1
    elseif tname == "Plains" then
      plains = plains + 1
    elseif tname == "Grassland" then
      grasslands = grasslands + 1
    elseif tname == "Jungle" then
      jungles = jungles + 1
    elseif tname == "Forest" then
      forests = forests + 1
    elseif tname == "Hills" then
      hills = hills + 1
    elseif tname == "Mountains" then
      mountains = mountains + 1
    end
  end

  -- Decide if a label should be included and, in case it should, where.
    if random(1, 100) <= rivers then
      selected_river = random(1, rivers)
    end
    if random(1, 100) <= deeps then
      selected_deep = random(1, deeps)
    end
    if random(1, 100) <= oceans then
      selected_ocean = random(1, oceans)
    end
    if random(1, 100) <= lakes then
      selected_lake = random(1, lakes)
    end
    if random(1, 100) <= swamps then
      selected_swamp = random(1, swamps)
    end
    if random(1, 100) <= glaciers then
      selected_glacier = random(1, glaciers)
    end
    if random(1, 100) <= tundras then
      selected_tundra = random(1, tundras)
    end
    if random(1, 100) <= deserts then
      selected_desert = random(1, deserts)
    end
    if random(1, 100) <= plains then
      selected_plain = random(1, plains)
    end
    if random(1, 100) <= grasslands then
      selected_grassland = random(1, grasslands)
    end
    if random(1, 100) <= jungles then
      selected_jungle = random(1, jungles)
    end
    if random(1, 100) <= forests then
      selected_forest = random(1, forests)
    end
    if random(1, 100) <= hills then
      selected_hill = random(1, hills)
    end
    if random(1, 100) <= mountains then
      selected_mountain = random(1, mountains)
    end

  -- Place the included labels at the location determined above.
  for place in whole_map_iterate() do
    local terr = place.terrain
    local tname = terr:rule_name()

    if place:has_extra("River") then
      selected_river = selected_river - 1
      if selected_river == 0 then
        if tname == "Hills" then
          place:set_label(_("Grand Canyon"))
        elseif tname == "Mountains" then
          place:set_label(_("Deep Gorge"))
        elseif tname == "Tundra" then
          place:set_label(_("Fjords"))
        elseif random(1, 100) <= 50 then
          place:set_label(_("Waterfalls"))
        else
          place:set_label(_("Travertine Terraces"))
        end
      end
    elseif tname == "Deep Ocean" then
      selected_deep = selected_deep - 1
      if selected_deep == 0 then
        if surrounded_by(place, "Deep Ocean") then
          -- Fully surrounded
          place:set_label(_("Deep Trench"))
        else
          place:set_label(_("Thermal Vent"))
        end
      end
    elseif tname == "Ocean" then
      selected_ocean = selected_ocean - 1
      if selected_ocean == 0 then
        if surrounded_by(place, "Ocean") then
          -- Fully surrounded
          place:set_label(_("Atoll Chain"))
        elseif adjacent_to(place, "Glacier") then
          place:set_label(_("Glacier Bay"))
        elseif adjacent_to(place, "Deep Ocean") then
          place:set_label(_("Great Barrier Reef"))
        else
          -- Coast (not adjacent to glacier nor deep ocean)
          place:set_label(_("Great Blue Hole"))
        end
      end
    elseif tname == "Lake" then
      selected_lake = selected_lake - 1
      if selected_lake == 0 then
        if surrounded_by(place, "Lake") then
          -- Fully surrounded
          place:set_label(_("Great Lakes"))
        elseif not adjacent_to(place, "Lake") then
          -- Isolated
          place:set_label(_("Dead Sea"))
        else
          place:set_label(_("Rift Lake"))
        end
      end
    elseif tname == "Swamp" then
      selected_swamp = selected_swamp - 1
      if selected_swamp == 0 then
        if not adjacent_to(place, "Swamp") then
          -- Isolated
          place:set_label(_("Grand Prismatic Spring"))
        elseif adjacent_to(place, "Ocean") then
          -- Coast
          place:set_label(_("Mangrove Forest"))
        else
          place:set_label(_("Cenotes"))
        end
      end
    elseif tname == "Glacier" then
      selected_glacier = selected_glacier - 1
      if selected_glacier == 0 then
        if surrounded_by(place, "Glacier") then
          -- Fully surrounded
          place:set_label(_("Ice Sheet"))
        elseif not adjacent_to(place, "Glacier") then
          -- Isolated
          place:set_label(_("Frozen Lake"))
        elseif adjacent_to(place, "Ocean") then
          -- Coast
          place:set_label(_("Ice Shelf"))
        else
          place:set_label(_("Advancing Glacier"))
        end
      end
    elseif tname == "Tundra" then
      selected_tundra = selected_tundra - 1
      if selected_tundra == 0 then
          place:set_label(_("Geothermal Area"))
      end
    elseif tname == "Desert" then
      selected_desert = selected_desert - 1
      if selected_desert == 0 then
        if surrounded_by(place, "Desert") then
          -- Fully surrounded
          place:set_label(_("Sand Sea"))
        elseif not adjacent_to(place, "Desert") then
          -- Isolated
          place:set_label(_("Salt Flat"))
        elseif random(1, 100) <= 50 then
          place:set_label(_("Singing Dunes"))
        else
          place:set_label(_("White Desert"))
        end
      end
    elseif tname == "Plains" then
      selected_plain = selected_plain - 1
      if selected_plain == 0 then
        if adjacent_to(place, "Ocean") then
          -- Coast
          place:set_label(_("Long Beach"))
        elseif random(1, 100) <= 50 then
          place:set_label(_("Valley of Geysers"))
        else
          place:set_label(_("Rock Pillars"))
        end
      end
    elseif tname == "Grassland" then
      selected_grassland = selected_grassland - 1
      if selected_grassland == 0 then
        if adjacent_to(place, "Ocean") then
          -- Coast
          place:set_label(_("White Cliffs"))
        elseif random(1, 100) <= 50 then
          place:set_label(_("Giant Cave"))
        else
          place:set_label(_("Rock Formation"))
        end
      end
    elseif tname == "Jungle" then
      selected_jungle = selected_jungle - 1
      if selected_jungle == 0 then
        if surrounded_by(place, "Jungle") then
          -- Fully surrounded
          place:set_label(_("Rainforest"))
        elseif adjacent_to(place, "Ocean") then
          -- Coast
          place:set_label(_("Subterranean River"))
        else
          place:set_label(_("Sinkholes"))
        end
      end
    elseif tname == "Forest" then
      selected_forest = selected_forest - 1
      if selected_forest == 0 then
        if adjacent_to(place, "Mountains") then
          place:set_label(_("Stone Forest"))
        elseif surrounded_by(place, "Forest") then
          -- Fully surrounded
          place:set_label(_("Sequoia Forest"))
        else
          place:set_label(_("Millenary Trees"))
        end
      end
    elseif tname == "Hills" then
      selected_hill = selected_hill - 1
      if selected_hill == 0 then
        if not adjacent_to(place, "Hills") then
          if adjacent_to(place, "Mountains") then
            -- Isolated (but adjacent to mountains)
            place:set_label(_("Table Mountain"))
          else
            -- Isolated (not adjacent to hills nor mountains)
            place:set_label(_("Inselberg"))
          end
        elseif random(1, 100) <= 50 then
          place:set_label(_("Karst Landscape"))
        else
          place:set_label(_("Mud Volcanoes"))
        end
      end
    elseif tname == "Mountains" then
      selected_mountain = selected_mountain - 1
      if selected_mountain == 0 then
        if surrounded_by(place, "Mountains") then
          -- Fully surrounded
          place:set_label(_("Highest Peak"))
        elseif not adjacent_to(place, "Mountains") then
          -- Isolated
          place:set_label(_("Sacred Mount"))
        elseif adjacent_to(place, "Ocean") then
          -- Coast
          place:set_label(_("Cliff Coast"))
        elseif random(1, 100) <= 50 then
          place:set_label(_("Active Volcano"))
        else
          place:set_label(_("High Summit"))
        end
      end
    end
  end
  return false
end

-- Catastrophist: the pre-Fall world is a single jungle with rivers.
function make_garden()
  edit.flatten_map(find.terrain("Jungle"))
end

signal.connect("map_generated", "make_garden")

-- Catastrophist: the Fall. When the Fruit of the Tree of Knowledge is
-- completed the whole world dries out: jungle is replaced by terrain that
-- varies with latitude, and forests appear for the first time. Until the
-- Flood the north stays warm, wet and fertile while the south is dry and
-- cold. (Tile:latitude() is positive in the north, in the range -1000..1000.)
fall_done = false
fall_turn = 0

local function near_river(tile)
  for adj in tile:square_iterate(1) do
    if adj:has_extra("River") then
      return true
    end
  end
  return false
end

-- At the Fall the sun is fixed above one of the poles, and the land near it
-- stays warm and fertile while the far side turns cold. Usually it is the
-- northern pole, but sometimes (pole_flip_percent) the poles are reversed.
-- Both are globals so they are saved with the game.
pole_flip_percent = 25
pole_flipped = false

-- { terrain, weight } lists; weights need not add up to 100.
local north_mix = {
  { "Grassland", 40 }, { "Jungle", 20 }, { "Plains", 15 },
  { "Forest", 15 }, { "Swamp", 10 }
}
local central_mix = {
  { "Plains", 35 }, { "Grassland", 20 }, { "Desert", 20 },
  { "Forest", 15 }, { "Hills", 5 }, { "Jungle", 5 }
}
local south_mix = {
  { "Desert", 50 }, { "Plains", 25 }, { "Grassland", 10 },
  { "Forest", 5 }, { "Hills", 10 }
}
local far_south_mix = {
  { "Tundra", 55 }, { "Desert", 25 }, { "Plains", 10 }, { "Hills", 10 }
}
local polar_mix = {
  { "Glacier", 70 }, { "Tundra", 30 }
}
-- Rivers keep their banks fertile, except at the poles.
local river_mix = {
  { "Grassland", 45 }, { "Plains", 40 }, { "Forest", 15 }
}

local function pick_terrain(mix)
  local total = 0
  for _, entry in ipairs(mix) do
    total = total + entry[2]
  end
  local roll = random(1, total)
  local sum = 0
  for _, entry in ipairs(mix) do
    sum = sum + entry[2]
    if roll <= sum then
      return find.terrain(entry[1])
    end
  end
  return find.terrain(mix[1][1])
end

local function fall_mix(tile)
  local lat = tile:latitude()
  if pole_flipped then
    lat = -lat          -- the warm pole is the southern one this time
  end
  if lat < -850 then
    return polar_mix
  elseif lat < -600 then
    return far_south_mix
  elseif near_river(tile) then
    return river_mix
  elseif lat > 300 then
    return north_mix
  elseif lat > -300 then
    return central_mix
  end
  return south_mix
end

function the_fall(building, city)
  if fall_done or building:rule_name() ~= "Fruit of the Tree of Knowledge" then
    return
  end
  fall_done = true
  fall_turn = game.current_turn()
  -- The Flood waits for the world's grief to fill (see the grief meter).
  flood_state = "waiting"
  flood_start_turn = flood_never
  pole_flipped = random(1, 100) <= pole_flip_percent
  local fall_message = _("The fruit is eaten. The eyes of all peoples are opened, and the land turns dry.")
  if pole_flipped then
    notify.all("%s\n\n%s", fall_message,
               _("The sun stands still above the southern pole, and the stars wheel about it. The south is warm and green; the north grows cold."))
  else
    notify.all("%s\n\n%s", fall_message,
               _("The sun stands still above the northern pole, and the stars wheel about it. The north is warm and green; the south grows cold."))
  end
  -- The Garden's government is gone for good: everyone becomes Tribal at
  -- once, rather than lingering in it or passing through anarchy.
  set_contact_rule()      -- peoples who meet from now on are at peace
  local adamic, tribal = find.government("Adamic"), find.government("Tribal")
  for p in players_iterate() do
    if p.government == adamic then
      edit.change_government(p, tribal)
    end
  end
  local jungle = find.terrain("Jungle")
  for tile in whole_map_iterate() do
    if tile.terrain == jungle then
      local terr = pick_terrain(fall_mix(tile))
      if terr ~= jungle then
        tile:change_terrain(terr)
      end
    end
  end
end

signal.connect("building_built", "the_fall")

-- Catastrophist: predators. Wild animals multiply with human population,
-- as a brake on growth. Each animal lives only on the terrain listed for it
-- in terrain.ruleset, so this table mirrors those lists.
-- How well each predator lives on each terrain: 1 is its true home, a
-- smaller number a place it can live but where it is seldom found. All of
-- them can live in the jungle, which covers the world before the Fall, but
-- only the tigers and dinosaurs are at home there.
local in_jungle = 0.25
predator_homes = {
  ["Sabre-tooth Tiger"] = { Forest = 1, Jungle = 1, Grassland = 1, Plains = 1 },
  ["Giant"]    = { Forest = 1, Grassland = 1, Plains = 1, Hills = 1,
                   Mountains = 1, Tundra = 1, Jungle = in_jungle },
  ["Fallen Giant"] = { Forest = 1, Grassland = 1, Plains = 1, Hills = 1,
                       Mountains = 1, Tundra = 1 },
  ["Horsemen"] = { Grassland = 1, Plains = 1, Jungle = in_jungle }, -- wild horses
  ["Dinosaur"] = { Jungle = 1, Swamp = 1 },
  ["Griffin"]  = { Hills = 1, Mountains = 1, Desert = 1, Jungle = in_jungle },
  -- Snakes came with the Fall, and are never found in the Garden.
  ["Snake"]    = { Grassland = 1, Plains = 1, Desert = 1, Swamp = 1,
                   Forest = 1, Jungle = 1, Hills = 0.5 },
}
-- After the Flood the Dinosaurs are gone and the Giants are fallen.
-- Snakes came with the Fall.
local function active_predators()
  if flood_state == "rising" or flood_state == "flooded"
     or flood_state == "receding" or flood_state == "done" then
    return { "Sabre-tooth Tiger", "Fallen Giant", "Griffin", "Horsemen", "Snake" }
  end
  if fall_done then
    return { "Sabre-tooth Tiger", "Giant", "Dinosaur", "Griffin", "Horsemen",
             "Snake" }
  end
  return { "Sabre-tooth Tiger", "Giant", "Dinosaur", "Griffin", "Horsemen" }
end

-- Hunted species thin out. Each species has a "vigour" from 0 to 100: it
-- sets how readily its animals appear, and it falls whenever a civilization
-- kills one. It recovers slowly while enough breeding animals remain, but a
-- species hunted below the viable level cannot recover, and at 0 it is gone
-- for good. (Globals, so they are saved with the game.)
vigour_tiger = 100
vigour_giant = 100
vigour_dinosaur = 100
vigour_griffin = 100
vigour_fallen = 100
vigour_horse = 100
vigour_snake = 100

local vigour_loss_per_kill = 2
local vigour_recovery = 0.3
local vigour_viable = 25
local adamic_vigour_floor = 50   -- before the Fall no species can be hunted lower

local species_plural = {
  ["Sabre-tooth Tiger"] = "sabre-toothed tigers", ["Giant"] = "giants",
  ["Dinosaur"] = "dinosaurs", ["Griffin"] = "griffins",
  ["Fallen Giant"] = "the fallen giants", ["Horsemen"] = "wild horses",
  ["Snake"] = "snakes",
}

function get_vigour(name)
  if name == "Sabre-tooth Tiger" then return vigour_tiger
  elseif name == "Giant" then return vigour_giant
  elseif name == "Dinosaur" then return vigour_dinosaur
  elseif name == "Griffin" then return vigour_griffin
  elseif name == "Fallen Giant" then return vigour_fallen
  elseif name == "Horsemen" then return vigour_horse
  elseif name == "Snake" then return vigour_snake end
  return 100
end

function set_vigour(name, v)
  if name == "Sabre-tooth Tiger" then vigour_tiger = v
  elseif name == "Giant" then vigour_giant = v
  elseif name == "Dinosaur" then vigour_dinosaur = v
  elseif name == "Griffin" then vigour_griffin = v
  elseif name == "Fallen Giant" then vigour_fallen = v
  elseif name == "Horsemen" then vigour_horse = v
  elseif name == "Snake" then vigour_snake = v end
end

-- A civilization has killed (or taken) one of the species.
function species_hunted(name)
  local old = get_vigour(name)
  -- In the Garden the beasts cannot be wiped out, only thinned.
  local floor = fall_done and 0 or adamic_vigour_floor
  local new = math.max(math.min(old, floor), old - vigour_loss_per_kill)
  set_vigour(name, new)
  local plural = species_plural[name]
  if plural == nil then
    return
  end
  if old > 0 and new <= 0 then
    notify.event(nil, nil, E.GLOBAL_ECO, _("No one has seen %s for a long time. They are gone."), plural)
  elseif old > vigour_viable and new <= vigour_viable then
    notify.event(nil, nil, E.GLOBAL_ECO, _("Hunters say %s are now rarely seen."), plural)
  end
end

function predator_recovery(turn, year)
  for _n, name in ipairs({ "Sabre-tooth Tiger", "Giant", "Dinosaur", "Griffin",
                           "Fallen Giant", "Horsemen", "Snake" }) do
    local v = get_vigour(name)
    if v > vigour_viable and v < 100 then
      set_vigour(name, math.min(100, v + vigour_recovery))
    end
  end
end
signal.connect("turn_begin", "predator_recovery")

-- Average vigour of the species now living, as a fraction.
local function mean_vigour()
  local total, n = 0, 0
  for _n, name in ipairs(active_predators()) do
    total = total + get_vigour(name)
    n = n + 1
  end
  return total / (100 * math.max(1, n))
end

-- One predator per this many citizens, and at most this many spawned a turn.
local citizens_per_predator = 4
local max_spawn_per_turn = 3   -- and one more for every spawn_per_cities cities
local spawn_per_cities = 10

local function find_animal_player()
  for p in players_iterate() do
    if p.nation:rule_name() == "Animal Kingdom" then
      return p
    end
  end
  return nil
end

-- A random empty land tile 3..6 tiles from the city where some predator can live.
local function predator_site(city)
  local candidates = {}
  for tile in city.tile:circle_iterate(36) do
    if tile:sq_distance(city.tile) >= 9 and tile:num_units() == 0
       and tile:city() == nil then
      local terr = tile.terrain:rule_name()
      for _, name in ipairs(active_predators()) do
        if predator_homes[name][terr] then
          table.insert(candidates, { tile = tile, terrain = terr })
          break
        end
      end
    end
  end
  if #candidates == 0 then
    return nil
  end
  return candidates[random(1, #candidates)]
end

-- A species that can live on this terrain, picked in proportion to its
-- vigour and to how much at home it is there; nil if none can.
local function pick_species(terrain)
  local choices, total = {}, 0
  for _, name in ipairs(active_predators()) do
    local v = get_vigour(name) * (predator_homes[name][terrain] or 0)
    if v > 0 then
      table.insert(choices, { name, v })
      total = total + v
    end
  end
  if total <= 0 then
    return nil
  end
  local roll = random(1, math.max(1, math.floor(total)))
  for _, c in ipairs(choices) do
    roll = roll - c[2]
    if roll <= 0 then
      return c[1]
    end
  end
  return choices[1][1]
end

-- Wild animals multiply with the human population.
function spawn_predators(turn, year)
  local animals = find_animal_player()
  if animals == nil then
    return
  end
  local cities = {}
  local citizens = 0
  for p in players_iterate() do
    if p ~= animals then
      for c in p:cities_iterate() do
        table.insert(cities, c)
        citizens = citizens + c.size
      end
    end
  end
  if #cities == 0 then
    return
  end
  -- The more afflicted the world, the more numerous the beasts.
  local wanted = math.floor(citizens * (1 + flood_ratio) * mean_vigour()
                            / citizens_per_predator)
  local have = 0
  for _ in animals:units_iterate() do
    have = have + 1
  end
  local spawned = 0
  local spawn_limit = max_spawn_per_turn + #cities // spawn_per_cities
  while have < wanted and spawned < spawn_limit do
    local site = predator_site(cities[random(1, #cities)])
    if site ~= nil then
      local picked = pick_species(site.terrain)
      if picked ~= nil then
        edit.create_unit(animals, site.tile, find.unit_type(picked), 0, nil, -1)
      end
    end
    have = have + 1
    spawned = spawned + 1
  end
end

signal.connect("turn_begin", "spawn_predators")

-- Catastrophist: wild beasts in the Garden.
--
-- Before the Fall the beasts are steered by this script, not by Freeciv's
-- own animal AI: at the start of the Animal Kingdom's phase each beast makes
-- real moves and real attacks (the game's own combat), then whatever moves it
-- has left are taken away so the AI does nothing more with it. After the Fall
-- Freeciv's AI drives the beasts again.
local wild_reach_sq = 36        -- how far (squared distance) a beast scents prey
local wild_wander = 0.5         -- chance a beast with nothing to hunt moves on
local wild_min = { ["Sabre-tooth Tiger"] = 2, ["Dinosaur"] = 2,
                   ["Giant"] = 2, ["Griffin"] = 2, ["Horsemen"] = 2 }

-- How far each beast goes in a turn (its move rate, as in units.ruleset).
local wild_moves = { ["Sabre-tooth Tiger"] = 2, ["Dinosaur"] = 3, ["Giant"] = 1,
                     ["Griffin"] = 3, ["Horsemen"] = 2 }
local move_frags = 6            -- move_fragments in terrain.ruleset
local terrain_cost = { Jungle = 2, Swamp = 2, Forest = 2, Hills = 2,
                       Mountains = 3 }

local function wild_can_stand(name, tile)
  local homes = predator_homes[name]
  return homes ~= nil and homes[tile.terrain:rule_name()] ~= nil
         and tile:num_units() == 0 and tile:city() == nil
end

-- One real step towards (or, with away = true, away from) a tile; returns
-- the move fragments it cost, or nil if no step could be made.
local function wild_step(beast, name, goal, away, budget)
  local here = beast.tile
  local best_tile, best_d = nil, here:sq_distance(goal)
  for adj in here:square_iterate(1) do
    local d = adj:sq_distance(goal)
    if ((away and d > best_d) or (not away and d < best_d))
       and wild_can_stand(name, adj) then
      best_tile, best_d = adj, d
    end
  end
  if best_tile == nil then
    return nil
  end
  -- Keep one fragment back so the beast can still attack after moving.
  local cost = (terrain_cost[best_tile.terrain:rule_name()] or 1) * move_frags
  cost = math.max(0, math.min(cost, budget - 1))
  edit.unit_move(beast, best_tile, cost, nil, false, false, false, false, false)
  return math.max(cost, 1)
end

-- People out in the open (not in a settlement), as prey.
local function wild_prey(animals)
  local prey = {}
  for p in players_iterate() do
    if p ~= animals and p.is_alive then
      for u in p:units_iterate() do
        local t = u.tile
        if t:city() == nil and t.terrain:class_name() ~= "Oceanic" then
          table.insert(prey, t)
        end
      end
    end
  end
  return prey
end

local function wild_beast_acts(beast, prey)
  local name = beast.utype:rule_name()
  local budget = (wild_moves[name] or 1) * move_frags
  local target, best = nil, wild_reach_sq + 1
  for _i, t in ipairs(prey) do
    local d = beast.tile:sq_distance(t)
    if d < best then
      target, best = t, d
    end
  end
  if target == nil then
    -- Nothing to hunt: it wanders through its home country.
    if random(1, 1000) <= 1000 * wild_wander then
      local ways = {}
      for adj in beast.tile:square_iterate(1) do
        if wild_can_stand(name, adj) then
          table.insert(ways, adj)
        end
      end
      if #ways > 0 then
        local to = ways[random(1, #ways)]
        local cost = (terrain_cost[to.terrain:rule_name()] or 1) * move_frags
        edit.unit_move(beast, to, math.min(cost, budget), nil, false, false,
                       false, false, false)
      end
    end
    return
  end
  -- Stalk the prey; pounce only with a full move in hand (Freeciv weakens an
  -- attack made with less), so a beast that had to close in waits beside its
  -- prey and strikes next turn.
  while beast:exists() and beast.tile:sq_distance(target) > 2 and budget > 1 do
    local spent = wild_step(beast, name, target, false, budget)
    if spent == nil then
      break
    end
    budget = budget - spent
  end
  if beast:exists() and beast.tile:sq_distance(target) <= 2
     and budget >= move_frags then
    edit.perform_action(beast, find.action("Attack"), target)
  end
end

-- A few of every kind are always about, wandering in from the far jungle.
local function wild_keep_minimum(animals)
  local count = {}
  for u in animals:units_iterate() do
    local n = u.utype:rule_name()
    count[n] = (count[n] or 0) + 1
  end
  local cities = {}
  for p in players_iterate() do
    if p ~= animals then
      for c in p:cities_iterate() do
        table.insert(cities, c)
      end
    end
  end
  if #cities == 0 then
    return
  end
  for name, least in pairs(wild_min) do
    if get_vigour(name) > 0 and (count[name] or 0) < least then
      local city = cities[random(1, #cities)]
      local sites = {}
      for t in city.tile:circle_iterate(4 * wild_reach_sq) do
        local d = t:sq_distance(city.tile)
        if d >= wild_reach_sq + 13 and wild_can_stand(name, t) then
          table.insert(sites, t)
        end
      end
      if #sites > 0 then
        edit.create_unit(animals, sites[random(1, #sites)], find.unit_type(name),
                         0, nil, -1)
      end
    end
  end
end

function wild_beasts_phase(player, is_new_phase)
  if fall_done or player.nation:rule_name() ~= "Animal Kingdom" then
    return
  end
  wild_keep_minimum(player)
  local prey = wild_prey(player)
  local beasts = {}
  for u in player:units_iterate() do
    table.insert(beasts, u)
  end
  for _i, beast in ipairs(beasts) do
    if beast:exists() then
      wild_beast_acts(beast, prey)
    end
  end
  -- Leave nothing for Freeciv's own animal AI to do.
  for u in player:units_iterate() do
    edit.unit_add_movepoints(u, -1000000)
  end
end
signal.connect("player_phase_begin", "wild_beasts_phase")


-- Catastrophist: the Flood.
--
-- flood_state: "none" (before the Fall), "waiting" (Fall has happened),
-- "rising", "flooded", "receding", "done". These are globals so that the
-- game's script state saving can keep them.
flood_state = "none"
flood_never = 1000000     -- "no Flood scheduled" for flood_start_turn
flood_start_turn = flood_never
flood_land_target = 0     -- percentage of land at which the waters stop
giants_to_return = 0      -- giants that will walk out of the waters
flood_ratio = 0           -- how full the grief meter is, 0..1 (see below)

local flood_seed_percent = 10    -- random land flooded on the first turn
local flood_spring_percent = 3   -- new random seas each later rising turn
local recede_chance = 25         -- percent chance per turn once all is sea
local recede_growth_percent = 60 -- new land per turn, as a % of current land

local function is_ocean(tile)
  return tile.terrain:class_name() == "Oceanic"
end

local function neighbours(tile)
  local list = {}
  for adj in tile:square_iterate(1) do
    if adj.id ~= tile.id then
      table.insert(list, adj)
    end
  end
  return list
end

local function touches(tile, test)
  for _, adj in ipairs(neighbours(tile)) do
    if test(adj) then
      return true
    end
  end
  return false
end

local function count_land()
  local land, total = 0, 0
  for tile in whole_map_iterate() do
    total = total + 1
    if not is_ocean(tile) then
      land = land + 1
    end
  end
  return land, total
end

-- Units standing on a tile, as plain records so they can be recreated.
local function unit_records(tile)
  local list = {}
  for unit in tile:units_iterate() do
    table.insert(list, { utype = unit.utype, owner = unit.owner,
                         veteran = unit.veteran, unit = unit })
  end
  return list
end

-- The Dinosaurs are gone, and the Giants - wild or in service - walk away
-- into the waters by their own means. They are not to be found aboard an
-- Ark, and they come back only after the Flood, diminished.
local function end_of_the_ancients()
  local animals = find_animal_player()
  if animals == nil then
    return
  end
  -- The Animal Kingdom must survive the waters, or it could never return,
  -- so make sure at least one Griffin is flying above them.
  local griffins = 0
  for unit in animals:units_iterate() do
    if unit.utype:rule_name() == "Griffin" then
      griffins = griffins + 1
    end
  end
  if griffins == 0 then
    local tile = random_tile()
    if tile ~= nil then
      edit.create_unit(animals, tile, find.unit_type("Griffin"), 0, nil, -1)
    end
  end
  giants_to_return = 0
  for p in players_iterate() do
    local mine = 0
    for unit in p:units_iterate() do
      local name = unit.utype:rule_name()
      if name == "Dinosaur" then
        edit.unit_kill(unit, "disbanded", nil)
      elseif name == "Giant" or name == "Fallen Giant" then
        giants_to_return = giants_to_return + 1
        mine = mine + 1
        edit.unit_kill(unit, "disbanded", nil)
      end
    end
    if mine > 0 and p ~= animals then
      notify.player(p, _("Your giants stride away into the rising water, and are not seen again."))
    end
  end
end

-- A land Ark sinks into the waters and floats: the Ark ship appears and
-- everything that stood on the tile is taken aboard, homeless. This only
-- prepares the job (clearing the tile and flooding it); the Ark and its
-- passengers are made by launch_ark() once the terrain batch is finished,
-- because unit placement needs correct continent numbers.
local function sink_ark_tile(tile)
  local ark_owner = tile:extra_owner("Ark")
  local cargo = unit_records(tile)
  if ark_owner == nil and #cargo > 0 then
    ark_owner = cargo[1].owner
  end
  local city = tile:city()
  if city ~= nil then
    edit.remove_city(city)
  end
  for _, rec in ipairs(cargo) do
    if rec.unit:exists() then
      edit.unit_kill(rec.unit, "disbanded", nil)
    end
  end
  edit.change_terrain_deferred(tile, find.terrain("Ocean"))
  return { tile = tile, owner = ark_owner, cargo = cargo }
end

local function launch_ark(job)
  if job.owner == nil then
    return
  end
  local ark = edit.create_unit(job.owner, job.tile, find.unit_type("Ark"),
                               0, nil, -1)
  if ark == nil then
    return
  end
  for _, rec in ipairs(job.cargo) do
    edit.create_unit_full(rec.owner, job.tile, rec.utype, rec.veteran, nil,
                          -1, -1, ark)
  end
end

-- Land goes under: the city is destroyed and all units on it drown.
local function drown_tile(tile)
  local city = tile:city()
  if city ~= nil then
    edit.remove_city(city)
  end
  for unit in tile:units_iterate() do
    -- Griffins fly above the waters.
    if unit.utype:rule_name() ~= "Griffin" then
      edit.unit_kill(unit, "nonnative_terr", nil)
    end
  end
  edit.change_terrain_deferred(tile, find.terrain("Ocean"))
end

local function flood_rise(first_turn)
  local ark_jobs = {}
  local to_drown = {}
  local chosen = {}
  local function mark(tile)
    if not chosen[tile.id] and not is_ocean(tile) then
      chosen[tile.id] = true
      table.insert(to_drown, tile)
    end
  end
  if first_turn then
    -- Arks float first, so their passengers are rehomed before any city
    -- that supported them is destroyed.
    for tile in whole_map_iterate() do
      if not is_ocean(tile) and tile:has_extra("Ark") then
        chosen[tile.id] = true
        table.insert(ark_jobs, sink_ark_tile(tile))
      end
    end
    edit.terrain_changes_done()
    for _, job in ipairs(ark_jobs) do
      launch_ark(job)
    end
    for tile in whole_map_iterate() do
      if not is_ocean(tile) and not chosen[tile.id] then
        if tile:has_extra("River") or random(1, 100) <= flood_seed_percent then
          mark(tile)
        end
      end
    end
  else
    for tile in whole_map_iterate() do
      if not is_ocean(tile) then
        if touches(tile, is_ocean) or random(1, 100) <= flood_spring_percent then
          mark(tile)
        end
      end
    end
  end
  for _, tile in ipairs(to_drown) do
    drown_tile(tile)
  end
  edit.terrain_changes_done()
  return ark_jobs
end

-- Catastrophes make people forget. 'severity' is the percentage of each
-- player's technologies that are lost; the most recent ideas go first.
function catastrophe_forget(severity, reason)
  for p in players_iterate() do
    if p.nation:rule_name() ~= "Animal Kingdom" then
      local lost = edit.lose_techs(p, severity)
      if lost > 0 then
        notify.player(p, _("%s Knowledge is lost: %d technologies are forgotten."),
                      reason, lost)
      end
    end
  end
end

-- Units that show the working of bronze. A player who carries one through
-- the Flood in an Ark remembers Bronze Working (and the kingship it
-- supported); otherwise both are forgotten.
local bronze_units = { ["Phalanx"] = true, ["Legion"] = true }
local flood_severity_min = 70
local flood_severity_max = 90

local function flood_forget(ark_jobs)
  local keeps_bronze = {}
  for _, job in ipairs(ark_jobs) do
    for _, rec in ipairs(job.cargo) do
      if bronze_units[rec.utype:rule_name()] then
        keeps_bronze[rec.owner.name] = true
      end
    end
  end
  local bronze = find.tech_type("Bronze Working")
  local monarchy = find.tech_type("Monarchy")
  local kingship = { "Alphabet", "Ceremonial Burial", "Code of Laws",
                     "Monarchy" }
  -- Note who had what before the losses begin.
  local had_bronze, had_monarchy = {}, {}
  for p in players_iterate() do
    had_bronze[p.name] = p:knows_tech(bronze)
    had_monarchy[p.name] = p:knows_tech(monarchy)
  end
  catastrophe_forget(random(flood_severity_min, flood_severity_max),
                     _("The Flood has washed away the old world."))
  for p in players_iterate() do
    if p.nation:rule_name() ~= "Animal Kingdom" then
      if keeps_bronze[p.name] then
        -- Bronze-age units survived in an Ark: the craft is remembered,
        -- and the kingship that went with it.
        if had_bronze[p.name] then
          edit.give_tech(p, bronze, 0, false, "flood")
        end
        if had_monarchy[p.name] then
          for _, name in ipairs(kingship) do
            edit.give_tech(p, find.tech_type(name), 0, false, "flood")
          end
        end
      else
        edit.lose_tech(p, monarchy)
        edit.lose_tech(p, bronze)
      end
    end
  end
end

-- Post-Flood climate: cold poles, temperate zones, then desert, then jungle
-- in the equatorial belt. (Latitude is -1000..1000.)
local function lowland_for(tile)
  local lat = math.abs(tile:latitude())
  local mix
  if lat > 850 then
    mix = { { "Glacier", 70 }, { "Tundra", 30 } }
  elseif lat > 650 then
    mix = { { "Tundra", 50 }, { "Forest", 25 }, { "Hills", 15 }, { "Glacier", 10 } }
  elseif lat > 350 then
    mix = { { "Grassland", 35 }, { "Plains", 30 }, { "Forest", 25 }, { "Hills", 10 } }
  elseif lat > 150 then
    mix = { { "Desert", 40 }, { "Plains", 30 }, { "Hills", 15 }, { "Grassland", 15 } }
  else
    mix = { { "Jungle", 40 }, { "Swamp", 20 }, { "Grassland", 25 }, { "Forest", 15 } }
  end
  return pick_terrain(mix)
end

-- New land is high ground first; lowlands fill in as the waters fall.
local function new_land_terrain(tile, progress)
  if progress < 0.15 then
    return find.terrain(random(1, 100) <= 40 and "Mountains" or "Hills")
  elseif progress < 0.45 then
    local roll = random(1, 100)
    if roll <= 20 then return find.terrain("Mountains") end
    if roll <= 55 then return find.terrain("Hills") end
  end
  return lowland_for(tile)
end

-- An Ark that touches land unloads everything aboard and disbands.
local function beach_arks()
  local ark_type = find.unit_type("Ark")
  local arks = {}
  for tile in whole_map_iterate() do
    if is_ocean(tile) then
      for unit in tile:units_iterate() do
        if unit.utype == ark_type then
          table.insert(arks, { unit = unit, tile = tile })
        end
      end
    end
  end
  for _i, rec in ipairs(arks) do
    local shore
    for _j, adj in ipairs(neighbours(rec.tile)) do
      if not is_ocean(adj) then
        shore = adj
        break
      end
    end
    if shore ~= nil then
      for cargo in rec.unit:cargo_iterate() do
        edit.unit_teleport(cargo, shore, nil, true, false, false, false, false)
      end
      edit.unit_kill(rec.unit, "disbanded", nil)
      notify.all(_("An Ark has run aground; its passengers step onto dry land."))
    end
  end
end

local function flood_recede()
  local land, total = count_land()
  local progress = land / (total * flood_land_target / 100)
  local candidates = {}
  local islands = {}
  local ark_type = find.unit_type("Ark")
  for tile in whole_map_iterate() do
    if is_ocean(tile) and tile:num_units() == 0 then
      if touches(tile, function(adj) return not is_ocean(adj) end) then
        table.insert(candidates, tile)
      else
        table.insert(islands, tile)
      end
    end
  end
  local want = math.max(1, (land * recede_growth_percent) // 100)
  -- Never overshoot the land the waters were meant to leave.
  want = math.max(1, math.min(want, (total * flood_land_target) // 100 - land))
  local changed = 0
  -- Most new land spreads along existing shores...
  local shore_want = (want * 4) // 5
  while changed < shore_want and #candidates > 0 do
    local i = random(1, #candidates)
    local tile = candidates[i]
    candidates[i] = candidates[#candidates]
    candidates[#candidates] = nil
    edit.change_terrain_deferred(tile, new_land_terrain(tile, progress))
    changed = changed + 1
  end
  -- ...and some rises as fresh islands.
  local island_want = want - changed
  while island_want > 0 and #islands > 0 do
    local i = random(1, #islands)
    local tile = islands[i]
    islands[i] = islands[#islands]
    islands[#islands] = nil
    edit.change_terrain_deferred(tile, new_land_terrain(tile, progress))
    island_want = island_want - 1
  end
  edit.terrain_changes_done()
end

-- The giants come back, fewer and smaller, onto the high ground.
local function giants_return()
  local animals = find_animal_player()
  if animals == nil or giants_to_return <= 0 then
    return
  end
  local fallen = find.unit_type("Fallen Giant")
  local placed, tries = 0, 0
  while placed < giants_to_return and tries < 2000 do
    tries = tries + 1
    local tile = random_tile()
    if tile ~= nil and not is_ocean(tile) and tile:num_units() == 0
       and tile:city() == nil then
      local terr = tile.terrain:rule_name()
      if terr == "Hills" or terr == "Mountains" or tries > 1000 then
        edit.create_unit(animals, tile, fallen, 0, nil, -1)
        placed = placed + 1
      end
    end
  end
  giants_to_return = 0
end

local function flood_finish()
  giants_return()
  give_covenant(true)
  local ocean, deep = find.terrain("Ocean"), find.terrain("Deep Ocean")
  for tile in whole_map_iterate() do
    if tile.terrain == ocean then
      local near_land = false
      for adj in tile:circle_iterate(5) do
        if not is_ocean(adj) then
          near_land = true
          break
        end
      end
      if not near_land then
        edit.change_terrain_deferred(tile, deep)
      end
    end
  end
  edit.terrain_changes_done()
end

-- The Flood is announced a few turns ahead, like Noah's warning.
local flood_warning_turns = 3
flood_warned = false

local function flood_warning()
  flood_warned = true
  notify.all(_("The sky darkens and the springs of the deep tremble. Build an Ark and bring your people aboard: the waters are coming!"))
end

function flood_turn(turn, year)
  if flood_state == "none" or flood_state == "done" then
    return
  end
  if flood_state == "waiting" then
    if not flood_warned and turn >= flood_start_turn - flood_warning_turns then
      flood_warning()
    end
    if turn < flood_start_turn then
      return
    end
    flood_state = "rising"
    heavenly_departs()
    end_of_the_ancients()
    notify.all(_("The fountains of the deep are broken up. The Flood begins!"))
    flood_forget(flood_rise(true))
  elseif flood_state == "rising" then
    flood_rise(false)
    if count_land() == 0 then
      flood_state = "flooded"
      notify.all(_("All the world is under water."))
    end
  elseif flood_state == "flooded" then
    if random(1, 100) <= recede_chance then
      flood_state = "receding"
      flood_land_target = random(33, 67)
      -- The first peak, and possibly a few more.
      local seeds = random(1, 3)
      local first = true
      for _seed = 1, seeds do
        local tile = random_tile()
        if tile ~= nil and is_ocean(tile) then
          edit.change_terrain_deferred(tile, find.terrain("Mountains"))
          if first then
            edit.tile_set_label(tile, _("Mount Ararat"))
            first = false
          end
        end
      end
      edit.terrain_changes_done()
      notify.all(_("The waters begin to fall. A mountaintop appears."))
    end
  elseif flood_state == "receding" then
    flood_recede()
    local land, total = count_land()
    if land * 100 >= total * flood_land_target then
      flood_state = "done"
      flood_finish()
      notify.all(_("The waters have settled. A new world lies before you."))
    end
  end
  if flood_state == "receding" or flood_state == "done" then
    beach_arks()
  end
end

-- A random tile of the map.
function random_tile()
  local all = {}
  for tile in whole_map_iterate() do
    table.insert(all, tile)
  end
  return all[random(1, #all)]
end

signal.connect("turn_begin", "flood_turn")

-- Catastrophist: a city cannot grow without a man in it (see the
-- effect_no_men_no_growth effect). The AI would never think to build one,
-- so an AI city with no male unit is given one.
function ai_cities_get_men(turn, year)
  -- Men can no longer be built after the Fall; the soldier is then Warriors.
  local man = find.unit_type(fall_done and "Warriors" or "Man")
  for p in players_iterate() do
    if not p:is_human() and p.nation:rule_name() ~= "Animal Kingdom"
       and not is_heavenly(p) then
      for city in p:cities_iterate() do
        local has_male = false
        for unit in city.tile:units_iterate() do
          if unit.utype:has_flag("Male") then
            has_male = true
            break
          end
        end
        if not has_male then
          edit.create_unit(p, city.tile, man, 0, city, -1)
        end
      end
    end
  end
end

signal.connect("turn_begin", "ai_cities_get_men")

-- Catastrophist: predators prey on cities that have no man to defend them.
-- The AI's animals cannot take a city and ignore one with nothing in it to
-- fight, so the script has them close in and maul it: each turn a predator
-- stands next to an undefended city, the city loses a citizen.
local hunt_radius_sq = 36    -- predators this close (squared) are drawn in

local function city_is_defended(city)
  for unit in city.tile:units_iterate() do
    if unit.utype:has_flag("Male") then
      return true
    end
  end
  return false
end

local function predator_can_stand_on(unit, tile)
  local homes = predator_homes[unit.utype:rule_name()]
  return homes ~= nil and homes[tile.terrain:rule_name()] ~= nil
         and tile:num_units() == 0 and tile:city() == nil
end

function predators_hunt_cities(turn, year)
  if not fall_done then
    return    -- before the Fall settlements are left alone for now
  end
  local animals = find_animal_player()
  if animals == nil then
    return
  end
  local prey = {}
  for p in players_iterate() do
    if p ~= animals and not is_heavenly(p) then
      for city in p:cities_iterate() do
        if not city_is_defended(city) then
          table.insert(prey, city)
        end
      end
    end
  end
  if #prey == 0 then
    return
  end
  local predators = {}
  for unit in animals:units_iterate() do
    table.insert(predators, unit)
  end
  for _i, unit in ipairs(predators) do
    local here = unit.tile
    local target, best = nil, hunt_radius_sq + 1
    for _j, city in ipairs(prey) do
      if city:exists() then
        local d = here:sq_distance(city.tile)
        if d < best then
          target, best = city, d
        end
      end
    end
    if target ~= nil and unit:exists() then
      if best <= 2 then
        -- Next to the city: maul it.
        local owner = target.owner
        notify.event(owner, target.tile, E.DISASTER, _("A wild beast mauls the people of %s!"),
                      target.name)
        target:change_size(-1, nil)
      else
        -- Close in on it, one step.
        local step, step_d = nil, best
        for adj in here:square_iterate(1) do
          local d = adj:sq_distance(target.tile)
          if d < step_d and predator_can_stand_on(unit, adj) then
            step, step_d = adj, d
          end
        end
        if step ~= nil then
          edit.unit_teleport(unit, step, nil, false, false, false, false, false)
        end
      end
    end
  end
end

signal.connect("turn_begin", "predators_hunt_cities")

-- Catastrophist: the grief meter.
--
-- Between the Fall and the Flood the world builds up grief. It is hidden:
-- the players only ever see omens. The Flood is announced and then comes
-- three turns later when the meter is full, and it cannot be put off for
-- ever, because part of it is a steady celestial pressure that rises with
-- time whatever anyone does.
--
-- Grief comes from bloodshed (any unit killed, animals only a little; a city
-- destroyed) and from giants kept as defenders in cities (that is the
-- mixing of the sons of God with the daughters of men). It slowly fades.
-- From turn 200 there is also a chance, whenever a human player kills
-- anything, that the Flood is called at once.
grief = 0            -- bloodshed and giants; this part fades
omen_stage = 0       -- how many omens have been shown

local flood_threshold = 100
local grief_decay = 0.05              -- fraction lost each turn
local celestial_per_turn = 0.2        -- steady pressure after the Fall
local weight_kill = 1                 -- a unit of a civilization killed
local weight_beast_killed = 0.1       -- a wild animal killed
local weight_city_destroyed = 8
local weight_giant_in_city = 2        -- per giant, per turn
local weight_giant_recruited = 3
recruit_chance = 40             -- percent that a beaten giant or horse joins
fallback_turn = 200
fallback_chance = 150           -- out of 1000, per kill by a human

local function is_giant(name)
  return name == "Giant" or name == "Fallen Giant"
end

-- Beasts that may come over to the side that beat them, with the health
-- they are left with and what their new owner is told. Only giants add to
-- the grief.
local recruits = {
  ["Giant"] = { hp = 10, msg = "The beaten giant bows his head and offers you his service." },
  ["Fallen Giant"] = { hp = 5, msg = "The beaten giant bows his head and offers you his service." },
  ["Horsemen"] = { hp = 5, msg = "A wild horse is beaten, broken in, and becomes yours." },
}

local function is_animal_player(player)
  return player.nation:rule_name() == "Animal Kingdom"
end

-- The warning is sent at the next turn start; the Flood follows three
-- turns after it.
local function trigger_flood()
  if flood_state == "waiting" and flood_start_turn >= flood_never then
    flood_start_turn = game.current_turn() + flood_warning_turns + 1
  end
end

pending_recruits = {}

-- Giants and horses who yielded in combat take service with their conquerors.
function giants_join(turn, year)
  local queue = pending_recruits
  pending_recruits = {}
  for _i, job in ipairs(queue) do
    local owner
    for p in players_iterate() do
      if p.name == job.player then
        owner = p
      end
    end
    local origin = find.tile(job.tile)
    if owner ~= nil and origin ~= nil and owner.is_alive then
      local how = recruits[job.type]
      local wounded = how.hp
      local utype = find.unit_type(job.type)
      local joined
      for tile in origin:square_iterate(1) do
        local foreign = false
        for u in tile:units_iterate() do
          if u.owner ~= owner then
            foreign = true
          end
        end
        if joined == nil and not foreign
           and tile.terrain:class_name() ~= "Oceanic" then
          joined = edit.create_unit_full(owner, tile, utype, 0, nil, -1,
                                         wounded, nil)
        end
      end
      if joined ~= nil then
        notify.event(owner, nil, E.UNIT_BUILT, _(how.msg))
        if flood_state == "waiting" and is_giant(job.type) then
          grief = grief + weight_giant_recruited
        end
      end
    end
  end
end

-- A giant or wild horse beaten in combat sometimes yields to the victor and
-- joins his side.
-- A giant that wins has only contempt for the loser and offers nothing.
function giants_unit_lost(unit, owner, reason, killer)
  if reason ~= "killed" then
    return
  end
  local name = unit.utype:rule_name()
  local killer_is_civ = killer ~= nil and not is_animal_player(killer)

  if killer_is_civ and is_animal_player(owner) then
    species_hunted(name)
  end

  -- Before the Fall no beast takes service with people: in the Garden men
  -- are still animals among animals, with no notion of joining or leaving.
  -- A wild horse can only be broken in by a people that knows how to ride.
  local can_take = recruits[name] ~= nil and fall_done
  if can_take and name == "Horsemen" then
    can_take = killer_is_civ
               and killer:knows_tech(find.tech_type("Horseback Riding"))
  end
  if can_take and is_animal_player(owner) and killer_is_civ
     and random(1, 100) <= recruit_chance then
    -- The giant is still standing on its tile while it dies, and a unit
    -- cannot be placed beside an enemy; so the recruiting is queued and
    -- done at the start of the next turn (see giants_join).
    table.insert(pending_recruits, { tile = unit.tile.id, player = killer.name,
                                     type = name })
    return
  end

  if flood_state ~= "waiting" then
    return
  end
  if is_animal_player(owner) then
    grief = grief + weight_beast_killed
  else
    grief = grief + weight_kill
  end
  if game.current_turn() >= fallback_turn and killer ~= nil
     and killer:is_human() and random(1, 1000) <= fallback_chance then
    trigger_flood()
  end
end

function grief_city_destroyed(city, loser, destroyer)
  -- A city its people leave of their own accord is not bloodshed.
  if flood_state == "waiting" and not packing_up then
    grief = grief + weight_city_destroyed
  end
  return false
end

local omens = {
  { 0.25, "Strange lights play across the night sky, and the beasts of the field grow restless." },
  { 0.50, "The birds fall silent before dawn. The old people say the world is out of joint." },
  { 0.75, "The air smells of metal and storm, and few sleep well. Wild beasts lurk at the edge of every settlement." },
  { 0.90, "A red glow covers the heavens at dusk. Some say the gods are angry; others, that the sky itself is sick." },
}

function grief_turn(turn, year)
  if flood_state ~= "waiting" then
    return
  end
  grief = grief * (1 - grief_decay)
  for p in players_iterate() do
    if not is_animal_player(p) then
      for unit in p:units_iterate() do
        if is_giant(unit.utype:rule_name()) and unit.tile:city() ~= nil then
          grief = grief + weight_giant_in_city
        end
      end
    end
  end
  local celestial = celestial_per_turn * math.max(0, turn - fall_turn)
  flood_ratio = (grief + celestial) / flood_threshold
  if flood_ratio >= 1 then
    trigger_flood()
  end
  while omen_stage < #omens and flood_ratio >= omens[omen_stage + 1][1] do
    omen_stage = omen_stage + 1
    notify.all(_(omens[omen_stage][2]))
  end
end

signal.connect("unit_lost", "giants_unit_lost")
signal.connect("turn_begin", "giants_join")
signal.connect("city_destroyed", "grief_city_destroyed")
signal.connect("turn_begin", "grief_turn")


-- Catastrophist: packing up a city. A city whose place has become too hard
-- (desert, famine) can build "Pack Up": the city is abandoned and its people
-- set out as Women, taking their units with them, while its buildings are
-- sold. Each Woman carries two citizens, so population is kept.
packing_up = false

function pack_up_city(building, city)
  if building:rule_name() ~= "Pack Up" then
    return
  end
  local owner, tile, size, name = city.owner, city.tile, city.size, city.name

  -- Sell the buildings for what they cost to build.
  local gold = 0
  for id = 0, 255 do
    local b = find.building_type(id)
    if b == nil then
      break
    end
    if b:is_improvement() and b:rule_name() ~= "Pack Up"
       and city:has_building(b) then
      gold = gold + b.build_cost
    end
  end

  -- The city's people and units leave with it: they would otherwise be
  -- lost with their home city.
  local supported = {}
  for unit in owner:units_iterate() do
    if unit.homecity == city.id then
      table.insert(supported, unit)
    end
  end
  for _i, unit in ipairs(supported) do
    edit.unit_make_homeless(unit)
  end
  local women = math.max(1, (size + 1) // 2)
  local woman = find.unit_type("Settlers")
  for _i = 1, women do
    edit.create_unit(owner, tile, woman, 0, nil, -1)
  end
  if gold > 0 then
    edit.change_gold(owner, gold)
  end

  packing_up = true
  edit.remove_city(city)
  packing_up = false
  notify.event(owner, tile, E.DISASTER, _("The people of %s pack up and leave: %d Women set out, and the buildings are sold for %d gold."),
                name, women, gold)
end

signal.connect("building_built", "pack_up_city")

-- Catastrophist: diplomacy between peoples.
--
-- Before the Fall, peoples who meet are bound in an alliance they cannot
-- break (see effect_adamic_alliance_unbreakable). After the Fall, those who
-- meet start at peace - until the first blood of man is shed by man, like
-- Cain's. From then on new meetings start at war, as in standard Freeciv.
first_blood = false

function set_contact_rule()
  if not fall_done then
    edit.set_contact_diplstate("Alliance")
  elseif not first_blood then
    edit.set_contact_diplstate("Peace")
  else
    edit.set_contact_diplstate("Default")
  end
end

-- New peoples keep arising, so the last one standing has not won the world.
-- (Allied victory is turned off in game.ruleset for the same reason.)
local function set_world_rules()
  set_contact_rule()
  edit.set_conquest_victory(false)
end

-- These rules are not saved with the game, so set them again every turn.
function world_rules_turn(turn, year)
  set_world_rules()
end
signal.connect("turn_begin", "world_rules_turn")
set_world_rules()

local function is_beast_player(player)
  return player.nation:rule_name() == "Animal Kingdom"
end

function first_blood_unit_lost(unit, owner, reason, killer)
  if first_blood or reason ~= "killed" or killer == nil or killer == owner
     or is_beast_player(owner) or is_beast_player(killer)
     or is_heavenly(owner) or is_heavenly(killer) then
    return
  end
  first_blood = true
  set_contact_rule()
  notify.all(_("Where is Abel thy brother? What hast thou done? The voice of thy brother's blood crieth unto me from the ground."))
end
signal.connect("unit_lost", "first_blood_unit_lost")

-- Catastrophist: new peoples. From the Fall onwards new AI peoples appear
-- now and then on empty land, up to a limit. They can be taken over by
-- human players who join a network game (with the "take" command).
-- Peoples lost in the Flood are replaced the same way.
-- (Settings are locals so they are not saved: a change here also reaches
-- games already under way.)
local spawn_cap = 6         -- most peoples (human and AI) in the world
local spawn_chance = 15     -- percent chance each turn, below the cap
local spawn_min_sq_dist = 64 -- squared distance kept from any city
spawned_count = 0

local spawn_terrains = { Grassland = true, Plains = true, Forest = true,
                         Hills = true }

-- The embedded nations of this ruleset that are not peoples.
local not_peoples = { ["Animal Kingdom"] = true, ["Barbarian"] = true,
                      ["Pirate"] = true,
                      -- the Heavenly Kingdom (see "the Heavenly Kingdom")
                      ["Heavenly Jerusalem"] = true,
                      ["King Arthur's Britain"] = true,
                      ["Cúchulain's Ulster"] = true,
                      ["Kulkulkan's Kingdom"] = true,
                      ["Anunnaki"] = true, ["North Pole"] = true }

local function count_peoples()
  local n = 0
  for p in players_iterate() do
    if p.is_alive and not not_peoples[p.nation:rule_name()] then
      n = n + 1
    end
  end
  return n
end

local function spawn_site(terrains)
  terrains = terrains or spawn_terrains
  local cities = {}
  for p in players_iterate() do
    for c in p:cities_iterate() do
      table.insert(cities, c.tile)
    end
  end
  local candidates = {}
  for tile in whole_map_iterate() do
    if terrains[tile.terrain:rule_name()] and tile.owner == nil
       and tile:num_units() == 0 then
      local ok = true
      for _i, ct in ipairs(cities) do
        if tile:sq_distance(ct) < spawn_min_sq_dist then
          ok = false
          break
        end
      end
      if ok then
        table.insert(candidates, tile)
      end
    end
  end
  if #candidates == 0 then
    return nil
  end
  return candidates[random(1, #candidates)]
end

function spawn_people(turn, year)
  if not fall_done or flood_state == "rising" or flood_state == "flooded" then
    return
  end
  if count_peoples() >= spawn_cap or random(1, 100) > spawn_chance then
    return
  end
  local site = spawn_site()
  if site == nil then
    return
  end
  spawned_count = spawned_count + 1
  local people = edit.create_player(string.format("People%d", spawned_count),
                                    nil, nil)
  if people == nil then
    return
  end
  edit.player_take_leader_name(people)
  edit.change_government(people, find.government("Tribal"))
  local woman = find.unit_type("Settlers")
  edit.create_unit(people, site, woman, 0, nil, -1)
  edit.create_unit(people, site, woman, 0, nil, -1)
  edit.create_unit(people, site, find.unit_type("Warriors"), 0, nil, -1)
  if flood_state == "waiting" then
    children_of_cain(people, site)
  else
    notify.all(_("Travellers tell of a new people, the %s, in a far land."),
               people.nation:plural_translation())
  end
end
signal.connect("turn_begin", "spawn_people")


-- Catastrophist: newcomers in the Garden. A human who joins a network game
-- before the Fall is given a people of their own: a woman and a man, set
-- down somewhere empty. (After the Fall a newcomer takes over one of the AI
-- peoples instead, with the "take" command.)
function newcomer_joined(username)
  if fall_done then
    return
  end
  local site = spawn_site({ Jungle = true })
  if site == nil then
    return
  end
  local people = edit.create_player(username, nil, nil)
  if people == nil then
    return
  end
  edit.create_unit(people, site, find.unit_type("Settlers"), 0, nil, -1)
  edit.create_unit(people, site, find.unit_type("Man"), 0, nil, -1)
  saturn_favour_newcomer(people)
  notify.all(_("A man and a woman are seen walking in the Garden: the %s have come."),
             people.nation:plural_translation())
end
signal.connect("newcomer", "newcomer_joined")


-- Catastrophist: the Covenant. Once the waters have settled every people
-- knows "The Covenant" (which cannot be researched), and only then can
-- Christianity be discovered. Peoples who arise later, or lose it in some
-- later catastrophe, are given it again.
function give_covenant(announce)
  if flood_state ~= "done" then
    return
  end
  local covenant = find.tech_type("The Covenant")
  for p in players_iterate() do
    if p.is_alive and p.nation:rule_name() ~= "Animal Kingdom"
       and not p:knows_tech(covenant) then
      edit.give_tech(p, covenant, 0, false, "covenant")
    end
  end
  if announce then
    notify.all(_("A rainbow is set in the cloud: a token of the covenant between God and every living creature."))
  end
end

-- After the Fall nobody may stay in the Garden's government (a game whose
-- Fall happened before the Fall moved everyone on is put right here too).
function leave_the_garden(turn, year)
  if not fall_done then
    return
  end
  local adamic, tribal = find.government("Adamic"), find.government("Tribal")
  for p in players_iterate() do
    if p.government == adamic and p.nation:rule_name() ~= "Animal Kingdom" then
      edit.change_government(p, tribal)
    end
  end
end
signal.connect("turn_begin", "leave_the_garden")

-- Peoples that arose before they were given proper leader names (named
-- "People1", "People2", ...) take one of their nation's leader names.
function name_new_peoples(turn, year)
  for p in players_iterate() do
    if p.name:match("^People%d+$") then
      edit.player_take_leader_name(p)
    end
  end
end
signal.connect("turn_begin", "name_new_peoples")

function covenant_turn(turn, year)
  give_covenant(false)
end
signal.connect("turn_begin", "covenant_turn")


-- Catastrophist: the snake. "I will put enmity between thee and the woman."
-- A snake lies hidden (seen only from beside it). When someone moves next to
-- one unawares, it strikes first, and most likely kills; if it misses, it is
-- killed, for it has no defence. Snakes came with the Fall: any found in the
-- Garden (where the game's first animals may put them) are taken away.
local snake_strike = 0.7        -- chance a snake kills whoever stumbles on it
local snake_strike_woman = 0.85 -- and a woman, with whom it has enmity

local function animal_kingdom()
  for p in players_iterate() do
    if p.nation:rule_name() == "Animal Kingdom" then
      return p
    end
  end
  return nil
end

function snake_discovered(unit, src_tile, dst_tile)
  if not unit:exists() or unit.owner.nation:rule_name() == "Animal Kingdom" then
    return
  end
  local animals = animal_kingdom()
  if animals == nil then
    return
  end
  local snake
  for adj in dst_tile:square_iterate(1) do
    if snake == nil and adj.id ~= dst_tile.id then
      for u in adj:units_iterate() do
        if u.owner == animals and u.utype:rule_name() == "Snake" then
          snake = u
        end
      end
    end
  end
  if snake == nil then
    return
  end
  local owner = unit.owner
  local victim = unit.utype:name_translation()
  local chance = unit.utype:rule_name() == "Settlers" and snake_strike_woman
                 or snake_strike
  if random(1, 1000) <= 1000 * chance then
    notify.event(owner, dst_tile, E.UNIT_LOST_MISC, _("A snake strikes from hiding and kills your %s."),
                  victim)
    edit.unit_kill(unit, "killed", animals)
  else
    notify.event(owner, dst_tile, E.UNIT_WIN_ATT, _("Your %s comes upon a snake, and kills it before it can strike."),
                  victim)
    edit.unit_kill(snake, "killed", owner)
  end
end
signal.connect("unit_moved", "snake_discovered")

function no_snakes_in_the_garden(turn, year)
  if fall_done then
    return
  end
  local animals = animal_kingdom()
  if animals == nil then
    return
  end
  local snakes = {}
  for u in animals:units_iterate() do
    if u.utype:rule_name() == "Snake" then
      table.insert(snakes, u)
    end
  end
  for _i, u in ipairs(snakes) do
    edit.unit_kill(u, "disbanded", nil)
  end
end
signal.connect("turn_begin", "no_snakes_in_the_garden")

-- Catastrophist: subjective consciousness is learned, not discovered.
-- Julian Jaynes argued that the inner self that rehearses the future and
-- tells over the past is taught by parents to their children. So a people
-- that could research Subjective Consciousness (rule name Philosophy) may
-- instead pick it up from peoples it has met who already have it - the
-- nearer their cities, the likelier. (Discovering it by research is still
-- possible, but slow by comparison.)
local consciousness_chance = 0.12    -- per turn, from a neighbour next door
local consciousness_reach = 24       -- tiles at which the chance falls to nothing

local function not_a_people(p)
  local n = p.nation:rule_name()
  return n == "Animal Kingdom" or n == "Barbarian" or n == "Pirate"
         or is_heavenly(p)
end

local function nearest_cities(a, b)
  local best
  for ca in a:cities_iterate() do
    for cb in b:cities_iterate() do
      local d = math.sqrt(ca.tile:sq_distance(cb.tile))
      if best == nil or d < best then
        best = d
      end
    end
  end
  return best
end

function consciousness_spreads(turn, year)
  local tech = find.tech_type("Philosophy")
  local knowers = {}
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) and p:knows_tech(tech) then
      table.insert(knowers, p)
    end
  end
  if #knowers == 0 then
    return
  end
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) and p:can_research(tech) then
      local stay = 1.0
      local teacher
      for _i, k in ipairs(knowers) do
        local dipl = p:diplstate(k)
        if dipl ~= nil and dipl ~= "Never met" then
          local d = nearest_cities(p, k)
          if d ~= nil and d < consciousness_reach then
            local c = consciousness_chance * (1 - d / consciousness_reach)
            stay = stay * (1 - c)
            if teacher == nil then
              teacher = k
            end
          end
        end
      end
      if teacher ~= nil and random(1, 10000) > 10000 * stay then
        edit.give_tech(p, tech, 0, false, "consciousness")
        notify.player(p, _("Living alongside the %s, your people come to hear their own thoughts as their own: they learn %s."),
                      teacher.nation:plural_translation(), tech:name_translation())
      end
    end
  end
end
signal.connect("turn_begin", "consciousness_spreads")


-- Catastrophist: the Heavenly Kingdom. When Saturn Worship is first learned,
-- men look up and see a kingdom in the sky above the warm pole, where Saturn
-- stands: the world-wide memory of a ruler at the pole who rewards the nice
-- and smites the naughty. It is played by the AI under a plain white flag,
-- ruled by one of the rota below. It has no women, founds no cities and
-- takes none (see the rulesets), does not treat with mortals and is at peace
-- with every people. It does not count as a people.
-- heavenly_state: nil (not yet seen), "reigning" (before the Flood), "gone"
-- (passed away in the Flood), "restored" (seen again after the Flood).
heavenly_state = nil
heavenly_ruler = nil      -- nation rule name of the present (or last) ruler

-- { nation rule name, leader, capital }
local heavenly_rota = {
  { "Heavenly Jerusalem", "Michael the Archangel", "Jerusalem" },
  { "King Arthur's Britain", "Arthur", "Camelot" },
  { "Cúchulain's Ulster", "Cúchulain", "Ulster" },
  { "Kulkulkan's Kingdom", "Kulkulkan", "Yucatan" },
  { "Anunnaki", "Enlil", "Babylon" },
}
local heavenly_nations = { ["North Pole"] = true }
for _i, r in ipairs(heavenly_rota) do
  heavenly_nations[r[1]] = true
end

function is_heavenly(p)
  return heavenly_nations[p.nation:rule_name()] == true
end

function heavenly_kingdom()
  for p in players_iterate() do
    if p.is_alive and is_heavenly(p) then
      return p
    end
  end
  return nil
end

-- A site a few rows in from the edge at the given pole (1 north, -1 south),
-- clear of cities and units. If the pole is all sea, land is raised there.
local function heavenly_site(pole, warm)
  local cities = {}
  for p in players_iterate() do
    for c in p:cities_iterate() do
      table.insert(cities, c.tile)
    end
  end
  local land, sea = {}, {}
  for tile in whole_map_iterate() do
    local lat = pole * tile:latitude()
    if lat >= 750 and lat <= 950 and tile:num_units() == 0
       and tile.owner == nil then
      local ok = true
      for _i, ct in ipairs(cities) do
        if tile:sq_distance(ct) < 36 then
          ok = false
          break
        end
      end
      if ok then
        if tile.terrain:class_name() == "Oceanic" then
          table.insert(sea, tile)
        else
          table.insert(land, tile)
        end
      end
    end
  end
  if #land > 0 then
    local site = land[random(1, #land)]
    -- No city stands on glacier: the castle's own tile is a hill of
    -- frozen ground amid the ice (the glacier about it still feeds it).
    if site.terrain:rule_name() == "Glacier" then
      edit.change_terrain(site, find.terrain("Tundra"))
    end
    return site
  end
  if #sea == 0 then
    return nil
  end
  local site = sea[random(1, #sea)]
  local ground = find.terrain(warm and "Grassland" or "Glacier")
  for t in site:square_iterate(1) do
    if t.terrain:class_name() == "Oceanic" and t:num_units() == 0 then
      edit.change_terrain(t, ground)
    end
  end
  if not warm then
    edit.change_terrain(site, find.terrain("Tundra"))
  end
  if site.terrain:class_name() == "Oceanic" then
    return nil
  end
  return site
end

-- Choose a ruler from the rota, never the one named in 'not_this'.
local function heavenly_pick(rota, not_this)
  local choices = {}
  for _i, r in ipairs(rota) do
    if r[1] ~= not_this then
      table.insert(choices, r)
    end
  end
  return choices[random(1, #choices)]
end

-- Keep the kingdom at peace with every people (the script alone decides
-- its wars), in its own government, and as learned as the wisest people.
local function heavenly_upkeep(king)
  local monarchy = find.government("Monarchy")
  if king.government ~= monarchy then
    edit.change_government(king, monarchy)
  end
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) then
      local ds = king:diplstate(p)
      if ds ~= "Peace" and ds ~= "Alliance" and ds ~= "Team" then
        edit.set_diplstate(king, p, "Peace")
      end
    end
  end
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) then
      for id = 0, 200 do
        local tech = find.tech_type(id)
        if tech == nil then
          break
        end
        if p:knows_tech(tech) and not king:knows_tech(tech) then
          edit.give_tech(king, tech, 0, false, "heavenly")
        end
      end
    end
  end
end

local function heavenly_found(entry, pole, warm)
  local site = heavenly_site(pole, warm)
  if site == nil then
    log.error("The Heavenly Kingdom found no place at the pole.")
    return nil
  end
  local king = edit.create_player(entry[2], find.nation_type(entry[1]), nil)
  if king == nil then
    log.error("The Heavenly Kingdom found no free player slot.")
    return nil
  end
  heavenly_ruler = entry[1]
  edit.change_government(king, find.government("Monarchy"))
  edit.city_create(king, site, entry[3], nil)
  local city = site:city()
  if city == nil then
    log.error("The Heavenly Kingdom could not build its city at the pole.")
  end
  if city ~= nil then
    edit.create_building(city, find.building_type("Celestial Castle"))
  end
  heavenly_upkeep(king)
  return king
end

function heavenly_appears(tech, player, source)
  if heavenly_state ~= nil or tech:rule_name() ~= "Polytheism"
     or not fall_done or flood_state ~= "none" and flood_state ~= "waiting" then
    return
  end
  heavenly_state = "trying"
  local pole = pole_flipped and -1 or 1
  local king = heavenly_found(heavenly_pick(heavenly_rota, nil), pole, true)
  if king == nil then
    heavenly_state = nil
    return
  end
  heavenly_state = "reigning"
  notify.all(_("The %s look up to Saturn and see a kingdom in the sky above the %s pole: %s reigns there, and will judge the peoples."),
             player.nation:plural_translation(),
             pole == 1 and _("north") or _("south"), king.name)
end
signal.connect("tech_researched", "heavenly_appears")

-- At the Flood the kingdom passes away: its city and all its host are
-- taken up, and the player is no more.
function heavenly_departs()
  if heavenly_state ~= "reigning" then
    return
  end
  heavenly_state = "gone"
  local king = heavenly_kingdom()
  if king == nil then
    return
  end
  local name = king.name
  for u in king:units_iterate() do
    edit.unit_kill(u, "disbanded", nil)
  end
  for c in king:cities_iterate() do
    edit.remove_city(c)
  end
  notify.all(_("As the waters rise, the kingdom in the sky passes away: %s and all his host are taken up out of sight, and Saturn's light grows dim."),
             name)
end

-- After the Flood the kingdom is seen again, always above the north pole,
-- where the old sun once stood - now a land of snow and ice. Its ruler is
-- never the one who reigned before, and Father Christmas may reign now.
local function heavenly_restored()
  local saturn = find.tech_type("Polytheism")
  local known = false
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) and p:knows_tech(saturn) then
      known = true
      break
    end
  end
  if not known then
    return
  end
  local rota = {}
  for _i, r in ipairs(heavenly_rota) do
    table.insert(rota, r)
  end
  table.insert(rota, { "North Pole", "Father Christmas", "North Pole" })
  heavenly_state = "restoring"
  local king = heavenly_found(heavenly_pick(rota, heavenly_ruler), 1, false)
  if king == nil then
    heavenly_state = "gone"
    return
  end
  heavenly_state = "restored"
  notify.all(_("Above the north pole, where the old sun once stood, a kingdom is seen in the sky again: %s reigns there over the snow and ice."),
             king.name)
end

function heavenly_turn(turn, year)
  if flood_state == "done"
     and (heavenly_state == nil or heavenly_state == "gone") then
    heavenly_restored()
  end
  if heavenly_state ~= "reigning" and heavenly_state ~= "restored" then
    return
  end
  local king = heavenly_kingdom()
  if king ~= nil then
    heavenly_upkeep(king)
  end
end
signal.connect("turn_begin", "heavenly_turn")


-- Catastrophist: prophets. After the Flood the gods fall silent for most
-- people (Jaynes); a few still hear them. Once a people knows Prophecy,
-- prophets come out of the wilderness near its cities. A wild prophet
-- belongs to the Animal Kingdom, so he is no one's: a soldier who meets
-- him may take him (Capture Units) or kill him. Prophets read the times
-- (how a people's deeds are weighed), stir cities to change sides, and
-- their deaths have unforeseeable consequences.
--
-- Wickedness: every people has a score (global wicked_<player id>, since
-- only plain values are saved) that rises with bloodshed and fades; "wrath"
-- is the same for the whole world. The prophets read these; later the
-- Heavenly Kingdom will judge by them.
wrath = 0
local wicked_decay = 0.04
local wicked_kill = 1
local wicked_per_city = 8
local wicked_prophet_killed = 10
local prophet_arise_chance = 6     -- percent a turn, while below the caps
local prophet_wild_cap = 3
local prophet_total_cap = 6
local prophet_read_chance = 20     -- percent a turn, beside a city
local prophet_win_city = 2         -- percent a turn: a foreign city goes over
local prophet_unsettle_city = 1    -- percent a turn: a city breaks away
local prophet_return_wild = 1      -- percent a turn: a prophet in service leaves

local function wicked_key(p)
  return "wicked_" .. id_of(p)
end

function wickedness(p)
  return _G[wicked_key(p)] or 0
end

local function add_wickedness(p, amount)
  if p ~= nil and not not_a_people(p) then
    _G[wicked_key(p)] = wickedness(p) + amount
    wrath = wrath + amount
  end
end

local function is_prophet(unit)
  return unit.utype:rule_name() == "Prophet"
end

local function prophets_iterate_all()
  local list = {}
  for p in players_iterate() do
    if p.is_alive then
      for u in p:units_iterate() do
        if is_prophet(u) then
          table.insert(list, u)
        end
      end
    end
  end
  return list
end

-- Cities in or next to the tile.
local function cities_beside(tile)
  local list = {}
  for t in tile:square_iterate(1) do
    local c = t:city()
    if c ~= nil then
      table.insert(list, c)
    end
  end
  return list
end

local function is_capital(city)
  return city:has_building(find.building_type("Palace"))
end

-- Pick from a list of { item, weight }.
local function weighted_pick(list)
  local total = 0
  for _i, e in ipairs(list) do
    total = total + e[2]
  end
  if total <= 0 then
    return nil
  end
  local roll = random(1, 1000) * total / 1000
  for _i, e in ipairs(list) do
    roll = roll - e[2]
    if roll <= 0 then
      return e[1]
    end
  end
  return list[#list][1]
end

-- Bloodshed and cruelty, counted after the Fall.
function wicked_unit_lost(unit, owner, reason, killer)
  if not fall_done or reason ~= "killed" or killer == nil or killer == owner
     or not_a_people(killer) then
    return
  end
  if is_prophet(unit) then
    add_wickedness(killer, wicked_prophet_killed)
  elseif not is_animal_player(owner) then
    add_wickedness(killer, wicked_kill)
  end
end
signal.connect("unit_lost", "wicked_unit_lost")

function wicked_city_destroyed(city, loser, destroyer)
  if fall_done and not packing_up and destroyer ~= nil and destroyer ~= loser then
    add_wickedness(destroyer, wicked_per_city)
  end
  return false
end
signal.connect("city_destroyed", "wicked_city_destroyed")

function wicked_turn(turn, year)
  wrath = wrath * (1 - wicked_decay)
  for p in players_iterate() do
    local w = _G[wicked_key(p)]
    if w ~= nil then
      _G[wicked_key(p)] = w * (1 - wicked_decay)
    end
  end
end
signal.connect("turn_begin", "wicked_turn")

-- Prophets come out of the wilderness, most often near the wicked.
local function prophet_site(city)
  local wild, near = {}, {}
  for t in city.tile:circle_iterate(40) do
    local d = t:sq_distance(city.tile)
    if d >= 9 and t.terrain:class_name() ~= "Oceanic" and t:city() == nil
       and t:num_units() == 0 then
      if t.owner == nil then
        table.insert(wild, t)
      else
        table.insert(near, t)
      end
    end
  end
  if #wild > 0 then
    return wild[random(1, #wild)]
  elseif #near > 0 then
    return near[random(1, #near)]
  end
  return nil
end

function prophets_arise(turn, year)
  if flood_state ~= "done" then
    return
  end
  local animals = animal_kingdom()
  if animals == nil then
    return
  end
  local wild, total = 0, 0
  for _i, u in ipairs(prophets_iterate_all()) do
    total = total + 1
    if u.owner == animals then
      wild = wild + 1
    end
  end
  if wild >= prophet_wild_cap or total >= prophet_total_cap
     or random(1, 100) > prophet_arise_chance then
    return
  end
  local prophecy = find.tech_type("Prophecy")
  local choices = {}
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) and p:knows_tech(prophecy) then
      for c in p:cities_iterate() do
        table.insert(choices, { c, 1 + wickedness(p) / 5 })
      end
    end
  end
  local city = weighted_pick(choices)
  if city == nil then
    return
  end
  local site = prophet_site(city)
  if site == nil then
    return
  end
  edit.create_unit(animals, site, find.unit_type("Prophet"), 0, nil, -1)
  notify.player(city.owner, _("A prophet has come out of the wilderness near %s, crying aloud."),
                city.name)
end
signal.connect("turn_begin", "prophets_arise")

-- Wild prophets walk from city to city; the AI is not left to move them.
local function prophet_goal(prophet)
  local choices = {}
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) then
      for c in p:cities_iterate() do
        if c.tile:sq_distance(prophet.tile) <= 200 then
          table.insert(choices, { c, 1 + wickedness(p) / 5 })
        end
      end
    end
  end
  local c = weighted_pick(choices)
  return c and c.tile or nil
end

local prophet_goals = {}   -- unit id -> tile (not saved; chosen again)

local function prophet_step(prophet, goal)
  local here = prophet.tile
  local best, best_d = nil, here:sq_distance(goal)
  for adj in here:square_iterate(1) do
    local d = adj:sq_distance(goal)
    if d < best_d and adj.terrain:class_name() ~= "Oceanic"
       and adj:city() == nil and adj:num_units() == 0 then
      best, best_d = adj, d
    end
  end
  if best ~= nil then
    edit.unit_move(prophet, best, 0, nil, false, false, false, false, false)
  end
end

function prophets_walk(player, is_new_phase)
  if not is_animal_player(player) then
    return
  end
  for _i, u in ipairs(prophets_iterate_all()) do
    if u.owner == player then
      local preaching = #cities_beside(u.tile) > 0
      if not preaching or random(1, 100) <= 30 then
        local goal = prophet_goals[u.id]
        if goal == nil or goal:sq_distance(u.tile) <= 2 then
          goal = prophet_goal(u)
          prophet_goals[u.id] = goal
        end
        if goal ~= nil then
          prophet_step(u, goal)
        end
      end
      edit.unit_add_movepoints(u, -1000000)
    end
  end
end
signal.connect("player_phase_begin", "prophets_walk")

-- Reading the times: what a prophet tells a people of its own deeds.
local readings = {
  { 3,    "The prophet looks long at %s and is silent. The people take it for a blessing." },
  { 10,   "In %s the prophet cries: \"You have done evil in the sight of the Lord; turn from it while there is time.\"" },
  { 25,   "In %s the prophet tears his cloak: \"Your hands are full of blood. The heavens keep account of it.\"" },
  { 1e9,  "In %s the prophet will not eat or drink: \"Woe to this people! The day of reckoning is near, and none shall escape it.\"" },
}
local world_readings = {
  { 5,   "The prophet says the world is quiet, as it was before the waters." },
  { 20,  "The prophet says the peoples are stirring up the heavens against them." },
  { 50,  "The prophet says the whole earth is filled with violence, as in the days of Noah." },
  { 1e9, "The prophet says the end of the age is coming, and the gods will no longer be mocked." },
}

local function reading(list, value)
  for _i, r in ipairs(list) do
    if value < r[1] then
      return r[2]
    end
  end
  return list[#list][2]
end

local function prophet_reads(prophet, city, own)
  local people = city.owner
  notify.player(people, _(reading(readings, wickedness(people))), city.name)
  if own then
    -- A prophet in service speaks plainly, and of the world as well.
    notify.player(people, _(reading(world_readings, wrath)))
  end
end

-- A people for a city that breaks away: a neighbour, or a new people.
local function breakaway_to(city)
  if random(1, 100) <= 50 then
    local best, best_d
    for p in players_iterate() do
      if p.is_alive and p ~= city.owner and not not_a_people(p) then
        for c in p:cities_iterate() do
          local d = c.tile:sq_distance(city.tile)
          if d <= 100 and (best_d == nil or d < best_d) then
            best, best_d = p, d
          end
        end
      end
    end
    if best ~= nil then
      return best
    end
  end
  if city.size < 3 then
    return nil
  end
  spawned_count = spawned_count + 1
  local people = edit.create_player(string.format("People%d", spawned_count),
                                    nil, nil)
  if people == nil then
    return nil
  end
  edit.player_take_leader_name(people)
  edit.change_government(people, find.government("Tribal"))
  for id = 0, 200 do
    local tech = find.tech_type(id)
    if tech == nil then
      break
    end
    if city.owner:knows_tech(tech) then
      edit.give_tech(people, tech, 0, false, "breakaway")
    end
  end
  return people
end

local function city_goes_over(city, to, why)
  local from = city.owner
  local name = city.name
  if edit.city_defect(city, to) then
    notify.all(_("%s: %s goes over from the %s to the %s."), why, name,
               from.nation:plural_translation(), to.nation:plural_translation())
  end
end

function prophets_preach(turn, year)
  if flood_state ~= "done" then
    return
  end
  local animals = animal_kingdom()
  for _i, u in ipairs(prophets_iterate_all()) do
    local master = u.owner
    local wild = master == animals
    local read = false
    for _j, city in ipairs(cities_beside(u.tile)) do
      local people = city.owner
      if not not_a_people(people) then
        if not read and (wild or people == master)
           and random(1, 100) <= prophet_read_chance then
          prophet_reads(u, city, not wild)
          read = true
        end
        if not is_capital(city) then
          if not wild and people ~= master
             and random(1, 100) <= prophet_win_city then
            city_goes_over(city, master,
                           _("Stirred by the words of a prophet"))
          elseif (wild or people == master)
                 and random(1, 100) <= prophet_unsettle_city then
            local to = breakaway_to(city)
            if to ~= nil then
              city_goes_over(city, to, _("Unsettled by a prophet"))
            end
          end
        end
      end
    end
    -- A prophet in service may go back into the wilderness.
    if not wild and animals ~= nil and u.tile:city() == nil
       and random(1, 100) <= prophet_return_wild then
      local tile = u.tile
      notify.player(master, _("Your prophet leaves your service and goes back into the wilderness."))
      edit.unit_kill(u, "disbanded", nil)
      if tile:num_units() == 0 then
        edit.create_unit(animals, tile, find.unit_type("Prophet"), 0, nil, -1)
      end
    end
  end
end
signal.connect("turn_begin", "prophets_preach")

-- The death of a prophet: what follows cannot be foreseen. Its marks on a
-- city last until the turn kept in unrest_until_<city id> /
-- relief_until_<city id>.
local function mark_city(city, kind, turns)
  local names = { unrest = "Smouldering Unrest", relief = "Relief" }
  local other = kind == "unrest" and "relief" or "unrest"
  -- A new mark takes the place of the opposite one.
  local other_building = find.building_type(names[other])
  if city:has_building(other_building) then
    edit.remove_building(city, other_building)
    _G[other .. "_until_" .. id_of(city)] = nil
  end
  edit.create_building(city, find.building_type(names[kind]))
  _G[kind .. "_until_" .. id_of(city)] = game.current_turn() + turns
end

local function nearest_cities_of(p, tile, n)
  local list = {}
  for c in p:cities_iterate() do
    table.insert(list, { c, c.tile:sq_distance(tile) })
  end
  table.sort(list, function(a, b) return a[2] < b[2] end)
  local out = {}
  for i = 1, math.min(n, #list) do
    table.insert(out, list[i][1])
  end
  return out
end

function prophet_martyred(unit, owner, reason, killer)
  if not is_prophet(unit) or reason ~= "killed" or killer == nil
     or killer == owner or not_a_people(killer) then
    return
  end
  local roll = random(1, 100)
  if roll <= 45 then
    notify.player(killer, _("The prophet is dead, and his words die with him."))
  elseif roll <= 80 then
    local cities = nearest_cities_of(killer, unit.tile, random(1, 3))
    for _i, c in ipairs(cities) do
      mark_city(c, "unrest", random(8, 20))
    end
    notify.player(killer, _("The prophet is dead, but the people do not forget him: unrest smoulders in your cities."))
  else
    local cities = nearest_cities_of(killer, unit.tile, random(1, 2))
    for _i, c in ipairs(cities) do
      mark_city(c, "relief", random(5, 10))
    end
    notify.player(killer, _("The prophet is dead, and your people are glad of the quiet."))
  end
end
signal.connect("unit_lost", "prophet_martyred")

function prophet_marks_fade(turn, year)
  local marks = { unrest = find.building_type("Smouldering Unrest"),
                  relief = find.building_type("Relief") }
  for p in players_iterate() do
    for c in p:cities_iterate() do
      for kind, building in pairs(marks) do
        if c:has_building(building) then
          local key = kind .. "_until_" .. id_of(c)
          local until_turn = _G[key]
          if until_turn == nil or turn >= until_turn then
            edit.remove_building(c, building)
            _G[key] = nil
          end
        end
      end
    end
  end
end
signal.connect("turn_begin", "prophet_marks_fade")


-- Catastrophist: Saturn and the blessing of the Garden.
--
-- "I will greatly multiply thy sorrow and thy conception": before the Fall
-- conception is rare. With no Moon and no seasons, the only rhythm in the
-- Garden is Saturn's light, which waxes and wanes irregularly. While it burns
-- bright some cities are blessed and can bear Women (the "Blessing" counter,
-- which Women require); each blessing lasts until a woman is born of it. The more cities a people
-- has, the fewer are blessed, the seldomer Saturn favours a new settlement,
-- and the likelier Women are to give up a settlement where beasts prowl. After
-- the Fall every city is blessed and none of this applies.
saturn_bright = false
saturn_next_change = 0      -- the turn Saturn's light changes again
refused_cities = {}         -- ids of new settlements that were not blessed

local saturn_bright_turns = { 3, 6 }
local saturn_dim_turns = { 6, 12 }
local blessing_half = 6         -- cities at which half the cities are blessed
local blessing_steep = 3        -- how sharply blessings fall with more cities
local footloose_per_beast = 0.05  -- chance per beast nearby a city loses heart
local footloose_max = 0.5
local footloose_reach_sq = 10   -- "nearby": within about three tiles

local function peoples_cities(player)
  local n = 0
  for _c in player:cities_iterate() do
    n = n + 1
  end
  return n
end

-- The chance that a people with this many cities is blessed.
local function blessing_chance(cities)
  return 1 / (1 + (cities / blessing_half) ^ blessing_steep)
end

local function is_people(player)
  local nation = player.nation:rule_name()
  return nation ~= "Animal Kingdom" and nation ~= "Barbarian"
         and nation ~= "Pirate"
end

local function set_blessed(city, blessed)
  local blessing = find.counter("Blessing")
  local now = blessing:get(city)
  if blessed and now < 1 then
    blessing:increase(city)
  elseif not blessed and now > 0 then
    blessing:zero(city)
  end
end

-- A blessing, once given, lasts until a woman is born of it, however long
-- that takes: conceived while Saturn is bright, born perhaps after it dims.
-- When Saturn turns bright, cities without one may be given one.
local function bless_cities()
  for p in players_iterate() do
    if is_people(p) then
      local chance = blessing_chance(peoples_cities(p))
      for c in p:cities_iterate() do
        if random(1, 1000) <= 1000 * chance then
          set_blessed(c, true)
        end
      end
    end
  end
end

local function abandon(city, why)
  local owner = city.owner
  notify.event(owner, city.tile, E.DISASTER, why, city.name)
  pack_up_city(find.building_type("Pack Up"), city)
end

-- Saturn's Favour: in the Garden a new settlement can be founded only while
-- its people has this tech (see the Found City enablers in actions.ruleset).
-- Each turn Saturn gives or withdraws it, by the same odds a settlement used
-- to be blessed by; founding a city uses it up for the rest of the turn.
local function favour_tech()
  return find.tech_type("Saturns Favour")
end

local function set_favour(player, on)
  local tech = favour_tech()
  local has = player:knows_tech(tech)
  if on and not has then
    edit.give_tech(player, tech, 0, false, "saturn")
    notify.event(player, nil, E.GLOBAL_ECO,
                 _("Saturn favours a new settlement: a woman may found a city."))
  elseif not on and has then
    edit.lose_tech(player, tech)
  end
end

-- A newcomer to the Garden is given the favour at once, for a first city.
function saturn_favour_newcomer(player)
  set_favour(player, true)
end

local function roll_favour()
  for p in players_iterate() do
    if is_people(p) and p.is_alive then
      local n = peoples_cities(p)
      local chance = 1
      if n > 0 then
        chance = blessing_chance(n)
        if not saturn_bright then
          chance = chance / 2
        end
      end
      set_favour(p, random(1, 1000) <= 1000 * chance)
    end
  end
end

function saturn_turn(turn, year)
  if fall_done then
    for p in players_iterate() do
      for c in p:cities_iterate() do
        set_blessed(c, true)
      end
      set_favour(p, false)
    end
    return
  end

  -- New settlements that were not blessed are given up.
  local refused = refused_cities
  refused_cities = {}
  for _i, id in ipairs(refused) do
    for p in players_iterate() do
      for c in p:cities_iterate() do
        if c.id == id then
          abandon(c, _("No blessing falls on %s: its people leave it and wander on."))
        end
      end
    end
  end

  -- Saturn's light.
  if saturn_next_change == 0 then
    -- The world begins under a bright Saturn, so the first woman can found
    -- her city; but this is not announced, so the first sight of Saturn as a
    -- woman comes as a surprise after a dim spell.
    saturn_bright = true
    saturn_next_change = turn + random(saturn_bright_turns[1],
                                       saturn_bright_turns[2])
    bless_cities()
  elseif turn >= saturn_next_change then
    saturn_bright = not saturn_bright
    local span = saturn_bright and saturn_bright_turns or saturn_dim_turns
    saturn_next_change = turn + random(span[1], span[2])
    if saturn_bright then
      notify.event(nil, nil, E.GLOBAL_ECO, _("Saturn's bright glow appears in the form of a woman. This is a time of fertility."))
      bless_cities()
    else
      notify.event(nil, nil, E.GLOBAL_ECO, _("Saturn's light grows dim, and the Garden is quiet."))
    end
  end

  roll_favour()

  -- Women give up settlements where beasts prowl.
  local beasts = {}
  for p in players_iterate() do
    if p.nation:rule_name() == "Animal Kingdom" then
      for u in p:units_iterate() do
        table.insert(beasts, u.tile)
      end
    end
  end
  if #beasts == 0 then
    return
  end
  local leaving = {}
  for p in players_iterate() do
    if is_people(p) then
      local n = peoples_cities(p)
      for c in p:cities_iterate() do
        local k = 0
        for _i, bt in ipairs(beasts) do
          if bt:sq_distance(c.tile) <= footloose_reach_sq then
            k = k + 1
          end
        end
        local chance = math.min(footloose_max, footloose_per_beast * k)
        if k > 0 and random(1, 1000) <= 1000 * chance then
          table.insert(leaving, { city = c, cities = n })
        end
      end
    end
  end
  for _i, l in ipairs(leaving) do
    local c = l.city
    if c:exists() then
      if c.size <= 2 and l.cities > 1 then
        abandon(c, _("Afraid of the beasts that prowl about it, the people of %s give up and wander off into the forest."))
      elseif c.size >= 3 then
        local here = c.tile
        c:change_size(-2, nil)
        edit.create_unit(c.owner, here, find.unit_type("Settlers"), 0, nil, -1)
        notify.event(c.owner, here, E.DISASTER, _("Afraid of the beasts, a woman leaves %s for the forest."),
                      c.name)
      end
    end
  end
end
signal.connect("turn_begin", "saturn_turn")

-- A new settlement uses up Saturn's Favour for the rest of the turn, and
-- is blessed with conception by the same chance as the other cities.
-- (Settlements are no longer refused once founded: refused_cities is only
-- kept so that games saved before Saturn's Favour still load.)
function saturn_city_built(city)
  if not fall_done then
    local others = peoples_cities(city.owner) - 1
    local chance = blessing_chance(others)
    if not saturn_bright then
      chance = chance / 2
    end
    set_blessed(city, saturn_bright and random(1, 1000) <= 1000 * chance)
    set_favour(city.owner, false)
  else
    set_blessed(city, true)
  end
end
signal.connect("city_built", "saturn_city_built")

-- The blessing is used up when the woman is born.
function saturn_woman_born(unit, city)
  if not fall_done and unit.utype:rule_name() == "Settlers" then
    set_blessed(city, false)
  end
end
signal.connect("unit_built", "saturn_woman_born")


-- Catastrophist: counsel. Instead of the historian's reports, now and then
-- each people hears a word of counsel about its situation, in its own tab:
-- before its people learn Subjective Consciousness it is the Voice of God
-- that speaks; afterwards only the Soothsayers.
counsel_next = {}       -- by player name: the turn the next counsel comes
counsel_last = {}       -- by player name: the last thing said
local counsel_every = { 8, 16 }

local function knows(player, tech)
  return player:knows_tech(find.tech_type(tech))
end

local function owns_ark(player)
  for u in player:units_iterate() do
    if u.utype:rule_name() == "Ark" then
      return true
    end
  end
  for tile in whole_map_iterate() do
    if tile:has_extra("Ark") and tile:extra_owner("Ark") == player then
      return true
    end
  end
  return false
end

-- Everything that might be said to this people now.
local function counsel_for(p)
  local said = {}
  local function say(text) table.insert(said, text) end
  local cities, manless, near_beasts = 0, 0, 0
  local beast_tiles = {}
  for q in players_iterate() do
    if q.nation:rule_name() == "Animal Kingdom" then
      for u in q:units_iterate() do table.insert(beast_tiles, u.tile) end
    end
  end
  for c in p:cities_iterate() do
    cities = cities + 1
    local man = false
    for u in c.tile:units_iterate() do
      if u.utype:has_flag("Male") then man = true end
    end
    if not man then manless = manless + 1 end
    for _i, bt in ipairs(beast_tiles) do
      if bt:sq_distance(c.tile) <= 10 then near_beasts = near_beasts + 1; break end
    end
  end

  if not fall_done then
    if manless > 0 then
      say(_("A house without a man is barren. Let no dwelling stand without a man to watch over it, or no child will be born there."))
    end
    if not saturn_bright then
      say(_("The Bright One sleeps. Do not grieve. She will wake, and the wombs of your women will bear fruit again."))
    end
    if cities >= 8 then
      say(_("The Garden was given to you to tend, not to fill. The grasping are not blessed, and Saturn seldom favours their new dwellings."))
    end
    if near_beasts >= 2 then
      say(_("The beasts walk close to your dwellings. Where they prowl the women will not stay; set men to guard them."))
    end
    say(_("In the midst of the Garden hangs a fruit. Whoever tastes it shall know good and evil, and the Garden shall be lost to all."))
    say(_("Men are few and costly in the Garden. Do not throw them away upon the beasts."))
  else
    if not knows(p, "Woodworking") then
      say(_("Learn to work the wood. A day is coming when only what is made of wood will float."))
    end
    if flood_state == "waiting" and knows(p, "Woodworking") and not owns_ark(p) then
      say(_("Build a great vessel upon dry land, though men mock you. Let slaves labour upon it, and a man stand over them, or the work will not go on."))
    end
    if flood_state == "waiting" and (omen_stage or 0) >= 2 then
      say(_("The grief of the earth is very great. The fountains of the deep will not be held back for ever."))
    end
    if flood_state == "waiting" and not first_blood then
      say(_("Your hands are yet clean of your brother's blood. Keep them so while you may: blood cries out from the ground."))
    end
    if flood_state == "waiting" and knows(p, "Bronze Working") then
      say(_("What is cast in bronze will be remembered only if bronze is carried through the waters."))
    end
    if flood_state == "done" then
      say(_("The bow is set in the cloud. The world is new-washed: the seas lie open, and paths of learning that were shut before the waters are open now."))
    end
    say(_("Tread carefully in the long grass. The serpent strikes at the heel of the unwary."))
    say(_("A beaten beast may bow its head to you. Do not slay every one that falls."))
  end
  return said
end

function counsel_turn(turn, year)
  for p in players_iterate() do
    if p:is_human() and p.is_alive then
      local due = counsel_next[p.name]
      if due == nil then
        counsel_next[p.name] = turn + random(counsel_every[1], counsel_every[2])
      elseif turn >= due then
        counsel_next[p.name] = turn + random(counsel_every[1], counsel_every[2])
        local said = counsel_for(p)
        local choices = {}
        for _i, s in ipairs(said) do
          if s ~= counsel_last[p.name] then table.insert(choices, s) end
        end
        if #choices == 0 then choices = said end
        local text = choices[random(1, #choices)]
        counsel_last[p.name] = text
        if knows(p, "Philosophy") then
          notify.page(p, _("The Soothsayers"), _("The Soothsayers say:"), text)
        else
          local heard = fall_done and _("A voice is heard in the wilderness:")
                        or _("A voice is heard in the Garden:")
          notify.page(p, _("The Voice of God"), heard, text)
        end
      end
    end
  end
end
signal.connect("turn_begin", "counsel_turn")


-- Catastrophist: the earth filled with violence. Between the Fall and the
-- Flood life and civilization are fluid: new peoples arise strong (the
-- children of Cain, who build cities and work bronze, and who strike
-- first, like Lamech); great tribes break apart; the giants take wives of
-- the daughters of men; and the warrior in the sky before Saturn hurls
-- thunderbolts. Everything scales with the size of the greatest people, so
-- a small people is not crushed.

local function largest_cities()
  local best = 0
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) then
      best = math.max(best, p:num_cities())
    end
  end
  return best
end

local function free_land_near(tile, radius_sq)
  local list = {}
  for t in tile:circle_iterate(radius_sq) do
    if t.terrain:class_name() ~= "Oceanic" and t:city() == nil
       and t:num_units() == 0 then
      table.insert(list, t)
    end
  end
  if #list == 0 then
    return nil
  end
  return list[random(1, #list)]
end

-- The children of Cain: a people that arises before the Flood comes with
-- more women and soldiers the greater the greatest people is, and with
-- bronze (Tubal-cain, instructer of every artificer in brass and iron).
local cain_lamech_chance = 3      -- percent a turn, while at peace nearby
local cain_lamech_reach = 15      -- tiles between nearest cities

function children_of_cain(people, site)
  local big = largest_cities()
  local woman = find.unit_type("Settlers")
  for _i = 1, math.floor(big / 4) do
    edit.create_unit(people, free_land_near(site, 5) or site, woman, 0, nil, -1)
  end
  edit.give_tech(people, find.tech_type("Bronze Working"), 0, false, "cain")
  local soldier = find.unit_type("Phalanx")
  for _i = 1, math.floor(big / 3) do
    edit.create_unit(people, free_land_near(site, 5) or site, soldier, 0, nil, -1)
  end
  _G["cainite_" .. id_of(people)] = 1
  notify.all(_("Travellers tell of a new people, the %s, children of Cain: they build cities, work bronze, and fear no one."),
             people.nation:plural_translation())
end

-- Lamech's boast: a people of Cain may break the peace with a neighbour.
function cain_turn(turn, year)
  if not fall_done or flood_state ~= "waiting" then
    return
  end
  for c in players_iterate() do
    if c.is_alive and _G["cainite_" .. id_of(c)] == 1 then
      for p in players_iterate() do
        if p ~= c and p.is_alive and not not_a_people(p)
           and c:diplstate(p) == "Peace" then
          local d = nearest_cities(c, p)
          if d ~= nil and d < cain_lamech_reach
             and random(1, 100) <= cain_lamech_chance then
            edit.set_diplstate(c, p, "War")
            notify.all(_("The %s break the peace with the %s. \"If Cain shall be avenged sevenfold,\" they boast, \"truly Lamech seventy and sevenfold.\""),
                       c.nation:plural_translation(),
                       p.nation:plural_translation())
          end
        end
      end
    end
  end
end
signal.connect("turn_begin", "cain_turn")

-- Families scatter: a great tribe does not hold together. Each turn a city
-- far from the capital of a people with many cities may break away, to a
-- neighbour or as a people of its own; less likely if soldiers (not just
-- men) keep it.
local scatter_from = 6          -- cities before any break away
local scatter_reach = 8         -- tiles from the capital that tribal rule holds
local scatter_rate = 0.002      -- per extra city, per unit of distance beyond reach
local scatter_max = 0.015

local function capital_of(p)
  for c in p:cities_iterate() do
    if is_capital(c) then
      return c
    end
  end
  return nil
end

local function has_soldier(city)
  for u in city.tile:units_iterate() do
    local n = u.utype:rule_name()
    if u.utype:has_flag("Male") and n ~= "Man" then
      return true
    end
  end
  return false
end

function scatter_turn(turn, year)
  if not fall_done or flood_state ~= "waiting" then
    return
  end
  local tribal = { Tribal = true, Despotism = true }
  for p in players_iterate() do
    local n = p:num_cities()
    if p.is_alive and not not_a_people(p) and n > scatter_from
       and tribal[p.government:rule_name()] then
      local capital = capital_of(p)
      if capital ~= nil then
        local leaving
        for c in p:cities_iterate() do
          local d = math.sqrt(c.tile:sq_distance(capital.tile))
          if c ~= capital and d > scatter_reach then
            local chance = math.min(scatter_max, scatter_rate * (n - scatter_from)
                                    * (d / scatter_reach))
            if has_soldier(c) then
              chance = chance / 3
            end
            if leaving == nil and random(1, 10000) <= 10000 * chance then
              leaving = c
            end
          end
        end
        if leaving ~= nil then
          local to = breakaway_to(leaving)
          if to ~= nil then
            city_goes_over(leaving, to,
                           _("Far from their chief, the families scatter"))
          end
        end
      end
    end
  end
end
signal.connect("turn_begin", "scatter_turn")

-- The Nephilim. "The sons of God saw the daughters of men that they were
-- fair; and they took them wives." A wild giant close to a city may carry
-- off one of its people; then, now and then, a new giant is born into the
-- world. Each such deed adds to the grief.
local nephilim_chance = 10      -- percent a turn, giant within two tiles
local nephilim_birth = 50       -- percent a taking leads to a new giant
local nephilim_cap = 12         -- most wild giants
local weight_nephilim = 2

function nephilim_turn(turn, year)
  if not fall_done or flood_state ~= "waiting" then
    return
  end
  local animals = find_animal_player()
  if animals == nil then
    return
  end
  local giants = {}
  for u in animals:units_iterate() do
    if u.utype:rule_name() == "Giant" then
      table.insert(giants, u)
    end
  end
  local count = #giants
  for _i, g in ipairs(giants) do
    for t in g.tile:circle_iterate(5) do
      local c = t:city()
      if c ~= nil and not not_a_people(c.owner) and c.size > 1
         and random(1, 100) <= nephilim_chance then
        c:change_size(-1, nil)
        grief = grief + weight_nephilim
        notify.event(c.owner, c.tile, E.DISASTER,
                     _("A giant comes to %s and takes one of its daughters to wife. Population falls by 1."),
                     c.name)
        if count < nephilim_cap and random(1, 100) <= nephilim_birth then
          local site = free_land_near(g.tile, 8)
          if site ~= nil then
            edit.create_unit(animals, site, find.unit_type("Giant"), 0, nil, -1)
            count = count + 1
            notify.event(c.owner, site, E.GLOBAL_ECO,
                         _("There were giants in the earth in those days: a new one is seen near %s."),
                         c.name)
          end
        end
        break
      end
    end
  end
end
signal.connect("turn_begin", "nephilim_turn")

-- Thunderbolts. Before Saturn stands the warrior (Mars), who hurls bolts
-- down the polar column, the more as the grief grows. A bolt strikes men
-- out in the open, most often on hills and mountains, or sets a forest
-- burning.
local bolt_base = 4             -- percent a turn
local bolt_grief = 30           -- more percent at a full grief meter
local bolt_heights = { Hills = 3, Mountains = 4 }

function thunderbolt_turn(turn, year)
  if not fall_done or flood_state ~= "waiting" then
    return
  end
  local chance = bolt_base + bolt_grief * math.min(1, flood_ratio or 0)
  if random(1, 100) > chance then
    return
  end
  local targets = {}
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) then
      for u in p:units_iterate() do
        local t = u.tile
        if t:city() == nil and t.terrain:class_name() ~= "Oceanic" then
          table.insert(targets, { u, bolt_heights[t.terrain:rule_name()] or 1 })
        end
      end
    end
  end
  if #targets > 0 and random(1, 100) <= 70 then
    local u = weighted_pick(targets)
    local owner, tile = u.owner, u.tile
    local what = u.utype:name_translation()
    edit.unit_kill(u, "hp_loss", nil)
    notify.event(owner, tile, E.UNIT_LOST_MISC,
                 _("A thunderbolt falls from the warrior before Saturn and strikes down your %s."),
                 what)
    return
  end
  -- Or a forest catches fire.
  local forests = {}
  for t in whole_map_iterate() do
    if t.terrain:rule_name() == "Forest" and t:num_units() == 0 then
      table.insert(forests, t)
    end
  end
  if #forests > 0 then
    local t = forests[random(1, #forests)]
    edit.change_terrain(t, find.terrain("Plains"))
    if t.owner ~= nil then
      notify.event(t.owner, t, E.DISASTER,
                   _("A thunderbolt falls from the sky and the forest burns."))
    end
  end
end
signal.connect("turn_begin", "thunderbolt_turn")

-- The grail and the Wasteland. After the Fall Saturn is a great bright
-- globe above the pole that gives warmth but not the light by which things
-- grow; that comes from Jupiter behind it. While Earth is a little out of
-- line a crescent of Jupiter shows beside Saturn - the grail - and the land
-- is green. When Earth, Saturn and Jupiter come into one straight line
-- Saturn hides Jupiter wholly, and the land is a wasteland until the
-- crescent shows again. (Percival and the Fisher King - the wounded Saturn,
-- fishing in the waters above - are for later.) Until the Flood.
grail_state = "grail"           -- "grail" or "waste"
grail_next = 0                  -- the turn the alignment changes
local grail_turns = { 15, 30 }  -- green spells
local waste_turns = { 3, 7 }    -- waste spells

local function set_wasteland(on)
  local waste = find.building_type("Wasteland")
  for p in players_iterate() do
    for c in p:cities_iterate() do
      if on and not c:has_building(waste) and not not_a_people(p) then
        edit.create_building(c, waste)
      elseif not on and c:has_building(waste) then
        edit.remove_building(c, waste)
      end
    end
  end
end

function grail_turn(turn, year)
  if not fall_done or flood_state ~= "waiting" then
    if grail_state == "waste" then
      grail_state = "grail"
      set_wasteland(false)
    end
    return
  end
  if grail_next == 0 then
    grail_next = turn + random(grail_turns[1], grail_turns[2])
  elseif turn >= grail_next then
    if grail_state == "grail" then
      grail_state = "waste"
      -- The nearer the Flood, the longer the waste.
      local extra = math.floor(4 * math.min(1, flood_ratio or 0))
      grail_next = turn + random(waste_turns[1], waste_turns[2]) + extra
      notify.event(nil, nil, E.GLOBAL_ECO,
                   _("Earth, Saturn and Jupiter stand in one line: the crescent behind Saturn is gone, and nothing grows. The land is a wasteland."))
    else
      grail_state = "grail"
      grail_next = turn + random(grail_turns[1], grail_turns[2])
      notify.event(nil, nil, E.GLOBAL_ECO,
                   _("The crescent of Jupiter shows again beside Saturn - the grail - and the land grows green."))
    end
  end
  set_wasteland(grail_state == "waste")
end
signal.connect("turn_begin", "grail_turn")


-- (Wrapped in a function: the script has used up Lua's 200 top-level
-- locals. Globals defined inside are still globals.)
;(function()

-- ===========================================================================
-- Catastrophist: the sky, the Grail quest, and the Age of the Gods.
--
-- Everyone sees the same sky. Each change of it is shown to every human
-- player as a picture and a report page ("The Sky"), and announced to all.
-- Before the Flood: the polar column ("the Leg of Fire") joins Saturn to the
-- pole and now and then discharges; the wheel of the winds sweeps the land;
-- as the end nears, bands of cloud cross Saturn's face and a cold spell
-- falls on the far side of the world. The Fisher King lies wounded in his
-- castle in the waters above while the land is waste; a people that finds
-- the castle and asks the question heals him and ends the Wasteland.
-- After the Flood: the Age of the Gods, an unstable time of landscape
-- catastrophes - the new sky, Saturn's sickly return as a black sun, then
-- Jupiter's reign - in which whatever is caught is killed or diminished.
-- ===========================================================================

local sky_reports = {
  grail = {
    tag = "image.sky_grail",
    head = _("The Grail shines beside Saturn"),
    text = _("Saturn stands above the pole, great and warm and still. Beside his rim a thin crescent of fierce white light is showing: Jupiter, hidden behind him, peering past. Saturn stands in the halo of Sin. This crescent is the Grail, and by its light all things grow: the fields are green, the herds fatten, and the people are glad.\n\nIt will not last for ever. Earth wanders a little, Saturn wanders a little, and when the three come into one line the crescent goes out."),
  },
  waste = {
    tag = "image.sky_wasteland",
    head = _("The Wasteland"),
    text = _("Earth, Saturn and Jupiter stand in one straight line, and Saturn hides Jupiter wholly. The crescent is gone. Saturn's light is warm, but it is not the light by which things grow: the grain withers in the ear, the leaves fall, the springs dwindle, and every tile gives half its food.\n\nThe Fisher King lies wounded in his castle in the waters above, and while he is unhealed the land stays waste. Whoever finds the castle and asks the question may heal him. Only one who comes in innocence - not a soldier - can cross into the kingdom in the sky."),
  },
  column = {
    tag = "image.sky_column",
    head = _("The Leg of Fire"),
    text = _("The pillar of light that joins Saturn to the pole - Shu the uplifter, Hurakan the one-legged, the Leg of Fire, the mooring post of heaven - has flashed from glow to fire. It twists like a serpent, it roars, and bolts leap from it down onto the land below."),
  },
  bands = {
    tag = "image.sky_bands",
    head = _("Bands across Saturn"),
    text = _("Dark bands of cloud have crossed the face of Saturn. His light is mottled and sick, and the old people say that this was never seen before. The circle of the gods is breaking; the end of the age is coming."),
  },
  cold = {
    tag = "image.sky_bands",
    head = _("The cold at the end of the age"),
    text = _("A cold such as no one has known comes down on the side of the world turned away from Saturn. Frost lies on the grass at the edge of the world, and the people there complain of the darkness and the cold."),
  },
  fisher = {
    tag = "image.fisher_king",
    head = _("The castle of the Fisher King"),
    text = _("In the waters above, in the ring of shining water about Saturn, stands the castle of the Fisher King. The king is wounded through the thigh - the thigh that is the pillar of the world - and cannot stand or ride; he can only fish from his boat. While he is unhealed, the land is waste."),
  },
  grail_won = {
    tag = "image.grail_won",
    head = _("The question is asked"),
    text = _("\"Whom does the Grail serve?\" The question is asked at last, the Fisher King rises healed, and the crescent shows again beside Saturn. The land grows green.\n\nA people that has asked the question may raise the Grail among men."),
  },
  new = {
    tag = "image.sky_new",
    head = _("The new sky"),
    text = _("The waters have gone down and the sky is new. A small fierce Sun goes up and down, and there are day and night, summer and winter. Saturn has drifted far away and is only a light among lights. The poles are white with ice.\n\nThis is the Age of the Gods. Nothing in it stands still: the sea comes over the land, mountains rise, fire falls from heaven, and whatever is caught in it is killed or made less. Every seventh day is Saturn's day, the day of rest."),
  },
  black = {
    tag = "image.sky_black_saturn",
    head = _("The black Saturn"),
    text = _("Saturn has come back into the sky - but not as he was. He is a black disc with a thin burning rim: the white stone has turned black. The old god of the Golden Age has become a god of death. Trade dwindles under his darkness, the people are afraid, and his priests go from city to city demanding children for his altars."),
  },
  mars = {
    tag = "image.sky_mars",
    head = _("Mars comes near"),
    text = _("The red star has left his road. He hangs over the Earth as large as a shield, dark at the edges and burning, with a tail of dust like a sword and two small moons racing before him: Phobos and Deimos, Terror and Rout. The Babylonians call him Nergal, the burner; the Romans say he is their father.\n\nHe passes in narrow streaks of fire and wind. Cities and camps that lie under one may be burned to the ground or may come through, and a mile away the corn is standing. Walls fall. Armies in the open are in more danger than men in cities. Dust is heaped into hills, iron falls glowing out of the sky, and coasts are eaten away or pushed out. Then the peoples, half mad with fear, turn on one another.\n\nHe will be back in fifteen years."),
  },
  jupiter = {
    tag = "image.sky_jupiter",
    head = _("Jupiter takes the throne"),
    text = _("Out from behind Saturn, where he was hidden all the age before, Jupiter has risen in splendour, and the black Saturn falls away broken. The wheel has slipped from its place: the kings of the old order fall, and a new lord rules the kingdom in the sky."),
  },
}

local function humans()
  local list = {}
  for p in players_iterate() do
    if p.is_alive and p:is_human() then
      table.insert(list, p)
    end
  end
  return list
end

-- Show a sky report (picture and page) to every human player, or to one.
function show_sky(key, only)
  local r = sky_reports[key]
  if r == nil then
    return
  end
  local list = only ~= nil and { only } or humans()
  for _i, p in ipairs(list) do
    server.popup_image(p, r.tag)
    notify.page(p, _("The Sky"), r.head, r.text)
  end
end

-- The polar column stands above the warm pole, where Saturn is.
local function warm_pole()
  return pole_flipped and -1 or 1
end

column_labelled = false

local function label_column()
  if column_labelled then
    return
  end
  local best, best_lat
  local pole = warm_pole()
  for t in whole_map_iterate() do
    local lat = pole * t:latitude()
    if best == nil or lat > best_lat
       or (lat == best_lat and random(1, 4) == 1) then
      best, best_lat = t, lat
    end
  end
  if best ~= nil then
    edit.tile_set_label(best, _("The Leg of Fire"))
    column_labelled = true
  end
end

-- How strongly the column draws thunderbolts to a tile: most near the pole.
function column_pull(tile)
  local lat = warm_pole() * tile:latitude()
  return 1 + math.max(0, lat) / 250
end

-- Kill units out in the open on a tile; return how many died.
local function strike_tile(tile, reason)
  local n = 0
  if tile:city() ~= nil then
    return 0
  end
  local victims = {}
  for u in tile:units_iterate() do
    table.insert(victims, u)
  end
  for _i, u in ipairs(victims) do
    if u:exists() then
      local owner = u.owner
      if not is_animal_player(owner) then
        n = n + 1
      end
      edit.unit_kill(u, reason or "hp_loss", nil)
    end
  end
  return n
end

local scorched = { Forest = "Plains", Jungle = "Swamp", Grassland = "Plains",
                   Plains = "Desert", Swamp = "Grassland" }

-- An arc discharge: the column flashes into fire and a burst of bolts
-- comes down around one place, most often near the pole.
local arc_base = 1               -- percent a turn
local arc_grief = 6              -- more percent at a full grief meter

local function pick_by_pull()
  local list = {}
  for t in whole_map_iterate() do
    if t.terrain:class_name() ~= "Oceanic" then
      table.insert(list, { t, column_pull(t) ^ 2 })
    end
  end
  return weighted_pick(list)
end

local function arc_discharge()
  local centre = pick_by_pull()
  if centre == nil then
    return
  end
  local dead, burnt = 0, 0
  local touched = {}
  for _i = 1, random(4, 8) do
    local t
    for x in centre:circle_iterate(10) do
      if random(1, 6) == 1 then
        t = x
        break
      end
    end
    t = t or centre
    if t.terrain:class_name() ~= "Oceanic" then
      dead = dead + strike_tile(t)
      local to = scorched[t.terrain:rule_name()]
      if to ~= nil and t:city() == nil and random(1, 2) == 1 then
        edit.change_terrain(t, find.terrain(to))
        burnt = burnt + 1
      end
      if t.owner ~= nil then
        touched[t.owner.id] = t.owner
      end
      local c = t:city()
      if c ~= nil and c.size > 1 then
        c:change_size(-1, nil)
      end
    end
  end
  for _id, p in pairs(touched) do
    show_sky("column", p:is_human() and p or nil)
  end
  notify.event(nil, centre, E.DISASTER,
               _("The Leg of Fire flashes and roars, and a storm of thunderbolts comes down on the land."))
end

-- The wheel of the winds: Hurakan, Ehecatl, sweeps a coastal city.
local wind_chance = 3            -- percent a turn

local function coastal(tile)
  for adj in tile:square_iterate(1) do
    if adj.terrain:class_name() == "Oceanic" then
      return true
    end
  end
  return false
end

-- Buildings that stand for a state of the city, not a thing built.
local city_states = { ["Wasteland"] = true, ["Sabbath"] = true,
                      ["Darkness of Saturn"] = true,
                      ["Fimbulwinter"] = true, ["Famine"] = true,
                      ["Smouldering Unrest"] = true, ["Relief"] = true }

local function city_loses_building(c)
  local have = {}
  for id = 0, 200 do
    local b = find.building_type(id)
    if b == nil then
      break
    end
    if c:has_building(b) and b:is_improvement()
       and not city_states[b:rule_name()] then
      table.insert(have, b)
    end
  end
  if #have == 0 then
    return nil
  end
  local b = have[random(1, #have)]
  edit.remove_building(c, b)
  return b
end

local function wheel_of_winds()
  local list = {}
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) then
      for c in p:cities_iterate() do
        if coastal(c.tile) then
          table.insert(list, c)
        end
      end
    end
  end
  if #list == 0 then
    return
  end
  local c = list[random(1, #list)]
  local lost = city_loses_building(c)
  local dead = 0
  for t in c.tile:square_iterate(1) do
    dead = dead + strike_tile(t)
  end
  if c.size > 1 then
    c:change_size(-1, nil)
  end
  if lost ~= nil then
    notify.event(c.owner, c.tile, E.DISASTER,
                 _("Hurakan, the wheel of the winds, comes in from the sea and tears through %s: its %s is thrown down, and people and herds are carried away."),
                 c.name, lost:name_translation())
  else
    notify.event(c.owner, c.tile, E.DISASTER,
                 _("Hurakan, the wheel of the winds, comes in from the sea and tears through %s: people and herds are carried away."),
                 c.name)
  end
end

-- Omens of the end: bands across Saturn, then a cold spell on the far side
-- of the world (the cold that came "at the end of the Golden Age").
sky_bands_shown = false
sky_cold_shown = false

local function cold_spell()
  local pole = warm_pole()
  local frost = { Grassland = "Tundra", Plains = "Tundra", Forest = "Tundra",
                  Swamp = "Tundra", Jungle = "Forest" }
  for t in whole_map_iterate() do
    local lat = pole * t:latitude()
    local to = frost[t.terrain:rule_name()]
    if to ~= nil and lat < -450 and t:city() == nil
       and random(1, 100) <= math.min(80, (-lat - 450) / 4) then
      edit.change_terrain_deferred(t, find.terrain(to))
    end
  end
  edit.terrain_changes_done()
end

local last_grail_state = nil

function sky_turn(turn, year)
  if not fall_done or flood_state ~= "waiting" then
    return
  end
  label_column()
  -- Changes of the alignment.
  if last_grail_state ~= nil and grail_state ~= last_grail_state then
    show_sky(grail_state)
    if grail_state == "waste" then
      if heavenly_kingdom() ~= nil then
        show_sky("fisher")
      end
      red_tower_rises()
    else
      red_tower_falls(nil)
      grail_chooses_a_king()
    end
  end
  last_grail_state = grail_state
  -- The column and the winds.
  local ratio = math.min(1, flood_ratio or 0)
  if random(1, 1000) <= 10 * (arc_base + arc_grief * ratio) then
    arc_discharge()
  end
  if random(1, 100) <= wind_chance then
    wheel_of_winds()
  end
  -- Omens.
  if not sky_bands_shown and ratio >= 0.6 then
    sky_bands_shown = true
    show_sky("bands")
    notify.event(nil, nil, E.GLOBAL_ECO,
                 _("Dark bands of cloud cross the face of Saturn. The circle of the gods is breaking."))
  end
  if not sky_cold_shown and ratio >= 0.85 then
    sky_cold_shown = true
    cold_spell()
    show_sky("cold")
    notify.event(nil, nil, E.GLOBAL_ECO,
                 _("A cold such as no one has known comes down on the far side of the world."))
  end
end
signal.connect("turn_begin", "sky_turn")


-- The Grail quest. While the land is waste, a people's unit that comes
-- within two tiles of the Fisher King's castle (the Heavenly Kingdom's
-- city; only those who are not soldiers may cross its borders) is tested.
-- The first seeker of every people fails, like Percival, who saw the
-- bleeding lance and the Grail borne past and did not ask; he wakes far
-- away in the forest. Later seekers may ask the question - the purer the
-- people, the likelier - or be thrown from the perilous bridge.
local quest_reach_sq = 5
local quest_base = 55            -- percent
local quest_per_wicked = 2       -- less, per point of wickedness
local quest_holy_bonus = 20      -- for a prophet or a monk

-- The castle has a different name under each lord of the kingdom in the sky.
local castle_names = {
  ["Heavenly Jerusalem"] = _("Montsalvatsche"),
  ["King Arthur's Britain"] = _("Caer Sidi"),
  ["Cúchulain's Ulster"] = _("the Glass Tower of the Sea"),
  ["Kulkulkan's Kingdom"] = _("the House of the Feathered Serpent"),
  ["Anunnaki"] = _("the Palace of the Pivot"),
  ["North Pole"] = _("Corbenic"),
}

function castle_name()
  return castle_names[heavenly_ruler or ""] or _("Corbenic")
end

local quest_curse_turns = 7      -- a people that failed may not seek again
local quest_fail_extra = 3       -- turns added to the wasteland by a failure
local quest_pride = 2            -- less percent per city beyond four
local quest_max_per_age = 7      -- times the question may be asked
grail_asked_total = 0

local function castle_city()
  local king = heavenly_kingdom()
  if king == nil then
    return nil
  end
  for c in king:cities_iterate() do
    return c
  end
  return nil
end

local function far_wild_tile(from)
  local list = {}
  for t in whole_map_iterate() do
    if t.terrain:class_name() ~= "Oceanic" and t:city() == nil
       and t:num_units() == 0 and t.owner == nil
       and t:sq_distance(from) >= 200 then
      table.insert(list, t)
    end
  end
  if #list == 0 then
    return nil
  end
  return list[random(1, #list)]
end

local function seeker_at(castle)
  local turn = game.current_turn()
  for t in castle.tile:circle_iterate(quest_reach_sq) do
    for u in t:units_iterate() do
      local p = u.owner
      if not not_a_people(p)
         and (_G["fisher_curse_" .. id_of(p)] or 0) <= turn then
        return u
      end
    end
  end
  return nil
end

-- A Grail Knight for a people, in its capital (or any city).
local function grant_grail_knight(p, why)
  local home
  for c in p:cities_iterate() do
    if home == nil or is_capital(c) then
      home = c
    end
  end
  if home == nil then
    return
  end
  edit.create_unit(p, home.tile, find.unit_type("Grail Knight"), 1, home, -1)
  notify.event(p, home.tile, E.UNIT_BUILT, why, home.name)
end

local function end_wasteland(p)
  grail_state = "grail"
  grail_next = game.current_turn() + random(25, 40)
  set_wasteland(false)
  last_grail_state = "grail"
  local q = find.tech_type("The Question")
  if not p:knows_tech(q) then
    edit.give_tech(p, q, 0, false, "grail")
  end
  _G["grail_asked_" .. id_of(p)] = (_G["grail_asked_" .. id_of(p)] or 0) + 1
  grail_asked_total = grail_asked_total + 1
  ledger_add(p, "question")
  add_wickedness(p, -10)
  red_tower_falls(nil)
  show_sky("grail_won")
  notify.all(_("The %s have asked the question at %s: \"Whom does the Grail serve?\" The Fisher King rises healed, the crescent shows beside Saturn, and the land grows green."),
             p.nation:plural_translation(), castle_name())
  grant_grail_knight(p, _("The seeker who asked the question comes home to %s a Grail Knight."))
end

function grail_quest_turn(turn, year)
  if grail_state ~= "waste" or not fall_done or flood_state ~= "waiting" then
    return
  end
  local castle = castle_city()
  if castle == nil then
    return
  end
  local u = seeker_at(castle)
  if u == nil then
    return
  end
  local p = u.owner
  local what = u.utype:name_translation()
  if grail_asked_total >= quest_max_per_age then
    return    -- seven times the question was asked; the castle stays hidden
  end
  local failed_key = "fisher_failed_" .. id_of(p)
  if _G[failed_key] == nil then
    _G[failed_key] = 1
    _G["fisher_curse_" .. id_of(p)] = game.current_turn() + quest_curse_turns
    grail_next = grail_next + quest_fail_extra
    local away = far_wild_tile(castle.tile)
    show_sky("fisher", p:is_human() and p or nil)
    notify.event(p, castle.tile, E.UNIT_LOST_MISC,
                 _("Your %s comes to %s, the castle of the Fisher King. A bleeding lance is carried through the hall, and a light like the crescent itself is borne past - but your %s does not ask what it means, or whom it serves. In the morning the castle is empty, the bridge is up, and your %s wakes in a wild forest far away."),
                 what, castle_name(), what, what)
    notify.event(p, nil, E.GLOBAL_ECO,
                 _("Sigune, weeping over a dead knight under a linden tree, cries out to your seeker: \"Wretched one! You saw the Grail borne past and did not ask whom it serves! Now the king lies in his pain, and the land is waste the longer for it.\" For seven turns no seeker of yours will find the castle."))
    if away ~= nil then
      edit.unit_teleport(u, away, nil, false, false, false, false, false)
    else
      edit.unit_kill(u, "disbanded", nil)
    end
    return
  end
  local chance = quest_base - quest_per_wicked * wickedness(p)
             - quest_pride * math.max(0, p:num_cities() - 4)
  local n = u.utype:rule_name()
  if n == "Prophet" or n == "Monk" then
    chance = chance + quest_holy_bonus
  end
  chance = math.max(5, math.min(90, chance))
  if random(1, 100) <= chance then
    notify.event(p, castle.tile, E.GLOBAL_ECO,
                 _("Your %s finds the castle of the Fisher King again, and this time asks the question."),
                 what)
    end_wasteland(p)
  else
    notify.event(p, castle.tile, E.UNIT_LOST_MISC,
                 _("Your %s sets foot on the perilous bridge to the castle of the Fisher King, and the bridge rears up and throws your seeker down into the waters below. The blood on your people's hands weighs heavy."),
                 what)
    edit.unit_kill(u, "disbanded", nil)
  end
end
signal.connect("turn_begin", "grail_quest_turn")

-- The Grail chooses a king: when the crescent shows again, the people that
-- holds the Grail is given a new Grail Knight.
function grail_chooses_a_king()
  local grail = find.building_type("The Grail")
  for p in players_iterate() do
    if p.is_alive and p:has_wonder(grail) then
      grant_grail_knight(p, _("The crescent shows again, and the Grail chooses a new knight in %s."))
    end
  end
end

-- The Red Tower. When the land falls waste, the lord of the Red Tower, who
-- wounded the Fisher King, may be seen at his tower in the wilds. Whoever
-- kills him avenges the wound and ends the wasteland - by force, so without
-- the question.
red_tower_unit = 0
red_tower_tile = -1
local red_tower_chance = 50
local red_tower_names = { _("Partinial"), _("Klingsor"), _("Garlan"),
                          _("Gramoflanz"), _("Ither") }

function red_tower_rises()
  if red_tower_unit ~= 0 or random(1, 100) > red_tower_chance then
    return
  end
  local animals = animal_kingdom()
  if animals == nil then
    return
  end
  local site = far_wild_tile(castle_city() and castle_city().tile
                             or find.tile(0))
  if site == nil then
    return
  end
  local knight = edit.create_unit(animals, site, find.unit_type("Red Knight"),
                                  0, nil, -1)
  if knight == nil then
    return
  end
  local lord = red_tower_names[random(1, #red_tower_names)]
  red_tower_unit = knight.id
  red_tower_tile = site.id
  edit.tile_set_label(site, string.format(_("Red Tower of %s"), lord))
  notify.event(nil, site, E.GLOBAL_ECO,
               _("Far in the wilds stands the Red Tower of %s, who dealt the Fisher King his wound. Whoever strikes him down will end the wasteland."),
               lord)
end

-- The tower falls: its lord is dead, or the wasteland ends and he goes.
function red_tower_falls(dead)
  if red_tower_unit == 0 then
    return
  end
  local t = find.tile(red_tower_tile)
  if t ~= nil then
    edit.tile_set_label(t, "")
  end
  -- Forgotten first: removing him calls red_tower_unit_lost(), which must
  -- not come back here, or it would go round for ever.
  local id = red_tower_unit
  red_tower_unit = 0
  red_tower_tile = -1
  if not dead then
    local u = find.unit(nil, id)
    if u ~= nil and u:exists() then
      edit.unit_kill(u, "disbanded", nil)
    end
  end
end

function red_tower_unit_lost(unit, owner, reason, killer)
  if unit.id ~= red_tower_unit then
    return
  end
  if reason ~= "killed" or killer == nil or not_a_people(killer) then
    red_tower_falls(true)
    return
  end
  red_tower_falls(true)
  if grail_state == "waste" then
    grail_state = "grail"
    grail_next = game.current_turn() + random(15, 30)
    set_wasteland(false)
    last_grail_state = "grail"
    show_sky("grail")
  end
  notify.all(_("The %s have struck down the lord of the Red Tower and avenged the Fisher King's wound. The crescent shows beside Saturn again - but the Grail does not come to those who fight for it."),
             killer.nation:plural_translation())
end
signal.connect("unit_lost", "red_tower_unit_lost")

-- The Dolorous Stroke: whoever kills one of the host of the kingdom in the
-- sky wounds the Fisher King anew, and the land falls waste at once, for
-- twice as long.
function dolorous_stroke(unit, owner, reason, killer)
  if reason ~= "killed" or killer == nil or not is_heavenly(owner)
     or not_a_people(killer) or not fall_done or flood_state ~= "waiting" then
    return
  end
  add_wickedness(killer, 15)
  local turn = game.current_turn()
  grail_state = "waste"
  grail_next = math.max(grail_next, turn) + 2 * random(3, 7)
  set_wasteland(true)
  last_grail_state = "waste"
  show_sky("waste")
  red_tower_rises()
  notify.all(_("The Dolorous Stroke! The %s have shed the blood of the host of heaven. The Fisher King is wounded anew, the crescent goes out, and the land falls waste."),
             killer.nation:plural_translation())
end
signal.connect("unit_lost", "dolorous_stroke")

-- At the Flood the Grail is withdrawn from the world.
function grail_withdrawn(turn, year)
  if flood_state ~= "rising" then
    return
  end
  local q = find.tech_type("The Question")
  for p in players_iterate() do
    if p:knows_tech(q) then
      edit.lose_tech(p, q)
    end
  end
end
signal.connect("turn_begin", "grail_withdrawn")


-- The Age of the Gods. After the Flood the sky goes through stages, each
-- ending in upheaval: "new" (the new sky, the seventh day), "black" (the
-- black Saturn: darkness and sacrifice), "jupiter" (Jupiter's reign; the
-- wheel slips). Throughout, catastrophes reshape the land, the more as the
-- world's wickedness (wrath) grows. age_stage and age_next are saved.
age_stage = ""
age_next = 0
age_started = 0
-- The years after the Flood in which the stages end. One turn is one year
-- (see effect_calendar_covenant); Venus is to come in the 52nd.
local age_new_ends = { 18, 22 }
local age_black_ends = { 37, 43 }

-- Between the visits of the planets the land is mostly left in peace.
local stage_catastrophe = { new = 1, black = 2, jupiter = 2 }   -- percent a turn
local wrath_catastrophe = 0.03   -- more percent per point of world wrath
local sacrifice_chance = 8       -- percent a turn, per city with a Temple

local function all_cities_building(name, on)
  local b = find.building_type(name)
  for p in players_iterate() do
    for c in p:cities_iterate() do
      if on and not c:has_building(b) and not not_a_people(p) then
        edit.create_building(c, b)
      elseif not on and c:has_building(b) then
        edit.remove_building(c, b)
      end
    end
  end
end

-- Where a catastrophe falls: near the cities of the wicked, more often.
local function catastrophe_centre()
  local list = {}
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) then
      for c in p:cities_iterate() do
        table.insert(list, { c, 1 + wickedness(p) / 5 })
      end
    end
  end
  local c = weighted_pick(list)
  if c == nil then
    return nil
  end
  -- Somewhere within four tiles of it.
  local tiles = {}
  for t in c.tile:circle_iterate(16) do
    table.insert(tiles, t)
  end
  return tiles[random(1, #tiles)]
end

local lowland = { Grassland = true, Plains = true, Swamp = true, Desert = true,
                  Jungle = true, Forest = true, Tundra = true }

-- The sea comes in over the low land.
local function local_flood(centre)
  local lake = find.terrain("Lake")
  local drowned, dead, hit = 0, 0, {}
  for t in centre:circle_iterate(8) do
    if lowland[t.terrain:rule_name()] and t:city() == nil and coastal(t)
       and random(1, 100) <= 60 then
      dead = dead + strike_tile(t, "killed")
      edit.change_terrain(t, lake)
      drowned = drowned + 1
      for adj in t:square_iterate(2) do
        local c = adj:city()
        if c ~= nil then
          hit[c.id] = c
        end
      end
    end
  end
  if drowned == 0 then
    return false
  end
  for _id, c in pairs(hit) do
    if c:exists() and c.size > 1 then
      c:change_size(-1, nil)
    end
    notify.event(c.owner, c.tile, E.DISASTER,
                 _("The sea breaks in over the low land about %s and does not go back."),
                 c.name)
  end
  notify.event(nil, centre, E.DISASTER,
               _("A flood comes in from the sea and swallows %d tiles of land."), drowned)
  return true
end

-- Mountains rise out of the plain.
local function mountains_rise(centre)
  local hills, mountains = find.terrain("Hills"), find.terrain("Mountains")
  local raised = 0
  for t in centre:circle_iterate(5) do
    if t.terrain:class_name() ~= "Oceanic" and t:city() == nil
       and random(1, 100) <= 45 then
      strike_tile(t, "killed")
      local r = t.terrain:rule_name()
      edit.change_terrain(t, (r == "Hills" or r == "Mountains") and mountains or hills)
      raised = raised + 1
    end
  end
  if raised == 0 then
    return false
  end
  for t in centre:circle_iterate(10) do
    local c = t:city()
    if c ~= nil then
      local lost = city_loses_building(c)
      notify.event(c.owner, c.tile, E.DISASTER,
                   _("The ground heaves beside %s and new mountains stand where the fields were.%s"),
                   c.name, lost and string.format(_(" The %s falls."), lost:name_translation()) or "")
    end
  end
  notify.event(nil, centre, E.DISASTER,
               _("The earth groans and mountains rise out of the plain."))
  return true
end

-- Fire falls from heaven.
local function fire_from_heaven(centre)
  local burnt = 0
  for t in centre:circle_iterate(8) do
    if t.terrain:class_name() ~= "Oceanic" and random(1, 100) <= 50 then
      strike_tile(t, "killed")
      local to = scorched[t.terrain:rule_name()]
      if to ~= nil and t:city() == nil then
        edit.change_terrain(t, find.terrain(to))
        burnt = burnt + 1
      end
      local c = t:city()
      if c ~= nil then
        if c.size > 1 then
          c:change_size(-1, nil)
        end
        notify.event(c.owner, c.tile, E.DISASTER,
                     _("Stones and fire rain down on %s."), c.name)
      end
    end
  end
  notify.event(nil, centre, E.DISASTER,
               _("Fire and stones fall from heaven, and the land is scorched."))
  return true
end

-- The earth shakes a city.
local function earthquake(centre)
  local best, best_d
  for p in players_iterate() do
    if not not_a_people(p) then
      for c in p:cities_iterate() do
        local d = c.tile:sq_distance(centre)
        if best_d == nil or d < best_d then
          best, best_d = c, d
        end
      end
    end
  end
  if best == nil then
    return false
  end
  local lost1 = city_loses_building(best)
  local lost2 = random(1, 2) == 1 and city_loses_building(best) or nil
  if best.size > 2 then
    best:change_size(-random(1, 2), nil)
  end
  local names = {}
  if lost1 then table.insert(names, lost1:name_translation()) end
  if lost2 then table.insert(names, lost2:name_translation()) end
  notify.event(best.owner, best.tile, E.DISASTER,
               _("The earth shakes %s to its roots.%s"), best.name,
               #names > 0 and string.format(_(" Fallen: %s."), table.concat(names, ", ")) or "")
  return true
end

local catastrophes = {
  { local_flood, 3 }, { mountains_rise, 2 }, { fire_from_heaven, 2 },
  { earthquake, 2 },
}

local function catastrophe()
  local centre = catastrophe_centre()
  if centre == nil then
    return
  end
  local list = {}
  for _i, c in ipairs(catastrophes) do
    table.insert(list, c)
  end
  -- Try the chosen one, then any other that can happen here.
  for _try = 1, 4 do
    local f = weighted_pick(list)
    if f == nil or f(centre) then
      return
    end
    for i, c in ipairs(list) do
      if c[1] == f then
        table.remove(list, i)
        break
      end
    end
  end
end

-- The wheel slips: kings of the old order fall into anarchy, and a new
-- lord takes the kingdom in the sky.
local function wheel_slips()
  local anarchy = find.government("Anarchy")
  local old = { Tribal = true, Despotism = true }
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) and old[p.government:rule_name()]
       and random(1, 100) <= 50 then
      edit.change_government(p, anarchy)
      notify.event(p, nil, E.REVOLT_START,
                   _("The wheel has slipped from its place, and your king falls with it. Your people are in anarchy."))
    end
  end
  local king = heavenly_kingdom()
  if king ~= nil then
    for u in king:units_iterate() do
      edit.unit_kill(u, "disbanded", nil)
    end
    for c in king:cities_iterate() do
      edit.remove_city(c)
    end
    heavenly_state = "gone"    -- refounded under a new lord (heavenly_turn)
  end
end

local function sabbath_turn(turn)
  local seventh = (turn - age_started) % 7 == 6
  all_cities_building("Sabbath", seventh)
  if seventh then
    notify.event(nil, nil, E.GLOBAL_ECO,
                 _("It is the seventh day, Saturn's day: in it thou shalt not do any work."))
  end
end

local function sacrifices()
  local temple = find.building_type("Temple")
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) then
      for c in p:cities_iterate() do
        if c:has_building(temple) and c.size >= 4
           and random(1, 100) <= sacrifice_chance then
          c:change_size(-1, nil)
          mark_city(c, "relief", random(5, 10))
          notify.event(p, c.tile, E.DISASTER,
                       _("The priests of the black Saturn come to %s and take a child for his altar. The people are quiet afterwards."),
                       c.name)
        end
      end
    end
  end
end

-- ---------------------------------------------------------------------------
-- The Fimbulwinter. "Snow shall drift from all quarters, the frosts shall be
-- great and the winds sharp, and there shall be no virtue in the sun; three
-- winters in succession, and no summer between." Too much fallout or
-- blighted ground in the world brings it (the server says when, by the
-- signal "nuclear_winter"), and so may a passing planet. Harvests are poor
-- everywhere for three turns; the land that froze or withered is remembered
-- and in the following years becomes what it was.
-- winter_land is that memory, "tile:was:is;" for each: only plain values are
-- saved with the game, so it is one long string.
-- ---------------------------------------------------------------------------
winter_until = 0            -- the last turn of poor harvests
winter_land = ""
famine_set = false          -- some city has "Famine", for this turn only
local winter_turns = 3
local thaw_turns = 12       -- after that long everything has recovered
-- The places in this list are saved: only add at the end.
local winter_terrains = { "Lake", "Ocean", "Deep Ocean", "Glacier", "Desert",
                          "Forest", "Grassland", "Hills", "Jungle",
                          "Mountains", "Plains", "Swamp", "Tundra" }
local winter_numbers = {}
for i, name in ipairs(winter_terrains) do
  winter_numbers[name] = i
end

-- Whether the world knows what a nuclear winter is.
local function knows_the_atom()
  local tech = find.tech_type("Nuclear Fission")
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) and p:knows_tech(tech) then
      return true
    end
  end
  return false
end

-- Bring on the winter; size is how many tiles change. One at a time: while
-- the land still remembers the last, another does not come. Returns whether
-- it came.
function fimbulwinter(size, last_turn)
  if winter_land ~= "" or last_turn <= winter_until or size < 1 then
    return false
  end
  local before = {}
  for t in whole_map_iterate() do
    before[t.id] = t.terrain:rule_name()
  end
  edit.climate_change(edit.NUCLEAR_WINTER, math.floor(size))
  local list = {}
  for t in whole_map_iterate() do
    local was, is = winter_numbers[before[t.id]], winter_numbers[t.terrain:rule_name()]
    if was ~= is and was ~= nil and is ~= nil then
      table.insert(list, string.format("%d:%d:%d;", id_of(t), was, is))
    end
  end
  winter_land = table.concat(list)
  winter_until = last_turn
  all_cities_building("Fimbulwinter", true)
  if knows_the_atom() then
    notify.event(nil, nil, E.GLOBAL_ECO,
                 _("Nuclear winter has come. Soot and ash hide the sun, harvests fail everywhere, and farmland turns to tundra and desert."))
  else
    notify.event(nil, nil, E.GLOBAL_ECO,
                 _("The Fimbulwinter has come. \"Snow drifts from all quarters, the frosts are great and the winds sharp, and there is no virtue in the sun.\" Harvests fail everywhere, and green lands turn to tundra and desert."))
  end
  return true
end

function fallout_winter(size)
  fimbulwinter(size, game.current_turn() + winter_turns)
end
signal.connect("nuclear_winter", "fallout_winter")

-- The land recovers little by little, unless men or gods have since made
-- something else of it.
local function winter_thaws(turn)
  local left = winter_until + thaw_turns - turn + 1
  local keep = {}
  for id, was, is in winter_land:gmatch("(%d+):(%d+):(%d+);") do
    local t = find.tile(tonumber(id))
    local old = find.terrain(winter_terrains[tonumber(was)])
    if t ~= nil and t.terrain:rule_name() == winter_terrains[tonumber(is)] then
      local sea = old:class_name() == "Oceanic"
      if (left > 1 and random(1, left) > 1)
         or (sea and t:city() == nil and t:num_units() > 0) then
        -- Not yet; nor does the ice melt under anybody's feet.
        table.insert(keep, id .. ":" .. was .. ":" .. is .. ";")
      elseif not (sea and t:city() ~= nil) then
        edit.change_terrain_deferred(t, old)
      end
    end
  end
  edit.terrain_changes_done()
  winter_land = table.concat(keep)
end

function winter_turn(turn, year)
  if famine_set then
    all_cities_building("Famine", false)
    famine_set = false
  end
  if winter_until > 0 and turn <= winter_until then
    all_cities_building("Fimbulwinter", true)     -- new cities too
  elseif winter_until > 0 then
    if turn == winter_until + 1 then
      all_cities_building("Fimbulwinter", false)
      notify.event(nil, nil, E.GLOBAL_ECO,
                   _("The sun has its strength again. The winter is over, and year by year the land comes back to life."))
    end
    if winter_land ~= "" then
      winter_thaws(turn)
    end
  end
end
signal.connect("turn_begin", "winter_turn")

-- Blight the ground under a passing planet: percent of the land tiles.
local function blight_land(tiles, percent)
  for _i, t in ipairs(tiles) do
    if t.terrain:class_name() ~= "Oceanic" and t:city() == nil
       and not t:has_extra("Blight") and random(1, 100) <= percent then
      t:create_extra("Blight")
    end
  end
end

-- Cities close to what has passed go hungry this turn, and in some there is
-- pestilence: "Before him went the pestilence, and burning coals went forth
-- at his feet."
local function famine_and_plague(tiles, reach, plague)
  local famine = find.building_type("Famine")
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) then
      for c in p:cities_iterate() do
        local near = false
        for _i, t in ipairs(tiles) do
          if c.tile:sq_distance(t) <= reach * reach then
            near = true
            break
          end
        end
        if near and not c:has_building(famine) then
          edit.create_building(c, famine)
          famine_set = true
          if c.size > 1 and random(1, 100) <= plague then
            local dead = 1 + math.floor((c.size - 1) * random(0, 25) / 100)
            c:change_size(-dead, nil)
            notify.event(p, c.tile, E.CITY_PLAGUE,
                         _("The fields of %s are burnt and its wells are bitter. There is famine, and pestilence walks in the streets."),
                         c.name)
          else
            notify.event(p, c.tile, E.CITY_FAMINE,
                         _("The fields of %s are burnt and its wells are bitter. There will be little to eat this year."),
                         c.name)
          end
        end
      end
    end
  end
end

-- ---------------------------------------------------------------------------
-- Mars. Every 15 years he brushes past the Earth (Velikovsky, "Worlds in
-- Collision"; see venus-mars-plan.md). Venus will be a flood; Mars is a
-- raider: he passes in narrow streaks of fire and wind, draws towards armies
-- in the open and rich or wicked cities, and leaves the nations fighting.
-- What he touches has a varying chance of coming through, and sometimes
-- nothing happens at all. Iron falls from him (de Grazia, "The Iron Age of
-- Mars"), and his lightning seeks out high places.
-- ---------------------------------------------------------------------------
mars_visits = 0             -- how many times he has come
mars_wolf_until = 0         -- the turn the "wolf-time" ends
local mars_period = 15
local mars_streaks = { { 0, 20 }, { 1, 35 }, { 2, 30 }, { 3, 15 } }   -- { number, weight }
local mars_blast = 30       -- percent a visit: a camped army dies in the night
local mars_blast_size = 4   -- units it takes to be called an army
local mars_walls = 40       -- percent a visit: walls fall in several cities
local mars_bolt = 8         -- percent a visit: the bolt seeks the richest city
local mars_iron = 50        -- percent a streak: iron comes down with it
local mars_blight = 25      -- percent of a streak's land tiles left blighted
local mars_plague = 30      -- percent, for each city near a streak
local mars_near = 3         -- tiles from a streak at which cities go hungry
local mars_winter = 15      -- percent a visit that strikes: a Fimbulwinter
local mars_wolf_turns = 6
local mars_wolf_chance = 3  -- percent a turn, for each peace of an AI people
local mars_wolf_reach = 40  -- tiles between their nearest cities

local function city_wealth(c)
  local n = c.size
  for id = 0, 200 do
    local b = find.building_type(id)
    if b == nil then
      break
    end
    if c:has_building(b) and not city_states[b:rule_name()] then
      n = n + (b:is_improvement() and 1 or 4)
    end
  end
  return n
end

-- Armies standing outside the cities: { tile, how many, who is besieged }.
local function armies_in_the_open()
  local seen, list = {}, {}
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) then
      for u in p:units_iterate() do
        local t = u.tile
        if seen[t.id] == nil and t:city() == nil
           and t.terrain:class_name() ~= "Oceanic" then
          seen[t.id] = true
          local n = t:num_units()
          local besieged
          for adj in t:square_iterate(1) do
            local c = adj:city()
            if c ~= nil and c.owner ~= p and p:diplstate(c.owner) == "War" then
              besieged = c
            end
          end
          table.insert(list, { tile = t, units = n, owner = p,
                               besieged = besieged })
        end
      end
    end
  end
  return list
end

-- Take people and buildings from a city; a small one may be lost outright,
-- but never a people's capital or last city. Returns what to tell.
local function mars_burns_city(c, fury)
  if random(1, 100) > 30 + 60 * fury then
    return _("The fire goes by %s and leaves it standing.")
  end
  local owner = c.owner
  if c.size <= 3 and owner:num_cities() > 1 and not is_capital(c)
     and random(1, 100) <= 40 * fury then
    local tile, name = c.tile, c.name
    packing_up = true          -- nobody's deed: no grief and no wickedness
    edit.remove_city(c)
    packing_up = false
    notify.event(owner, tile, E.DISASTER,
                 _("%s is burned out, and those who are left wander away. Of the city there is nothing but ash."),
                 name)
    return nil
  end
  local fallen = {}
  local walls = find.building_type("City Walls")
  if c:has_building(walls) and random(1, 100) <= 100 * fury then
    edit.remove_building(c, walls)
    table.insert(fallen, walls:name_translation())
  end
  for _i = 1, random(1, 1 + math.floor(2 * fury + 0.5)) do
    local b = city_loses_building(c)
    if b ~= nil then
      table.insert(fallen, b:name_translation())
    end
  end
  local dead = math.floor(c.size * fury * random(30, 80) / 100)
  if c.size > 1 then
    c:change_size(-math.max(1, math.min(dead, c.size - 1)), nil)
  end
  if #fallen > 0 then
    return _("%s burns. Fallen: ") .. table.concat(fallen, ", ") .. "."
  end
  return _("%s burns, and many of its people with it.")
end

-- A path of tiles from one place towards another, never quite straight.
local function wandering_path(from, to, longest)
  local path, here = { from }, from
  while #path < longest and here:sq_distance(to) > 0 do
    local best, best_d
    for adj in here:square_iterate(1) do
      if adj.id ~= here.id then
        local d = adj:sq_distance(to) + random(0, 3)
        if adj:sq_distance(to) < here:sq_distance(to)
           and (best_d == nil or d < best_d) then
          best, best_d = adj, d
        end
      end
    end
    if best == nil then
      break
    end
    table.insert(path, best)
    here = best
  end
  return path
end

-- The tiles of a streak through a place: 10 to 20 long, 1 to 3 wide.
local function mars_streak_tiles(centre)
  local reach = random(5, 10)
  local rim = {}
  for t in centre:circle_iterate(reach * reach) do
    if t:sq_distance(centre) >= (reach - 1) * (reach - 1) then
      table.insert(rim, t)
    end
  end
  if #rim == 0 then
    return {}
  end
  local a = rim[random(1, #rim)]
  local b = a                     -- the far side: as distant from a as can be
  for _i, t in ipairs(rim) do
    if t:sq_distance(a) > b:sq_distance(a) then
      b = t
    end
  end
  local spine = wandering_path(a, centre, 12)
  for _i, t in ipairs(wandering_path(centre, b, 12)) do
    table.insert(spine, t)
  end
  local seen, tiles = {}, {}
  local broad = random(0, 70)     -- percent that a tile beside it burns too
  for _i, t in ipairs(spine) do
    for adj in t:square_iterate(1) do
      if seen[adj.id] == nil
         and (adj.id == t.id or random(1, 100) <= broad) then
        seen[adj.id] = true
        table.insert(tiles, adj)
      end
    end
  end
  return tiles
end

-- The iron of heaven: a hill in the track of the streak is full of it.
local function mars_drops_iron(tiles)
  local list = {}
  for _i, t in ipairs(tiles) do
    if t.terrain:class_name() ~= "Oceanic" and t:city() == nil
       and t:num_units() == 0 and t.terrain:rule_name() ~= "Glacier"
       and not t:has_extra("Iron") then
      table.insert(list, t)
    end
  end
  if #list == 0 then
    return
  end
  local t = list[random(1, #list)]
  if t.terrain:rule_name() ~= "Mountains" then
    edit.change_terrain(t, find.terrain("Mountains"))
  end
  t:create_extra("Iron")
  local near
  for x in t:circle_iterate(25) do
    local c = x:city()
    if c ~= nil and not not_a_people(c.owner) then
      near = c
      break
    end
  end
  if near ~= nil and t:has_extra("Iron") then
    notify.event(near.owner, t, E.GLOBAL_ECO,
                 _("Near %s a mountain stands where there was none, black and still hot. The smiths say that it is iron, and that it came down out of Mars."),
                 near.name)
  end
end

local mars_works = { "Farmland", "Irrigation", "Mine", "Oil Well", "Railroad",
                     "Road", "Fort", "Fortress", "Airstrip", "Airbase" }

-- What the fire and wind do to a tile with no city on it.
local function mars_burns_land(t, fury)
  local name = t.terrain:rule_name()
  local land = t.terrain:class_name() ~= "Oceanic"
  local shore, sea = false, false
  for adj in t:square_iterate(1) do
    if adj.terrain:class_name() == "Oceanic" then
      sea = true
    else
      shore = true
    end
  end
  if land then
    for _i, x in ipairs(mars_works) do
      if t:has_extra(x) and random(1, 100) <= 30 + 60 * fury then
        t:remove_extra(x)
      end
    end
  end
  if t:num_units() > 0 then
    return                        -- nobody is drowned or buried by a map change
  end
  local to
  if not land then
    -- Dust piles up against the shore and the coast grows.
    if shore and random(1, 100) <= 12 then
      to = "Desert"
    end
  elseif sea and random(1, 100) <= 10 then
    to = "Lake"                   -- or is cut back
  elseif (name == "Forest" or name == "Jungle") then
    if random(1, 100) <= 40 + 50 * fury then
      to = scorched[name]
    end
  elseif name == "Mountains" then
    if random(1, 100) <= 10 then
      to = "Hills"                -- half the mountain is thrown down
    end
  elseif name ~= "Hills" and name ~= "Glacier" then
    if random(1, 100) <= 10 then
      to = "Hills"                -- the dust storms pile up new hills
    elseif scorched[name] ~= nil and random(1, 100) <= 30 * fury then
      to = scorched[name]
    end
  end
  if to ~= nil then
    edit.change_terrain(t, find.terrain(to))
  end
end

local function mars_streak(centre)
  local fury = random(20, 90) / 100
  local lost, hurt = {}, {}       -- by owner: how many units
  local where
  local tiles = mars_streak_tiles(centre)
  for _i, t in ipairs(tiles) do
    local city = t:city()
    local r = t.terrain:rule_name()
    local high = (r == "Hills" or r == "Mountains") and 1.4 or 1
    local units = {}
    for u in t:units_iterate() do
      table.insert(units, u)
    end
    for _j, u in ipairs(units) do
      if u:exists() then
        local id = id_of(u.owner)
        -- Men in a city are sheltered, those in the open are not.
        local dies = (city ~= nil and 0.25 * fury or fury) * high
        if random(1, 1000) <= 1000 * dies then
          lost[id] = (lost[id] or 0) + 1
          edit.unit_kill(u, "hp_loss", nil)
        elseif city == nil and random(1, 2) == 1 then
          hurt[id] = (hurt[id] or 0) + 1
          edit.unit_add_hitpoints(u, -4, "hp_loss", nil)
        end
      end
    end
    if city ~= nil then
      local owner = city.owner
      if not not_a_people(owner) then
        where = where or city.name
        local text = mars_burns_city(city, math.min(1, fury * high))
        if text ~= nil then
          notify.event(owner, t, E.DISASTER, text, city.name)
        end
      end
    else
      mars_burns_land(t, fury)
    end
  end
  if random(1, 100) <= mars_iron then
    mars_drops_iron(tiles)
  end
  blight_land(tiles, mars_blight)
  famine_and_plague(tiles, mars_near, mars_plague)
  for p in players_iterate() do
    local id = id_of(p)
    if not not_a_people(p) and (lost[id] or 0) + (hurt[id] or 0) > 0 then
      notify.event(p, centre, E.UNIT_LOST_MISC,
                   _("The red star passes over your men in the field: %d are dead and %d scorched."),
                   lost[id] or 0, hurt[id] or 0)
    end
  end
  if where ~= nil then
    notify.event(nil, centre, E.DISASTER,
                 _("A streak of fire and wind goes over the land by %s. \"A fire devoureth before them; and behind them a flame burneth.\""),
                 where)
  else
    notify.event(nil, centre, E.DISASTER,
                 _("A streak of fire and wind goes over the land. \"A fire devoureth before them; and behind them a flame burneth.\""))
  end
end

-- Where a streak falls: armies in the open and rich or wicked cities draw
-- it; and one in five falls anywhere on land.
local function mars_target()
  if random(1, 100) > 20 then
    local list = {}
    for _i, a in ipairs(armies_in_the_open()) do
      if a.units >= 2 then
        table.insert(list, { a.tile, 2 * a.units })
      end
    end
    for p in players_iterate() do
      if p.is_alive and not not_a_people(p) then
        for c in p:cities_iterate() do
          table.insert(list, { c.tile, city_wealth(c) / 3 + wickedness(p) / 5 })
        end
      end
    end
    local t = weighted_pick(list)
    if t ~= nil then
      -- Not a sure hit: somewhere within three tiles.
      local near = {}
      for x in t:circle_iterate(9) do
        table.insert(near, x)
      end
      return near[random(1, #near)]
    end
  end
  local land = {}
  for t in whole_map_iterate() do
    if t.terrain:class_name() ~= "Oceanic" then
      table.insert(land, t)
    end
  end
  return #land > 0 and land[random(1, #land)] or nil
end

-- "And when the people arose early in the morning, behold, they were all
-- dead corpses." The greatest army in the open, a besieging one first. One
-- is left alive to tell of it.
local function mars_blasts_army()
  local worst, worst_n
  for _i, a in ipairs(armies_in_the_open()) do
    local n = a.units * (a.besieged ~= nil and 2 or 1)
    if a.units >= mars_blast_size and (worst_n == nil or n > worst_n) then
      worst, worst_n = a, n
    end
  end
  if worst == nil then
    return false
  end
  local units = {}
  for u in worst.tile:units_iterate() do
    table.insert(units, u)
  end
  for i = 2, #units do
    if units[i]:exists() then
      edit.unit_kill(units[i], "hp_loss", nil)
    end
  end
  notify.event(worst.owner, worst.tile, E.UNIT_LOST_MISC,
               _("In the night a blast comes down out of a clear sky upon your camp. \"And when the people arose early in the morning, behold, they were all dead corpses.\" One man is left to tell of it: %d are dead."),
               #units - 1)
  if worst.besieged ~= nil then
    notify.event(worst.besieged.owner, worst.tile, E.DISASTER,
                 _("The host of the %s that lay before %s is dead in its tents. \"Their souls were burnt, though their garments remained intact.\""),
                 worst.owner.nation:plural_translation(), worst.besieged.name)
  end
  return true
end

-- "Ares, Ares, thou bane of mortals, thou blood-stained stormer of walls."
local function mars_storms_walls()
  local walls = find.building_type("City Walls")
  local list = {}
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) then
      for c in p:cities_iterate() do
        if c:has_building(walls) then
          table.insert(list, c)
        end
      end
    end
  end
  for _i = 1, math.min(random(2, 5), #list) do
    local c = table.remove(list, random(1, #list))
    edit.remove_building(c, walls)
    notify.event(c.owner, c.tile, E.DISASTER,
                 _("The earth quakes under the red star, and the walls of %s fall flat."),
                 c.name)
  end
end

-- The bolt that burned Bolsena, "the richest town in Tuscany".
local function mars_hurls_bolt()
  local best, best_n
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) then
      for c in p:cities_iterate() do
        local n = city_wealth(c)
        if best_n == nil or n > best_n then
          best, best_n = c, n
        end
      end
    end
  end
  if best == nil or best.size < 4 then
    return
  end
  for _i = 1, 3 do
    city_loses_building(best)
  end
  best:change_size(-math.floor(best.size / 2), nil)
  local lake
  for t in best.tile:square_iterate(1) do
    if t:city() == nil and t:num_units() == 0
       and t.terrain:class_name() ~= "Oceanic" then
      if lake == nil then
        lake = t
        edit.change_terrain(t, find.terrain("Lake"))
      elseif t:sq_distance(lake) <= 2 then   -- its rim is thrown up
        edit.change_terrain(t, find.terrain("Hills"))
      end
    end
  end
  notify.event(nil, best.tile, E.DISASTER,
               _("A bolt leaps from the red star to %s, the richest city in the world. Half of it is gone, and where it struck there is a lake."),
               best.name)
end

-- "Axe-time, sword-time, wind-time, wolf-time": fear sets peoples at each
-- other's throats for some years after he has gone by.
local function mars_wolf_time(turn)
  if turn > mars_wolf_until then
    return
  end
  for p in players_iterate() do
    if p.is_alive and not p:is_human() and not not_a_people(p) then
      for q in players_iterate() do
        if q ~= p and q.is_alive and not not_a_people(q)
           and p:diplstate(q) == "Peace"
           and random(1, 100) <= mars_wolf_chance then
          local d = nearest_cities(p, q)
          if d ~= nil and d <= mars_wolf_reach
             and edit.set_diplstate(p, q, "War") then
            notify.all(_("It is wolf-time. The %s, driven out of their wits by the red star, fall upon the %s."),
                       p.nation:plural_translation(), q.nation:plural_translation())
          end
        end
      end
    end
  end
end

function mars_visit(turn)
  mars_visits = mars_visits + 1
  mars_wolf_until = turn + mars_wolf_turns
  show_sky("mars")
  local n = weighted_pick(mars_streaks)
  local struck = n > 0
  for _i = 1, n do
    local t = mars_target()
    if t ~= nil then
      mars_streak(t)
    end
  end
  if random(1, 100) <= mars_blast and mars_blasts_army() then
    struck = true
  end
  if struck and random(1, 100) <= mars_walls then
    mars_storms_walls()
  end
  if struck and random(1, 100) <= mars_bolt then
    mars_hurls_bolt()
  end
  if struck and random(1, 100) <= mars_winter then
    local n = 0
    for _t in whole_map_iterate() do
      n = n + 1
    end
    fimbulwinter(n / 25, turn + winter_turns - 1)
  end
  if not struck then
    mars_wolf_until = 0
    notify.all(_("Mars goes by, huge and red, and the people lie on their faces. In the morning he is smaller. Nothing has happened."))
  end
end

function mars_turn(turn)
  local year = turn - age_started
  if year <= 0 then
    return
  end
  local left = (mars_period - year % mars_period) % mars_period
  if left == 2 then
    notify.event(nil, nil, E.GLOBAL_ECO,
                 _("The red star has grown night by night until it outshines Jupiter. \"Watchman, what of the night?\""))
  elseif left == 1 then
    notify.event(nil, nil, E.GLOBAL_ECO,
                 _("Mars stands in the sky like a drawn sword, and two steeds run before him, Terror and Rout. Do not be caught in the open."))
  elseif left == 0 then
    mars_visit(turn)
  end
  mars_wolf_time(turn)
end

function age_of_gods_turn(turn, year)
  if flood_state ~= "done" then
    return
  end
  if age_stage == "" then
    age_stage = "new"
    age_started = turn
    age_next = turn + random(age_new_ends[1], age_new_ends[2])
    show_sky("new")
    notify.all(_("The Age of the Gods begins. Nothing in it will stand still."))
  elseif turn >= age_next and age_stage == "new" then
    age_stage = "black"
    age_next = age_started + random(age_black_ends[1], age_black_ends[2])
    all_cities_building("Darkness of Saturn", true)
    catastrophe()
    show_sky("black")
    notify.all(_("Saturn comes back into the sky - black, with a burning rim. The old god of the Golden Age has become a god of death."))
  elseif turn >= age_next and age_stage == "black" then
    age_stage = "jupiter"
    age_next = 0
    all_cities_building("Darkness of Saturn", false)
    catastrophe()
    catastrophe()
    wheel_slips()
    show_sky("jupiter")
    notify.all(_("Jupiter rises out from behind Saturn and takes the throne of heaven, and the black Saturn falls away. The wheel has slipped from its place."))
  end
  if age_stage == "black" then
    -- New cities fall under the darkness too.
    all_cities_building("Darkness of Saturn", true)
    sacrifices()
  end
  sabbath_turn(turn)
  mars_turn(turn)
  local chance = (stage_catastrophe[age_stage] or 0) + wrath_catastrophe * wrath
  if random(1, 1000) <= 10 * chance then
    catastrophe()
  end
end
signal.connect("turn_begin", "age_of_gods_turn")

end)()


-- ===========================================================================
-- Catastrophist: how crafts catch on. Before Subjective Consciousness
-- (rule name Philosophy) nobody, human or AI, chooses what to research
-- (see research_choice_allowed() in the server). Instead something catches
-- on: picked at random among what the people could learn, weighted by how
-- they live. Now and then it is something quite unlooked for. What a player
-- was already researching when these rules came in is finished first.
-- caught_<player id> is the rule name of what has caught on.
-- ===========================================================================
;(function()

local unlooked_for = 15          -- percent: picked without regard to the weights
local neighbour_pull = 1         -- added to the factor per people met who know it
local neighbour_pull_max = 4
local flood_pull = 10            -- Woodworking, as the omens of the Flood grow

-- What is said when each craft catches on; %s is a city. Nobody plans a craft
-- yet: each is seen first among the gods, and copied. (Crafts that need The
-- Covenant come after the Flood, when Saturn's old sky is a memory.)
local signs = {
  ["Woodworking"] =
    _("In %s they tell of the tree that stands at the pole of the world with the stars hung in its branches, and they take up the axe to hew its likeness."),
  ["Bronze Working"] =
    _("The smiths of %s have seen Tubal-cain beating out the shining shield of Saturn, and they blow upon their fires and beat the metal from stones as he does."),
  ["Masonry"] =
    _("The people of %s say that in the beginning one stone stood in the midst of the waters, and God stood upon it. They are setting stone upon stone to raise it again."),
  ["Horseback Riding"] =
    _("The people of %s have watched the gods ride the white horses of Heaven round the Golden Post, and the young men have gone out to catch and ride their own."),
  ["Pottery"] =
    _("The people of %s say that Heaven is a great wheel, turning in the hands of the god who shaped the first man out of clay. They are turning clay on the potter's wheel as He did."),
  ["Warrior Code"] =
    _("The men of %s have seen the red warrior stand before the face of Saturn with the lightning in his hand, and they are learning to stand as he stands and fight as he fights."),
  ["Alphabet"] =
    _("In %s God spoke, and His words flew out as fire and became the Heavenly Host."),
  ["Ceremonial Burial"] =
    _("In %s the dead are laid with their faces to the pole, ready to climb the pillar of fire, and the old women cast bones to learn what God will say to them."),
  ["Mysticism"] =
    _("Some in %s have gazed into the Eye of Heaven until it gazed back, and they come home with shining faces."),
  ["Polytheism"] =
    _("The people of %s stand on the hill at dusk and lift up their arms, as the crescent lifts its arms about Saturn."),
  ["Writing"] =
    _("They say in %s that Thoth came by night and pressed the footprints of the ibis into the wet clay, and that whoever can follow them will hear the dead speak."),
  ["Code of Laws"] =
    _("The elders of %s say that Shamash, who never stirs from his seat, holds out the rod and the ring to the just. They mean to judge as he judges."),
  ["Literacy"] =
    _("In %s they are reading from the tablets that Xisuthrus buried at Sippar, to save the words of the first age from the Flood."),
  ["The Wheel"] =
    _("The people of %s behold the great wheel of Heaven, turning about Saturn with shining spokes, and begin to build their own."),
  ["Currency"] =
    _("In %s they say that the flesh of the gods is gold and their bones are silver, and they have begun to weigh out bright metal as though it were holy."),
  ["Trade"] =
    _("A stranger with wings upon his sandals, who guides travellers and the dead alike, was seen on the road to %s. Laden beasts came after him."),
  ["Iron Working"] =
    _("A piece of heaven has fallen near %s, black and burning. The smiths say it is the bone of a god, and they are beating it to shape."),
  ["Mathematics"] =
    _("In %s they stretch a cord from a peg and walk the circle, as the goddess Seshat did when she measured out the house of heaven."),
  ["Astronomy"] =
    _("A shepherd of %s lies awake numbering the bright ones that circle the throne of Saturn, and gives to each the name of a god and marks His path."),
  ["Construction"] =
    _("The builders of %s say that the Gate of Heaven stands between two horns of light. They have leaned stone against stone to make a gate like it."),
  ["Bridge Building"] =
    _("In %s they tell of Bifrost, the burning bridge by which the gods come down to men, and they are building a span across the water."),
  ["Seafaring"] =
    _("The old ones of %s remember the crescent ship that sailed round heaven and never sank, and they are building a ship to follow it."),
  ["Map Making"] =
    _("In %s they have drawn the world as the god quartered it: a circle, a cross within it, and four rivers running out from the middle."),
  ["Prophecy"] =
    _("A wild man has come to %s out of the wilderness, and a voice that is not his own cries out of his mouth."),
  ["Monotheism"] =
    _("In %s they say that the gods of all the nations were only names for One, who sat alone in heaven before the years were counted."),
  ["Monarchy"] =
    _("The people of %s remember that Saturn was once king upon the earth, and the land gave freely. They want a king to sit in his seat."),
  ["Monasticism"] =
    _("Some of the people of %s have gone up to live on the mountain, near the place where Heaven was once moored to the Earth, and they keep the hours in silence."),
  ["The Republic"] =
    _("In %s they say that when Saturn reigned there was neither master nor slave, and for one feast in the year they change places to remember it. Some ask why it should be only one."),
  ["Invention"] =
    _("In %s they speak of the fish-man Oannes, who came up out of the sea and taught men everything there is to know. They have begun to wonder what he left out."),
  ["Banking"] =
    _("In %s they tell of Frodi's mill, which ground out gold for as long as it turned. The money-changers say they have found out how it was done."),
  ["Magnetism"] =
    _("Near %s lies a black stone that turns its face to the north, where the old god had his seat, and will look nowhere else."),
  ["Physics"] =
    _("In %s they ask what held Saturn fast in heaven for all that age, and what it was that let him go."),
  ["Navigation"] =
    _("The sailors of %s steer by the Nail of the North, which was driven in, they say, where the throne of Saturn stood."),
  ["Philosophy"] =
    _("The gods have fallen silent in %s. In the stillness a child asks, \"Who is it that speaks when I think?\""),
}

local function each_tech()
  local id = 0
  return function()
    id = id + 1
    return find.tech_type(id)
  end
end

-- How a people lives: what is around its cities, and whom it knows.
local function way_of_life(p)
  local w = { land = {}, water = 0, river = 0, horses = 0, beasts = 0,
              cities = 0, war = false, met = {} }
  local animals = animal_kingdom()
  local centres = {}
  for c in p:cities_iterate() do
    w.cities = w.cities + 1
    table.insert(centres, c.tile)
    for t in c.tile:circle_iterate(5) do
      local name = t.terrain:rule_name()
      w.land[name] = (w.land[name] or 0) + 1
      if t.terrain:class_name() == "Oceanic" then
        w.water = w.water + 1
      end
      if t:has_extra("River") then
        w.river = w.river + 1
      end
    end
  end
  if animals ~= nil then
    for u in animals:units_iterate() do
      for _i, t in ipairs(centres) do
        if u.tile:sq_distance(t) <= 36 then
          if u.utype:rule_name() == "Horsemen" then
            w.horses = w.horses + 1
          else
            w.beasts = w.beasts + 1
          end
          break
        end
      end
    end
  end
  for q in players_iterate() do
    if q ~= p and q.is_alive and not not_a_people(q) then
      local ds = p:diplstate(q)
      if ds ~= nil and ds ~= "Never met" then
        table.insert(w.met, q)
        if ds == "War" then
          w.war = true
        end
      end
    end
  end
  return w
end

-- What a way of life adds to the weight (1) of a craft.
local function share(w, ...)      -- of these terrains around the cities, 0 to 1
  local n, all = 0, 0
  for _name, k in pairs(w.land) do
    all = all + k
  end
  for _i, name in ipairs({ ... }) do
    n = n + (w.land[name] or 0)
  end
  return all > 0 and n / all or 0
end

local function omen()
  return flood_state == "waiting" and math.min(1, flood_ratio or 0) or 0
end

local pulls = {
  ["Woodworking"] = function(w)
    return 8 * share(w, "Forest", "Jungle") + flood_pull * omen()
  end,
  ["Bronze Working"] = function(w)
    return 10 * share(w, "Hills", "Mountains") + (w.war and 3 or 0)
  end,
  ["Iron Working"] = function(w)
    return 8 * share(w, "Hills", "Mountains") + (w.war and 3 or 0)
  end,
  ["Masonry"] = function(w)
    return 8 * share(w, "Hills", "Mountains", "Desert")
  end,
  ["Warrior Code"] = function(w)
    return (w.war and 4 or 0) + math.min(2, 0.3 * w.beasts)
  end,
  ["Horseback Riding"] = function(w)
    return math.min(5, 1.5 * w.horses) + 2 * share(w, "Plains", "Grassland")
  end,
  ["The Wheel"] = function(w)
    return 3 * share(w, "Plains", "Grassland", "Desert")
  end,
  ["Pottery"] = function(w)
    return math.min(4, 0.3 * w.river) + math.min(1, 0.1 * w.cities)
  end,
  ["Bridge Building"] = function(w)
    return math.min(4, 0.3 * w.river)
  end,
  ["Seafaring"] = function(w) return math.min(4, 0.2 * w.water) end,
  ["Map Making"] = function(w) return math.min(4, 0.2 * w.water) end,
  ["Currency"] = function(w) return #w.met end,
  ["Trade"] = function(w) return #w.met end,
  ["Writing"] = function(w) return 2 + 0.2 * w.cities end,
  ["Code of Laws"] = function(w) return 0.3 * w.cities end,
  ["Monarchy"] = function(w) return 0.2 * w.cities + (w.war and 2 or 0) end,
  ["Ceremonial Burial"] = function(w) return 1 + 3 * omen() end,
  ["Polytheism"] = function(w) return grail_state == "grail" and 2 or 1 end,
  ["Mysticism"] = function(w)
    return (grail_state == "waste" or age_stage == "black") and 4 or 1
  end,
  ["Astronomy"] = function(w) return age_stage ~= "" and 3 or 0 end,
  ["Prophecy"] = function(w) return 6 end,
  ["Literacy"] = function(w) return 6 end,
  ["Philosophy"] = function(w) return 12 end,
}

-- The weight of every craft this people could take up now.
function craft_weights(p)
  local w = way_of_life(p)
  local list = {}
  for tech in each_tech() do
    if p:can_research(tech) then
      local pull = pulls[tech:rule_name()]
      local weight = 1 + (pull and pull(w) or 0)
      local known = 0
      for _i, q in ipairs(w.met) do
        if q:knows_tech(tech) then
          known = known + 1
        end
      end
      weight = weight * math.min(neighbour_pull_max, 1 + neighbour_pull * known)
      table.insert(list, { tech, weight })
    end
  end
  return list
end

local function craft_catches_on(p)
  local list = craft_weights(p)
  if #list == 0 then
    return
  end
  if random(1, 100) <= unlooked_for then
    for _i, e in ipairs(list) do
      e[2] = 1
    end
  end
  local tech = weighted_pick(list)
  _G["caught_" .. id_of(p)] = tech:rule_name()
  edit.set_research(p, tech)
  if p:is_human() then
    local cities = {}
    for c in p:cities_iterate() do
      table.insert(cities, c)
    end
    if #cities > 0 then
      local c = cities[random(1, #cities)]
      local sign = signs[tech:rule_name()]
      if sign ~= nil then
        notify.event(p, c.tile, E.TECH_GOAL, sign .. " " .. _("(Your people are learning: %s)"), c.name,
                     tech:name_translation())
      else
        notify.event(p, c.tile, E.TECH_GOAL,
                     _("In %s they say that a god has shown them a new thing. (Your people are learning: %s)"), c.name,
                     tech:name_translation())
      end
    else
      notify.event(p, nil, E.TECH_GOAL, _("A new thing has caught on: %s."),
                   tech:name_translation())
    end
  end
end

function crafts_turn(turn, year)
  local mind = find.tech_type("Philosophy")
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) then
      local key = "caught_" .. id_of(p)
      local chooses = p:knows_tech(mind)
      if chooses then
        if _G[key] ~= "free" then
          _G[key] = "free"
          if p:is_human() then
            notify.event(p, nil, E.TECH_GOAL,
                         _("Your people can imagine a future, and plan for it: from now on you choose what they learn."))
          end
        end
      elseif not fall_done then
        _G[key] = "garden"      -- nothing is learned in the Garden
      else
        if _G[key] == "free" and p:is_human() then
          notify.event(p, nil, E.TECH_GOAL,
                       _("The inner voice has fallen silent. Your people no longer plan what they will learn."))
        end
        local current = p:researching()
        if type(current) == "string" then
          current = nil         -- a future tech
        end
        if _G[key] == nil and p:is_human() and current ~= nil
           and p:can_research(current) then
          _G[key] = current:rule_name()   -- finish what was begun
        end
        local caught = find.tech_type(_G[key] or "")
        if caught ~= nil and p:can_research(caught) then
          if current ~= caught then
            edit.set_research(p, caught)
          end
        else
          craft_catches_on(p)
        end
      end
    end
  end
end
signal.connect("turn_begin", "crafts_turn")

end)()


-- Catastrophist: rescue. Until 2026-12-26 a saved game could lose all the
-- script's variables when loaded (see id_of), and the script then took the
-- world to be in the Garden still. If the peoples have plainly left it, put
-- things back as well as can be told from the world itself.
function rescue_lost_state(turn, year)
  if fall_done then
    return
  end
  local fallen, covenant = false, false
  local cov = find.tech_type("The Covenant")
  for p in players_iterate() do
    if p.is_alive and not not_a_people(p) and p:num_cities() > 0
       and p.government:rule_name() ~= "Adamic" then
      fallen = true
      covenant = covenant or p:knows_tech(cov)
    end
  end
  if not fallen then
    return
  end
  fall_done = true
  fall_turn = turn
  flood_state = covenant and "done" or "waiting"
  -- The cold pole is the one with the most ice.
  local ice = 0
  for t in whole_map_iterate() do
    if t.terrain:rule_name() == "Glacier" then
      ice = ice + (t:latitude() > 0 and 1 or -1)
    end
  end
  pole_flipped = not covenant and ice > 0
  local king = heavenly_kingdom()
  if king ~= nil then
    heavenly_state = covenant and "restored" or "reigning"
    heavenly_ruler = king.nation:rule_name()
  end
  for p in players_iterate() do
    if p.is_alive and not p:is_human() and not not_a_people(p)
       and not covenant then
      _G["cainite_" .. id_of(p)] = 1
    end
  end
  set_contact_rule()
  log.normal("Catastrophist: the script's state was lost from this saved game; restored what could be told from the world.")
end


-- Catastrophist: the lifetime ledger. Heaven keeps account of every people
-- from the Fall to the end. Unlike wickedness, which fades, nothing here is
-- ever forgotten. Only the deeds themselves are counted, so how they weigh
-- against one another can still be changed for a game under way. It is read
-- out when the last human player's people perishes; later also on the day of
-- judgement (see late-game-plan.md).
--
-- Each count is a global, ledger_<deed>_<nation>: only plain values are
-- saved, and a player's number may pass to another people when it dies.
-- Shown in this order; { deed, weight, text }.
;(function()

local deeds = {
  { "question", 30, _("asked the Fisher King the question: %d") },
  { "saved",     1, _("carried through the Flood: %d") },
  { "fruit",   -10, _("ate the Fruit of the Tree of Knowledge") },
  { "blood",    -1, _("slain in war: %d") },
  { "begun",    -2, _("of these, slain in wars they began: %d") },
  { "wars",     -5, _("wars begun: %d") },
  { "taken",    -2, _("cities taken by force: %d") },
  { "razed",    -8, _("cities destroyed: %d") },
  { "prophets", -10, _("prophets killed: %d") },
  { "heaven",  -15, _("hosts of heaven slain: %d") },
}

-- A nation's name as part of a variable's name.
local function ledger_nation(p)
  return (p.nation:rule_name():gsub("[^%w]", "_"))
end

local function ledger_key(deed, nation)
  return "ledger_" .. deed .. "_" .. nation
end

function ledger_count(p, deed)
  return _G[ledger_key(deed, ledger_nation(p))] or 0
end

function ledger_add(p, deed, n)
  if p == nil or not_a_people(p) then
    return
  end
  local key = ledger_key(deed, ledger_nation(p))
  _G[key] = (_G[key] or 0) + (n or 1)
end

function ledger_balance(p)
  local sum = 0
  for _i, d in ipairs(deeds) do
    sum = sum + d[2] * ledger_count(p, d[1])
  end
  return sum
end

-- Who began the war between two peoples: ledger_war_<a>__<b> = 1 if a did.
local function war_key(a, b)
  return "ledger_war_" .. ledger_nation(a) .. "__" .. ledger_nation(b)
end

function ledger_war_declared(aggressor, victim)
  if not_a_people(aggressor) or not_a_people(victim) then
    return
  end
  ledger_add(aggressor, "wars")
  _G[war_key(aggressor, victim)] = 1
  _G[war_key(victim, aggressor)] = nil
end
-- A server built before this signal existed goes without it.
pcall(signal.connect, "war_declared", "ledger_war_declared")

function ledger_unit_lost(unit, owner, reason, killer)
  if not fall_done or reason ~= "killed" or killer == nil
     or killer == owner then
    return
  end
  if is_prophet(unit) then
    ledger_add(killer, "prophets")
  elseif is_heavenly(owner) then
    ledger_add(killer, "heaven")
  elseif not not_a_people(owner) then
    ledger_add(killer, "blood")
    if _G[war_key(killer, owner)] == 1 then
      ledger_add(killer, "begun")
    end
  end
end
signal.connect("unit_lost", "ledger_unit_lost")

function ledger_city_destroyed(city, loser, destroyer)
  if fall_done and not packing_up and destroyer ~= nil
     and destroyer ~= loser then
    ledger_add(destroyer, "razed")
  end
  return false
end
signal.connect("city_destroyed", "ledger_city_destroyed")

function ledger_city_transferred(city, loser, winner, reason)
  if reason == "conquest" and winner ~= loser then
    ledger_add(winner, "taken")
  end
end
signal.connect("city_transferred", "ledger_city_transferred")

function ledger_building_built(building, city)
  if building:rule_name() == "Fruit of the Tree of Knowledge" then
    ledger_add(city.owner, "fruit")
  end
end
signal.connect("building_built", "ledger_building_built")

-- Read the ledger out to every human player, the best people first.
function ledger_read(head, opening)
  local peoples = {}
  for p in players_iterate() do
    if not not_a_people(p) then
      table.insert(peoples, { p = p, sum = ledger_balance(p) })
    end
  end
  table.sort(peoples, function(a, b)
    if a.sum ~= b.sum then
      return a.sum > b.sum
    end
    return a.p.nation:rule_name() < b.p.nation:rule_name()
  end)
  local lines = { opening, "" }
  for _i, e in ipairs(peoples) do
    table.insert(lines, string.format(e.p.is_alive and _("%s (%d)")
                                      or _("%s, who are no more (%d)"),
                                      e.p.nation:plural_translation(), e.sum))
    local any = false
    for _j, d in ipairs(deeds) do
      local n = ledger_count(e.p, d[1])
      if n > 0 then
        any = true
        table.insert(lines, "   " .. string.format(d[3], n))
      end
    end
    if not any then
      table.insert(lines, "   " .. _("nothing is written"))
    end
  end
  local text = table.concat(lines, "\n")
  for p in players_iterate() do
    if p:is_human() then
      notify.page(p, _("The Ledger"), head, text)
    end
  end
end

ledger_flood_seen = false
ledger_closed = false

function ledger_turn(turn, year)
  -- Those who came through the waters are counted once, as they settle.
  if flood_state == "rising" or flood_state == "flooded"
     or flood_state == "receding" then
    ledger_flood_seen = true
  elseif flood_state == "done" and ledger_flood_seen then
    ledger_flood_seen = false
    for p in players_iterate() do
      if p.is_alive then
        ledger_add(p, "saved", p:num_units())
      end
    end
  end
  -- The last human player's people is gone.
  if ledger_closed then
    return
  end
  local dead = false
  for p in players_iterate() do
    if p:is_human() then
      if p.is_alive then
        return
      end
      dead = true
    end
  end
  if dead then
    ledger_closed = true
    ledger_read(_("The ledger is opened"),
                _("Your people are no more. A book is opened that was never closed, and what is written there is read aloud."))
  end
end
signal.connect("turn_begin", "ledger_turn")

end)()
