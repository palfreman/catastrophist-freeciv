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
}
-- After the Flood the Dinosaurs are gone and the Giants are fallen.
local function active_predators()
  if flood_state == "rising" or flood_state == "flooded"
     or flood_state == "receding" or flood_state == "done" then
    return { "Sabre-tooth Tiger", "Fallen Giant", "Griffin", "Horsemen" }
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

local vigour_loss_per_kill = 2
local vigour_recovery = 0.3
local vigour_viable = 25
local adamic_vigour_floor = 50   -- before the Fall no species can be hunted lower

local species_plural = {
  ["Sabre-tooth Tiger"] = "sabre-toothed tigers", ["Giant"] = "giants",
  ["Dinosaur"] = "dinosaurs", ["Griffin"] = "griffins",
  ["Fallen Giant"] = "the fallen giants", ["Horsemen"] = "wild horses",
}

function get_vigour(name)
  if name == "Sabre-tooth Tiger" then return vigour_tiger
  elseif name == "Giant" then return vigour_giant
  elseif name == "Dinosaur" then return vigour_dinosaur
  elseif name == "Griffin" then return vigour_griffin
  elseif name == "Fallen Giant" then return vigour_fallen
  elseif name == "Horsemen" then return vigour_horse end
  return 100
end

function set_vigour(name, v)
  if name == "Sabre-tooth Tiger" then vigour_tiger = v
  elseif name == "Giant" then vigour_giant = v
  elseif name == "Dinosaur" then vigour_dinosaur = v
  elseif name == "Griffin" then vigour_griffin = v
  elseif name == "Fallen Giant" then vigour_fallen = v
  elseif name == "Horsemen" then vigour_horse = v end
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
    notify.all(_("No one has seen %s for a long time. They are gone."), plural)
  elseif old > vigour_viable and new <= vigour_viable then
    notify.all(_("Hunters say %s are now rarely seen."), plural)
  end
end

function predator_recovery(turn, year)
  for _n, name in ipairs({ "Sabre-tooth Tiger", "Giant", "Dinosaur", "Griffin",
                           "Fallen Giant", "Horsemen" }) do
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

-- After the Fall wild animals multiply with the human population. (Before
-- it, the balance of the Garden below governs them.)
function spawn_predators(turn, year)
  if not fall_done then
    return
  end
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

-- Catastrophist: the balance of the Garden.
--
-- Before the Fall man is one more animal, and the beasts keep his numbers
-- in check as foxes keep down the rabbits (a Lotka-Volterra cycle):
-- * The beasts live on what they kill. Every person they take goes into a
--   common larder and every beast eats from it each turn. While there is
--   food to spare cubs are born near the people; when it runs out the
--   hungriest beasts (those farthest from any people) die off.
-- * A few people spread thinly through the endless jungle are seldom found;
--   many are hunted hard. The chance that a beast beside its prey attacks
--   rises steeply with that people's number of cities (an S-shaped curve,
--   half its full strength at garden_notice cities), and where people are
--   many more beasts are drawn in from the wild. A people down to its last
--   few cities is not hunted in them at all.
-- So men multiply, the beasts follow, men are thinned out, the beasts
-- starve, and men multiply again; only the Fall breaks the cycle. A few of
-- every kind always roam the Garden. The beasts move only as this script
-- leads them (the Animal Kingdom AI is held still), and fights are decided
-- here by Freeciv's combat odds. All this stops at the Fall, when the old
-- rules (spawn_predators, predators_hunt_cities) take over.
garden_larder = 0                -- food taken by the beasts and not yet eaten
local garden_appetite = 0.12     -- food one beast eats a turn
local garden_cub_cost = 1.5      -- food that raises one more beast
local garden_max_cubs = 2        -- most beasts born in a turn, and one more
local garden_cubs_per_cities = 3 -- for every this many cities
local garden_notice = 8          -- cities at which half the hunts find prey
local garden_hill = 4            -- how sharply hunting grows with the cities
local garden_pounce = 0.6        -- chance a beast beside its prey attacks (at most)
local garden_refuge = 3          -- a people with no more cities is not hunted in them
local garden_draw = 0.1          -- beasts drawn in a turn per city, when hunting is best
local garden_reach_sq = 36       -- how far (squared distance) beasts scent prey
local garden_open_chance = 0.15  -- chance a beast beside people out in the open attacks
local garden_lose_interest = 0.5 -- chance a beast that held back loses interest,
                                 -- less the better its chances of a kill
local garden_bored_turns = { 4, 8 } -- for how many turns it then leaves people be

-- Beasts that have lost interest, by unit id: the turn they hunt again.
-- (Not saved: after a reload every beast is keen again.)
local garden_bored = {}
-- The fewest of each kind that always roam the Garden (they neither starve
-- nor stay away for long).
local garden_min = { ["Sabre-tooth Tiger"] = 2, ["Dinosaur"] = 2,
                     ["Giant"] = 2, ["Griffin"] = 2, ["Horsemen"] = 2 }

-- Combat strength, mirroring units.ruleset: attack (or defense), hit
-- points, firepower; for beasts also the tiles they cover in a turn.
local beast_stats = {
  ["Sabre-tooth Tiger"] = { 3, 10, 1, 2 },
  ["Dinosaur"] = { 6, 30, 1, 1 },
  ["Giant"] = { 5, 20, 1, 1 },
  ["Griffin"] = { 4, 10, 1, 3 },
  ["Horsemen"] = { 2, 10, 1, 2 },
}
local defender_stats = {
  ["Man"] = { 1, 10, 1 },
  ["Settlers"] = { 1, 20, 1 },
  ["Giant"] = { 4, 20, 1 },
  ["Horsemen"] = { 1, 10, 1 },
}
local terrain_defense = { Jungle = 1.25, Forest = 1.25, Swamp = 1.25,
                          Hills = 1.5, Mountains = 2 }

-- Chance that an attacker wins, by Freeciv's rules of combat rounds.
local function win_chance(a, ahp, afp, d, dhp, dfp)
  local p = a / (a + d)
  local need = math.ceil(dhp / afp)     -- rounds the attacker must win
  local spare = math.ceil(ahp / dfp)    -- rounds it may lose
  local total, comb, pn = 0, 1, p ^ need
  for k = 0, spare - 1 do
    if k > 0 then
      comb = comb * (need - 1 + k) / k
    end
    total = total + comb * pn * (1 - p) ^ k
  end
  return total
end

-- Each person the beasts kill feeds them.
function garden_unit_lost(unit, owner, reason, killer)
  if not fall_done and killer ~= nil and owner ~= killer
     and killer.nation:rule_name() == "Animal Kingdom" then
    garden_larder = garden_larder + 1
  end
end
signal.connect("unit_lost", "garden_unit_lost")

local function garden_can_stand(name, tile)
  local homes = predator_homes[name]
  return homes ~= nil and homes[tile.terrain:rule_name()] ~= nil
         and tile:num_units() == 0 and tile:city() == nil
end

-- How likely a beast beside a people's prey is to attack it.
local function garden_hunt_chance(cities)
  local c = cities ^ garden_hill
  return garden_pounce * c / (c + garden_notice ^ garden_hill)
end

-- A random empty tile where the beast can live, at a squared distance from
-- the city between near_sq and far_sq.
local function garden_site(city, name, near_sq, far_sq)
  local candidates = {}
  for tile in city.tile:circle_iterate(far_sq) do
    if tile:sq_distance(city.tile) >= near_sq and garden_can_stand(name, tile) then
      table.insert(candidates, tile)
    end
  end
  if #candidates == 0 then
    return nil
  end
  return candidates[random(1, #candidates)]
end

-- A beast attacks the people on a tile.
local function garden_pounce_on(beast, tile, animals, ncities)
  local name = beast.utype:rule_name()
  local st = beast_stats[name] or { 3, 10, 1, 1 }
  local city = tile:city()
  local best, best_d, best_hp, best_fp, best_v = nil, 0, 0, 0, -1
  for u in tile:units_iterate() do
    if u.owner ~= animals then
      local ds = defender_stats[u.utype:rule_name()] or { 1, 10, 1 }
      local v = ds[1] * ds[2] * ds[3]
      if v > best_v then
        best, best_d, best_hp, best_fp, best_v = u, ds[1], ds[2], ds[3], v
      end
    end
  end
  local carry_off = city ~= nil
  if best ~= nil then
    local d = best_d * (terrain_defense[tile.terrain:rule_name()] or 1)
    if city ~= nil then
      d = d * 1.5      -- fortified within the settlement
    end
    if random(1, 1000) > 1000 * win_chance(st[1], st[2], st[3], d, best_hp, best_fp) then
      -- Driven off and killed.
      edit.unit_kill(beast, "killed", best.owner)
      return
    end
    local owner = best.owner
    edit.unit_kill(best, "killed", animals)
    if city == nil then
      return
    end
    notify.player(owner, _("A wild beast breaks into %s and carries off one of its people!"),
                  city.name)
  elseif city ~= nil then
    notify.player(city.owner, _("A wild beast mauls the people of %s!"), city.name)
  end
  if carry_off and city:exists() then
    if city.size > 1 or ncities > garden_refuge then
      garden_larder = garden_larder + 1
      city:change_size(-1, nil)
    end
  end
end

function garden_turn(turn, year)
  if fall_done then
    return
  end
  local animals = find_animal_player()
  if animals == nil then
    return
  end

  -- The prey: cities, and people out in the open.
  local ncities = {}
  local prey = {}
  local all_cities = {}
  for p in players_iterate() do
    if p ~= animals then
      local n = 0
      for c in p:cities_iterate() do
        n = n + 1
        table.insert(all_cities, c)
      end
      ncities[p.name] = n
      for c in p:cities_iterate() do
        if n > garden_refuge then
          table.insert(prey, { tile = c.tile, owner = p, in_open = false })
        end
      end
    end
  end
  for p in players_iterate() do
    if p ~= animals then
      for u in p:units_iterate() do
        local t = u.tile
        if t:city() == nil and t.terrain:class_name() ~= "Oceanic" then
          table.insert(prey, { tile = t, owner = p, in_open = true })
        end
      end
    end
  end

  -- The beasts stalk and attack.
  local beasts, count = {}, {}
  for u in animals:units_iterate() do
    table.insert(beasts, u)
  end
  for _i, beast in ipairs(beasts) do
    if beast:exists() then
      local here = beast.tile
      local target, best = nil, garden_reach_sq + 1
      for _j, pr in ipairs(prey) do
        local d = here:sq_distance(pr.tile)
        if d < best then
          target, best = pr, d
        end
      end
      local bored = (garden_bored[beast.id] or 0) > turn
      if target ~= nil and bored then
        -- It has lost interest: it moves away from the people.
        local name = beast.utype:rule_name()
        local steps = (beast_stats[name] or { 0, 0, 0, 1 })[4]
        while steps > 0 do
          local step, step_d = nil, best
          for adj in here:square_iterate(1) do
            local d = adj:sq_distance(target.tile)
            if d > step_d and garden_can_stand(name, adj) then
              step, step_d = adj, d
            end
          end
          if step == nil then
            break
          end
          edit.unit_teleport(beast, step, nil, false, false, false, false, false)
          here, best, steps = step, step_d, steps - 1
        end
      elseif target ~= nil then
        local name = beast.utype:rule_name()
        local steps = (beast_stats[name] or { 0, 0, 0, 1 })[4]
        while best > 2 and steps > 0 do
          local step, step_d = nil, best
          for adj in here:square_iterate(1) do
            local d = adj:sq_distance(target.tile)
            if d < step_d and garden_can_stand(name, adj) then
              step, step_d = adj, d
            end
          end
          if step == nil then
            break
          end
          edit.unit_teleport(beast, step, nil, false, false, false, false, false)
          here, best, steps = step, step_d, steps - 1
        end
        if best <= 2 and target.owner.is_alive then
          -- People out in the open are fair game; a settlement of a thin
          -- people is hard to find.
          local chance = target.in_open and garden_open_chance
                         or garden_hunt_chance(ncities[target.owner.name] or 0)
          if random(1, 1000) <= 1000 * chance then
            garden_pounce_on(beast, target.tile, animals,
                             ncities[target.owner.name] or 0)
          elseif random(1, 1000)
                 <= 1000 * garden_lose_interest * (1 - chance / garden_pounce) then
            -- The poorer its chances, the sooner it gives up and goes.
            garden_bored[beast.id] = turn + random(garden_bored_turns[1],
                                                   garden_bored_turns[2])
          end
        end
      else
        -- Nothing to hunt: it roams.
        local name = beast.utype:rule_name()
        local ways = {}
        for adj in here:square_iterate(1) do
          if garden_can_stand(name, adj) then
            table.insert(ways, adj)
          end
        end
        if #ways > 0 and random(1, 2) == 1 then
          edit.unit_teleport(beast, ways[random(1, #ways)], nil, false, false, false, false, false)
        end
      end
    end
  end

  -- The beasts eat, breed and starve. (Some cities may be gone now.)
  all_cities = {}
  for p in players_iterate() do
    if p ~= animals then
      for c in p:cities_iterate() do
        table.insert(all_cities, c)
      end
    end
  end
  beasts = {}
  for u in animals:units_iterate() do
    local name = u.utype:rule_name()
    count[name] = (count[name] or 0) + 1
    table.insert(beasts, u)
  end
  garden_larder = garden_larder - garden_appetite * #beasts
  if garden_larder < 0 then
    -- The hungriest die: those farthest from any people.
    local starving = math.floor(-garden_larder)
    if random(1, 1000) <= 1000 * (-garden_larder - starving) then
      starving = starving + 1
    end
    garden_larder = 0
    local far = {}
    for _i, u in ipairs(beasts) do
      local nearest = 1000000
      for _j, c in ipairs(all_cities) do
        local d = u.tile:sq_distance(c.tile)
        if d < nearest then
          nearest = d
        end
      end
      table.insert(far, { u = u, d = nearest + random(0, 9) })
    end
    table.sort(far, function(x, y) return x.d > y.d end)
    for _i, f in ipairs(far) do
      if starving <= 0 then
        break
      end
      local name = f.u.utype:rule_name()
      if f.u:exists() and (count[name] or 0) > (garden_min[name] or 0) then
        count[name] = count[name] - 1
        edit.unit_kill(f.u, "disbanded", nil)
        starving = starving - 1
      end
    end
  elseif #all_cities > 0 then
    local cubs = math.min(garden_max_cubs + #all_cities // garden_cubs_per_cities,
                          math.floor(garden_larder / garden_cub_cost))
    for _i = 1, cubs do
      local site = predator_site(all_cities[random(1, #all_cities)])
      local picked = site and pick_species(site.terrain)
      if picked ~= nil then
        edit.create_unit(animals, site.tile, find.unit_type(picked), 0, nil, -1)
        count[picked] = (count[picked] or 0) + 1
        garden_larder = garden_larder - garden_cub_cost
      end
    end
  end

  -- Where people are many, more beasts are drawn in from the wild.
  for p in players_iterate() do
    local n = ncities[p.name] or 0
    if p ~= animals and n > 0 then
      local drawn = n * garden_draw * garden_hunt_chance(n) / garden_pounce
      local whole = math.floor(drawn)
      if random(1, 1000) <= 1000 * (drawn - whole) then
        whole = whole + 1
      end
      local list = {}
      for c in p:cities_iterate() do
        table.insert(list, c)
      end
      for _i = 1, whole do
        if #list > 0 then
          local site = predator_site(list[random(1, #list)])
          local picked = site and pick_species(site.terrain)
          if picked ~= nil then
            edit.create_unit(animals, site.tile, find.unit_type(picked), 0, nil, -1)
            count[picked] = (count[picked] or 0) + 1
          end
        end
      end
    end
  end

  -- A few of every kind always wander in from the far jungle.
  if #all_cities > 0 then
    for name, least in pairs(garden_min) do
      if (count[name] or 0) < least then
        local site = garden_site(all_cities[random(1, #all_cities)], name,
                                 garden_reach_sq + 13, 4 * garden_reach_sq)
        if site ~= nil then
          edit.create_unit(animals, site, find.unit_type(name), 0, nil, -1)
        end
      end
    end
  end
end
signal.connect("turn_begin", "garden_turn")

-- In the Garden the beasts go only where the balance above leads them: the
-- Animal Kingdom's own wandering and fighting is held back.
function garden_hold_beasts(player, is_new_phase)
  if fall_done or player.nation:rule_name() ~= "Animal Kingdom" then
    return
  end
  for u in player:units_iterate() do
    edit.unit_add_movepoints(u, -1000000)
  end
end
signal.connect("player_phase_begin", "garden_hold_beasts")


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
    if not p:is_human() and p.nation:rule_name() ~= "Animal Kingdom" then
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
    return    -- before the Fall see garden_turn
  end
  local animals = find_animal_player()
  if animals == nil then
    return
  end
  local prey = {}
  for p in players_iterate() do
    if p ~= animals then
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
        notify.player(owner, _("A wild beast mauls the people of %s!"),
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
        notify.player(owner, _(how.msg))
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

  if recruits[name] ~= nil and is_animal_player(owner) and killer_is_civ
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
  notify.player(owner, _("The people of %s pack up and leave: %d Women set out, and the buildings are sold for %d gold."),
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
     or is_beast_player(owner) or is_beast_player(killer) then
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
                      ["Pirate"] = true }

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
  notify.all(_("Travellers tell of a new people, the %s, in a far land."),
             people.nation:plural_translation())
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
