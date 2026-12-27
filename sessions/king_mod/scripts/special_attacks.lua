-- ***********************************************
-- * Ray
-- ***********************************************

function beholder_ray_attack()

  local dist2table = {
    { d = 3, a = "ray02m" },
    { d = 5, a = "ray05m" },
    { d = 10, a = "ray10m" }

    -- d   - distance
    -- a   - atom tag
  }

  local target = Attack.get_target()                            -- epicentre

  --local target = Attack.get_targets_count()

  Attack.aseq_rotate(0, target, "cast")
  Attack.act_rotate(0,0.1, 0, target)
  local atk_x = Attack.aseq_time(0, "x")                   -- x time of attacker

  local d = Attack.cell_mdist(0,target) -- dist in meters
  d = math.floor( d +1)

  --local found_item = nil
  --local ldist = 10000

  --for ii,ti in ipairs(dist2table) do
    --local dd = math.abs(ti.d - d)
    --if dd < ldist then
      --ldist = dd
      --found_item = ti
    --end
  --end
  local found_item = "ray02m"
  if d>2 and d<10 then found_item="ray0"..d.."m" end
  if d>9 then found_item="ray"..d.."m" end

  --if found_item ~= nil then

    kb_tome_v2_spell_effect(Attack.act_damage,target)

    local a = kb_tome_v2_spell_effect(Attack.atom_spawn,0,0,found_item,Attack.angleto(0,target))
    local acid_x = Attack.aseq_time(a, "x")
    local acid_y = Attack.aseq_time(a, "y")
    Attack.aseq_timeshift( 0, acid_x - atk_x )

    -- damage time
    Attack.dmg_timeshift( target, acid_y )

      -- seqs of receiver time
    local hit_x = Attack.aseq_time( target, "x" )
    Attack.aseq_timeshift( target, acid_y - hit_x )
    kb_tome_v2_spell_effect(Attack.atom_spawn,target, acid_y - hit_x*2, "hll_beholder_post", 0, true)


    return true
  --end

  --return false
end

-- ***********************************************
-- * Lightning
-- ***********************************************

function archmage_lightning_attack()

  local dist2table = {
    { d = 2, a = "hll_attack_archmage_2lighting" },
    { d = 4, a = "hll_attack_archmage_4lighting" },
    { d = 6, a = "hll_attack_archmage_6lighting" },
    { d = 8, a = "hll_attack_archmage_8lighting" },
    { d = 10, a = "hll_attack_archmage_10lighting" },
    { d = 12, a = "hll_attack_archmage_12lighting" },
    { d = 15, a = "hll_attack_archmage_15lighting" }

    -- d   - distance
    -- a   - atom tag
  }

  local target = Attack.get_target()                            -- epicentre


  --local target = Attack.get_targets_count()

  Attack.aseq_rotate(0, target, "attack")
  local atk_x = Attack.aseq_time(0, "x")                   -- x time of attacker

  local d = Attack.cell_mdist(0,target) -- dist in meters

  local found_item = nil
  local ldist = 10000

  for ii,ti in ipairs(dist2table) do
    local dd = math.abs(ti.d - d)
    if dd < ldist then
      ldist = dd
      found_item = ti
    end
  end

  if found_item ~= nil then

    kb_tome_v2_spell_effect(Attack.act_damage,target)

    local a = kb_tome_v2_spell_effect(Attack.atom_spawn,0,0,found_item.a,Attack.angleto(0,target))
    local acid_x = Attack.aseq_time(a, "x")
    local acid_y = Attack.aseq_time(a, "y")
    Attack.aseq_timeshift( 0, acid_x - atk_x )

    -- damage time
    Attack.dmg_timeshift( target, acid_y )
    kb_tome_v2_spell_effect(Attack.atom_spawn,target, acid_y, "hll_post_archmage_lighting",0,true)


      -- seqs of receiver time
    local hit_x = Attack.aseq_time( target, "x" )
    Attack.aseq_timeshift( target, acid_y - hit_x )


    return true
  end

  return false
end

function archmage_lightning_selcells()

  Attack.railgun(false)
  local ccnt = Attack.cell_count()
  for i=0,ccnt-1 do

    local cell = Attack.cell_get(i)

    if (not Attack.cell_is_empty(cell)) then        -- is empty (has no live object)
      if Attack.act_enemy(cell) then      -- can receive this attack
        if Attack.act_applicable(cell) then      -- can receive this attack
          local d = Attack.cell_dist(0,cell)
          if d < 4 then
            Attack.marktarget(cell)           -- select it
          end
        end
      end
    end
  end
  return true
end

-- ***********************************************
-- * Shaman badabum
-- ***********************************************

function special_shaman_spirit_dance_attack()

  local target = Attack.get_target()                            -- epicentre
  local text=""

  Attack.aseq_remove(0)
  Attack.act_aseq(0,"cast")

  local dmgts1 = Attack.aseq_time(0, "x")                   -- x time of attacker
  local dmgts2 = Attack.aseq_time("oldaxe", "x")   -- x time of effect atom
  kb_tome_v2_spell_effect(Attack.atom_spawn,target, dmgts1-dmgts2, "oldaxe" )      -- summon atom at x time
  local dmgts3 = Attack.aseq_time("oldaxe", "y")

  local count=Attack.act_size(0)
  local dmg_min,dmg_max = text_range_dec(Attack.get_custom_param("damage"))
  local power=tonumber(Attack.get_custom_param("power"))

  local damage=Game.CurLocRand(dmg_min,dmg_max)
  local typedmg=Attack.get_custom_param("typedmg")
  Attack.atk_set_damage(typedmg,damage,damage)

  local dmgt = dmgts1-dmgts2+dmgts3
  common_cell_apply_damage(target , dmgt)
  damage = math.min(Attack.act_totalhp(target), (Attack.act_damage_results(target)))

  if not Attack.act_feature(target,"undead,plant,pawn,golem") then --здоровье пьем только из живых

  local function check_cure(i)
  	return (Attack.act_ally(i)) and (Attack.act_need_cure(i)) and not Attack.act_feature(i,"plant,undead,pawn,golem") and not Attack.act_temporary(i) 
  end
  -- считаем сколько юнитов нужно лечить
  local acnt = Attack.act_count()
    local need_cure=0
      for i=1,acnt-1 do
        if check_cure(i) then need_cure=need_cure+1 end
      end
  -- пересчитываем урон в лечилку
  local cure=math.ceil(damage/need_cure*power/100)

  --лечим
    for i=1,acnt-1 do
      if check_cure(i) then
      --and (Attack.act_name(i)=="shaman")
        --local name=Attack.act_name(i)
        --  срезаем величину лечения до необходимого для конкретного юнита
        --local max_hp = Attack.act_getpar(i,"hitpoint")
        local max_hp = Attack.act_get_par(i,"health")

        local cure_hp=cure
        local cur_hp = Attack.act_hp(i)
        if cure_hp > max_hp - cur_hp then cure_hp = max_hp - cur_hp end

        local a = kb_tome_v2_spell_effect(Attack.atom_spawn,i, dmgt, "effect_total_cure")
        local dmgts = Attack.aseq_time(a, "x")
        kb_tome_v2_spell_cure(Attack.act_cure,i, cure_hp, dmgt+dmgts)

        local name,tcure="",""
        if Attack.act_size(i)>1 then
          name="<label=cpsn_"..Attack.act_name(i)..">"
          tcure="<label=add_blog_healtext_22>"
        else
          name="<label=cpn_"..Attack.act_name(i)..">"
          tcure="<label=add_blog_healtext_21>"
        end

         if Attack.act_size(i)>1 then
            Attack.log(dmgt,"add_blog_cure_2","target",blog_side_unit(i,0),"special",cure_hp)
         else
            Attack.log(dmgt,"add_blog_cure_1","target",blog_side_unit(i,0),"special",cure_hp)
         end

  --      text=text.."<label=add_blog_healtext_1>"..name..tcure..cure_hp.."<label=add_blog_healtext_3>"

       end
    end
  end

--  Attack.act_damage_addlog(target,"add_blog_heal_",true)
--  Attack.log_special(text) -- работает

  return true
end

-- ***********************************************
-- * Shaman totems
-- ***********************************************

function special_shaman_totem()

  local target, name, health = Attack.get_target(), Attack.get_custom_param("atomname"), tonumber(Attack.get_custom_param("health"))

  local totem = kb_tome_v2_spell_effect(Attack.atom_spawn,target, 0, name)
  Attack.act_aseq( totem, "appear" )

  local count = Attack.act_size(0)
  local hp = health * count
  Attack.act_hp( totem, hp )
  Attack.act_set_par( totem, "health", hp )

  local edg = 1
  if Attack.act_belligerent(0) == 1 then
    edg = 0
  end

  Attack.act_edge( totem, edg )
  Attack.val_store( totem, "power", count )
  Attack.val_store( totem, "belligerent", Attack.act_belligerent(0))
  Attack.log_label("add_blog_place_") -- работает

  return true

end

function special_demoness_pentagramm()

  local target, name, duration = Attack.get_target(), Attack.get_custom_param("atomname"), Attack.get_custom_param("duration")

  Attack.aseq_rotate(0, target, "cast")
  local pentagramm = kb_tome_v2_spell_effect(Attack.atom_spawn,target, Attack.aseq_time(0, "x"), name, 0)
  --local count = Attack.act_size(0)
  --local hp = health * count
  --Attack.act_hp( totem, hp )

  Attack.val_store( pentagramm, "belligerent", Attack.act_belligerent(0) )
  Attack.val_store( pentagramm, "time_last", duration )
  Attack.log_label("add_blog_place_") -- работает

  return true

end


-- ***********************************************
-- * alchemist acid cannon
-- ***********************************************

function alchemist_acidcannon_attack()

  local dist2table = {
    { d = 1.8, a = "hll_acidcannon1" },
    { d = 3.6, a = "hll_acidcannon2" },
    { d = 5.4, a = "hll_acidcannon3" }

    -- d   - distance
    -- a   - atom tag
  }

  local target = Attack.get_target()                            -- epicentre


  --local target = Attack.get_targets_count()

  Attack.aseq_rotate(0, target, "attack")
  local atk_x = Attack.aseq_time(0, "x")                   -- x time of attacker

  local d = Attack.cell_mdist(0,target) -- dist in meters

  local found_item = nil
  local ldist = 10000

  for ii,ti in ipairs(dist2table) do
    local dd = math.abs(ti.d - d)
    if dd < ldist then
      ldist = dd
      found_item = ti
    end
  end

  if found_item ~= nil then

    --Attack.act_damage(target)

    local a = kb_tome_v2_spell_effect(Attack.atom_spawn,0,0,found_item.a,Attack.angleto(0,target))
    local acid_x = Attack.aseq_time(a, "x")
    local acid_y = Attack.aseq_time(a, "y")
    Attack.aseq_timeshift( 0, acid_x - atk_x )

    -- damage time
--[[    Attack.dmg_timeshift( target, acid_y )

      -- seqs of receiver time
    local hit_x = Attack.aseq_time( target, "x" )
    Attack.aseq_timeshift( target, acid_y - hit_x )]]

  local targets = {}
  alchemist_acidcannon_enum_targets(target, function (c) table.insert(targets, c) end)

  for i,target in ipairs(targets) do
      common_cell_apply_damage(target, acid_y)       -- apply damage
  end


    return true
  end

  return false
end

function alchemist_acidcannon_filter( cell, present )
  if present then
    return true
  end
  return Attack.act_enemy(cell) and Attack.act_applicable(cell)
end

function alchemist_acidcannon_selcells()

  --Attack.railgun(true)
  local ccnt = Attack.cell_count()
  for i=0,ccnt-1 do

    local cell = Attack.cell_get(i)

    if (not Attack.cell_is_empty(cell)) then        -- is empty (has no live object)
      if Attack.act_enemy(cell) or Attack.act_pawn(cell) then      -- can receive this attack
        if Attack.act_applicable(cell) then      -- can receive this attack
          local d = Attack.cell_dist(0,cell)
          if d < 4 then
            Attack.marktarget(cell)           -- select it
          end
        end
      end
    end
  end
  return true
end


function alchemist_acidcannon_enum_targets(target, func)

  local ang = Attack.angleto(0, target)
  local dir = Game.Ang2Dir(ang)
  local ang2 = Game.Dir2Ang(dir)

  function select(c)
    --local id = Attack.cell_id(c)
    if Attack.cell_present(c) and (Attack.act_enemy(c) or Attack.act_ally(c) or Attack.act_pawn(c)) then
        func(c)
    end
  end

  if (math.abs(ang - ang2) < .001) then -- стрельба по прямой
    local c = 0
    while true do
      c = Attack.cell_adjacent(c, dir)
      if c == nil then break end
      select(c)
      if Attack.cell_id(c) == Attack.cell_id(target) then break end
    end
  elseif Attack.cell_dist(0, target) == 2 then
    select(target)
  else
    c = Attack.cell_adjacent(0, dir)
    if c == nil then return true end
    select(c)
    if wrap(ang - ang2, -math.pi, math.pi) > 0 then
      c = Attack.cell_adjacent(c, wrap(dir+1, 6))
    else
      c = Attack.cell_adjacent(c, wrap(dir-1, 6))
    end
    if c == nil then return true end
    select(c)
    c = Attack.cell_adjacent(c, dir)
    if c == nil then return true end
    select(c)
  end

end

function alchemist_acidcannon_highlight(target)

  alchemist_acidcannon_enum_targets(target, function (c) Attack.cell_select(c, "avenemy") end)

  return true

end


-- ***********************************************
-- * Ogre Rage
-- ***********************************************

function special_ogre_rage_attack()

--  local target = Attack.get_target()
  local duration = Attack.get_custom_param("duration")
  local power = Attack.get_custom_param("power")
  local attack = Attack.act_get_par(0, "attack")

--      if target == nil then

    Attack.act_del_spell(0,"spell_weakness")
    Attack.act_del_spell(0,"special_ogre_rage")

		Attack.act_ap(0, Attack.act_ap(0) + tonumber(Attack.get_custom_param("ap")))
    kb_tome_v2_spell_apply(Attack.act_apply_spell_begin, 0, "special_ogre_rage", duration, false )
        Attack.act_apply_par_spell( "attack", attack*power/100, 0, 0, duration, false)
    Attack.act_apply_spell_end()
        Attack.act_aseq( 0, "cast" )
        --Attack.atom_spawn(0, 0, "magic_bondage", Attack.angleto(0))
--      end
  return true
end

-- ***********************************************
-- * Magic shield
-- ***********************************************
function special_magic_shield_attack()

  local target = Attack.get_target()

  if (target ~= nil) then
  
    if Attack.act_belligerent(target, nil) == 1 and cur_round<11 then
      Game.GVNumInc("magic_shield_used", 1)
    end
  
    local duration = Logic.obj_par("special_magic_shield","duration")
    local dfactor = Logic.obj_par("special_magic_shield","power")

    Attack.act_del_spell(target,"special_magic_shield")

    kb_tome_v2_spell_apply(Attack.act_apply_spell_begin, target, "special_magic_shield", duration, false )
    --Attack.act_apply_par_spell( "dfactor", dfactor/100, 0, 0, duration, false)
      Attack.act_posthitslave(target, "post_magic_shield", duration)
    Attack.act_apply_spell_end()

    Attack.aseq_rotate(0, target, "cast")
--    Attack.act_aseq( 0, "cast" )
    dmgts = Attack.aseq_time(0, "x")

    kb_tome_v2_spell_effect(Attack.atom_spawn,target, dmgts , "shield" )
  end

  return true
end

-- ***********************************************
-- * Berserk
-- ***********************************************

function special_berserk_attack()

  local duration = Logic.obj_par("special_berserk","duration")
  local power = Logic.obj_par("special_berserk","power")
  local penalty = Logic.obj_par("special_berserk","penalty")

  local attack = Attack.act_get_par(0, "attack")
  local initiative = Attack.act_get_par(0, "initiative")
  local defense = Attack.act_get_par(0, "defense")
  local krit = Attack.act_get_par(0, "krit")

--    if target == nil then
    kb_tome_v2_spell_apply(Attack.act_apply_spell_begin, 0, "special_berserk", duration, false )
        Attack.act_apply_par_spell( "attack", 0, power, 0, duration, false)
        Attack.act_apply_par_spell("autofight", 1, 0, 0, duration, false)
        Attack.act_apply_par_spell( "initiative", 0, power, 0, duration, false)
        Attack.act_apply_par_spell( "defense", 0, -penalty, 0, duration, false)
        Attack.act_apply_par_spell( "krit", krit*power/100, 0, 0, duration, false)
    Attack.act_apply_spell_end()
    Attack.act_aseq( 0, "cast" )

  --  Attack.atom_spawn(0, 0, "magic_lioncup", Attack.angleto(0))
--    end
  return true
end

-- ***********************************************
-- * Haste
-- ***********************************************

function special_haste_attack()

  local duration = Logic.obj_par("special_haste","duration")
  local power = Logic.obj_par("special_haste","power")

  local speed = Attack.act_get_par(0, "speed")

--    if target == nil then

--    Attack.act_del_spell(0,"special_haste")
--    Attack.act_del_spell(0,"spell_haste")

--    Attack.act_apply_spell_begin( 0, "special_haste", duration, false )
--        Attack.act_apply_par_spell( "speed", speed*power/100, 0, 0, duration, false)
--    Attack.act_apply_spell_end()
      Attack.act_aseq( 0, "speed" )
		    Attack.act_ap(0, Attack.act_ap(0) + Attack.act_ap(0))
      kb_tome_v2_spell_effect(Attack.atom_spawn,0, 0, "magic_haste", Attack.angleto(0))
      --Attack.resort(0)
--        end
  return true
end

-- ***********************************************
-- * Spider Web
-- ***********************************************
function special_spider_web_attack()

  local target = Attack.get_target()

  if (target ~= nil) then
    local duration = Logic.obj_par("special_spider_web","duration")

    Attack.act_del_spell(target,"special_spider_web")

    kb_tome_v2_spell_apply(Attack.act_apply_spell_begin, target, "special_spider_web", duration, false )
        --Attack.act_skipmove(target,duration)
      Attack.act_apply_par_spell( "dismove", 1, 0, 0, duration, false)
    Attack.act_apply_spell_end()
    --Attack.angleto(0, target)
    Attack.aseq_rotate(0,target)
    local start = Attack.aseq_time(0)

	kb_tome_v2_spell_effect(Attack.atom_spawn,target, start, "spiderweb_effect", Attack.angleto(0,target))
    Attack.act_attach_atom( target, "spiderweb", start )
    Attack.act_aseq( 0, "cast" )
  end

  return true
end

function spider_web_onremove(caa,duration_end)
    Attack.act_deattach_atom( caa, "spiderweb", 0 )
    return true
end

-- ***********************************************
-- * Bless
-- ***********************************************

function special_bless_attack()

  local target = Attack.get_target()

    Attack.aseq_rotate(0, target, "cure")
--    Attack.act_aseq( 0, "cast" )
    dmgts = Attack.aseq_time(0, "x")

  if target~=nil  then
    --Attack.act_ally(target) then
if Attack.act_race(target)~="undead" then
    Attack.act_del_spell(target,"spell_bless")
    --Attack.act_del_spell(target,"special_holy_rage")
    Attack.act_del_spell(target,"spell_weakness")
    Attack.act_del_spell(target,"special_weakness")

    local mind, mindfire = Attack.act_get_dmg_min(target, "fire")
    local mind, mindpoison = Attack.act_get_dmg_min(target, "poison")
    local mind, mindmagic = Attack.act_get_dmg_min(target, "magic")
    local mind, mindphysical = Attack.act_get_dmg_min(target, "physical")
    local maxd, maxdfire = Attack.act_get_dmg_max(target, "fire")
    local maxd, maxdpoison = Attack.act_get_dmg_max(target, "poison")
    local maxd, maxdmagic = Attack.act_get_dmg_max(target, "magic")
    local maxd, maxdphysical = Attack.act_get_dmg_max(target, "physical")

    local bonfire = maxdfire - mindfire
    local bonpoison = maxdpoison - mindpoison
    local bonmagic = maxdmagic - mindmagic
    local bonphysical = maxdphysical - mindphysical

    local duration = Logic.obj_par("special_holy_rage","duration")
    kb_tome_v2_spell_apply(Attack.act_apply_spell_begin, target, "spell_bless", duration, false )
      --[[Attack.act_apply_dmgmin_spell( "fire", bonfire, 0, 0, duration, false)
      Attack.act_apply_dmgmin_spell( "poison", bonpoison, 0, 0, duration, false)
      Attack.act_apply_dmgmin_spell( "magic", bonmagic, 0, 0, duration, false)
      Attack.act_apply_dmgmin_spell( "physical", bonphysical, 0, 0, duration, false)]]
    Attack.act_apply_spell_end()
    if Attack.get_custom_param("rage")=="0" then
        kb_tome_v2_spell_effect(Attack.atom_spawn,target, dmgts, "magic_bless", Attack.angleto(target))
    else

      local damage=Logic.obj_par("special_holy_rage","damage")
      --local duration = Logic.obj_par("special_holy_rage","duration")
    if not Attack.act_feature(target, "plant") and not Attack.act_feature(target, "golem") then 
      kb_tome_v2_spell_apply(Attack.act_apply_spell_begin, target, "special_holy_rage", duration, false )
        Attack.act_posthitmaster(target, "features_holy_attack" ,duration)
      Attack.act_apply_spell_end()
      kb_tome_v2_spell_effect(Attack.atom_spawn,target, dmgts+0.3, "effect_hard_bless",0,true)
    end 
		
		  kb_tome_v2_spell_effect(Attack.atom_spawn,target, dmgts, "magic_bless", Attack.angleto(target))
    end
    else
    	if not Attack.act_feature(target, "plant") and not Attack.act_feature(target, "golem") then
      	local duration = Logic.obj_par("effect_holy","duration")
      	Attack.act_del_spell(target,"effect_holy")
      	effect_holy_attack(target,dmgts,duration)
      end 
    end

    if Attack.act_human(0) and Attack.get_custom_param("rage")~="0" then
      local rage=Game.CurLocRand(text_range_dec(Logic.obj_par("special_holy_rage","rage")))
      local cur_rage=Logic.hero_lu_item("rage","count")
      Logic.hero_lu_item("rage","count",cur_rage+rage)
    end

  end
  return true
end

-- ***********************************************
-- * Stupid
-- ***********************************************
function special_stupid_attack()

  local target = Attack.get_target()

  if (target ~= nil) then
    local duration = Logic.obj_par("special_stupid","duration")

    Attack.act_del_spell(target,"special_stupid")
    Attack.act_del_spell(target,"spell_magic_bondage")

    kb_tome_v2_spell_apply(Attack.act_apply_spell_begin, target, "special_stupid", duration, false )
      Attack.act_apply_par_spell( "disreload", 10, 0, 0, duration, false)
      Attack.act_apply_par_spell( "disspec", 10, 0, 0, duration, false)
    Attack.act_apply_spell_end()

    Attack.act_aseq( 0, "cast" )
    dmgts = Attack.aseq_time(0, "x")

    kb_tome_v2_spell_effect(Attack.atom_spawn,target, dmgts, "magic_bondage", Attack.angleto(target))

  end

  return true
end

-- ***********************************************
-- * Wolf cry
-- ***********************************************

function check_wolf_cry(i)

    local level = tonumber(Logic.obj_par("special_wolf_cry","level"))
    return Attack.act_enemy(i) and (Attack.act_race(i)=="human" or Attack.act_race(i)=="elf" or Attack.act_race(i)=="dwarf" or (string.find(Attack.act_name(i),"pirat") or string.find(Attack.act_name(i),"barbarian"))) and Attack.act_level(i)<=level

end

function special_wolf_cry_attack()

--  local target = Attack.get_target()
  local duration = tonumber(Logic.obj_par("special_wolf_cry","duration"))
  local power = tonumber(Logic.obj_par("special_wolf_cry","power"))

--      if target == nil then

  Attack.act_aseq( 0, "rare" )
  dmgts = Attack.aseq_time(0, "x")


  local acnt = Attack.act_count()
  for i=1,acnt-1 do
    if check_wolf_cry(i) then
      local rnd=Game.CurLocRand(1,100)

            kb_tome_v2_spell_apply(Attack.act_apply_spell_begin, i, "effect_fear", duration, false )
              Attack.act_apply_par_spell("autofight", 1, 0, 0, duration, false)
              if rnd<=power then --[[Attack.act_skipmove(i,1)]] Attack.act_apply_par_spell( "skipmove", 1, 0, 0, 1 ) end
            Attack.act_apply_spell_end()
            kb_tome_v2_spell_effect(Attack.atom_spawn,i, dmgts, "magic_scare", Attack.angleto(i))
            if Attack.act_size(i)>1 then
              Attack.log(0.001,"add_blog_fear_2", "targets", "   "..blog_side_unit(i,0))
            else
              Attack.log(0.001,"add_blog_fear_1", "target", "   "..blog_side_unit(i,0))
            end
    end
  end

        --Attack.atom_spawn(0, 0, "magic_bondage", Attack.angleto(0))
--      end
  return true
end


-- ***********************************************
-- * Werewolf
-- ***********************************************

function special_transform()
  Attack.act_aseq( 0, "transform" )
  Attack.act_del_spell(0)
  Attack.act_transform(0,Attack.aseq_time(0))
  local mt = tonumber(Attack.atom_getpar(Attack.atom_getpar(Attack.act_name(0), "transformto"), "movetype"))
  if (mt == 0 or mt == 2) and cell_trap(0) then Attack.act_again(0, true); --[[Attack.act_skipmove(0, 1)]] Attack.act_attach_modificator(0, "skipmove" , "sm_trap_tranfrom", 1, 0, 0, 1) end
  local name=Attack.act_name(0)
  if string.find(name,"bat") or name=="wolf" then
    Attack.log_label("add_blog_tr_") -- работает
  end
  if string.find(name,"vampire") then
    Attack.log_label("add_blog_trbat_") -- работает
  end
  if name=="werewolf" then
    Attack.log_label("add_blog_trwolf_") -- работает
  elseif name == "brontor" then
    Attack.log_label("add_blog_brontor_digin_")
  elseif name == "digged_brontor" then
    Attack.log_label("add_blog_brontor_digout_")
  end


  return true

end


-- ***********************************************
-- * Resurrect (phoenix)
-- ***********************************************

function special_resurrect()
	
 for i=1,10 do
 	
 	local name = Attack.act_name(Attack.cell_get_corpse(0))
 	if string.find(name,"phoenix") then
  	Attack.act_resurrect(0)
  	Attack.val_store(0,"lifes",Attack.val_restore(0,"lifes")-1);
  	return true
  else
  	Attack.cell_remove_last_corpse(0)
  end 
 end 
end

function special_change_place()

  local cycle = Attack.get_cycle()
  local target
  local sname=""

  if Attack.is_computer_move() then
    if cycle ~= 0 then Game.MessageBox('Этого не может быть потому что этого не может быть') end
      Attack.val_store("change_place", Attack.get_target())
  --[[        local targets = {}
      calccells_change_place( function (i) table.insert(targets,i) end )
      if table.getn(targets) == 0 then return true end
    target = targets[ Game.Random(1,table.getn(targets)) ] ]]
    target = Attack.cell_id(tonumber(Attack.val_restore("target")))
    cycle = 1
  end

  if (cycle == 0) then
    Attack.val_store("change_place", Attack.get_target())
   Attack.next(0)
  elseif (cycle == 1) then
    local source = Attack.val_restore("change_place")

    if target == nil then
      target = Attack.get_target()
    end

    if ((source ~= nil) and (target ~= nil)) then
      local tx,ty = Attack.act_get_center(target)
      local sx,sy = Attack.act_get_center(source)

          Attack.act_aseq(source, "telein")
          Attack.act_aseq(target, "telein")
          kb_tome_v2_spell_effect(Attack.atom_spawn,source, 0, "hll_telein" )
          kb_tome_v2_spell_effect(Attack.atom_spawn,target, 0, "hll_telein" )

          local t = Attack.aseq_time(source)

          Attack.act_aseq(source, "teleout" )
          Attack.act_aseq(target, "teleout" )
          kb_tome_v2_spell_effect(Attack.atom_spawn,source, t, "hll_teleout" )
          kb_tome_v2_spell_effect(Attack.atom_spawn,target, t, "hll_teleout" )

          kb_tome_v2_spell_effect(Attack.act_teleport,source, target, t)
      --Attack.act_teleport(target, source, 0)

         Attack.log("change_place","name",blog_side_unit(0),"target",blog_side_unit(source,-1),"targeta",blog_side_unit(target,-1))
         features_gate_keeper()
      end
    end
--      if Attack.act_size(target)>1 then
--        sname="<label=cpsn_"..Attack.act_name(target)..">"
--      else
--        sname="<label=cpn_"..Attack.act_name(target)..">"
--
--      Attack.log_special(sname) -- работает

--  end

      --Attack.log_label("add_blog_change_") -- работает
      Attack.act_aseq( 0, "castmagic" )

  return true

end

-- ***********************************************
-- * Summon Thorn
-- ***********************************************

function special_cast_thorn()

  local target = Attack.get_target()

    Attack.aseq_rotate(0,target)
    local dmgts = Attack.aseq_time(0)
    if string.find(Attack.act_name(0),"thorn") then
      Attack.act_aseq( 0, "special" )
    else
      Attack.act_aseq( 0, "cast" )
    end
    dmgts = dmgts+Attack.aseq_time(0, "x")*2

    --находим ближайшего врага
  local nearest_dist, nearest_enemy, ang_to_enemy = 10e10, nil, 0
   for i=1,Attack.act_count()-1 do
    if Attack.act_enemy(i) then
      local d = Attack.cell_dist(target,i)
      if d < nearest_dist then nearest_dist = d; nearest_enemy = i; end
    end
   end

    if nearest_enemy ~= nil then ang_to_enemy = Attack.angleto(target, nearest_enemy) end

    local count=Attack.act_size(0)
    local count_f=0
    local min_count,max_count=text_range_dec(Attack.get_custom_param("count"))

    local count_f=Game.CurLocRand(min_count*count*(1+tonumber(skill_power2("summonner",1)/100)),max_count*count*(1+tonumber(skill_power2("summonner",1)/100)))

    local type_thorn=Game.CurLocRand(1,100)
    local count_summon=0
    local unit_summon=""
    if type_thorn<50 then
      unit_summon="thorn"
    else
      unit_summon="thorn_warrior"
    end
    count_summon=math.ceil(count_f/Attack.atom_getpar(unit_summon,"leadership"))
    kb_tome_v2_spell_spawn(Attack.act_spawn,target, 0, unit_summon, ang_to_enemy, count_summon)
    Attack.act_nodraw(target, true)
    local t = Attack.aseq_time(0) - .3
    Attack.act_animate(target, "grow", t)
    Attack.act_nodraw(target, false, t)
      Attack.log_label("add_blog_summon_") -- работает
      Attack.log_special(count_summon) -- работает

    if Attack.act_name(0)=="thorn" or Attack.act_name(0)=="thorn_warrior" then
      local t = 2.
      if Attack.cell_remove_last_corpse(Attack.get_target(),t+.01) then
        Attack.act_fadeout(Attack.cell_get_corpse(Attack.get_target()),0,t)
      end
    end
    --Attack.act_aseq(target, "grow")

    --Attack.act_aseq( 0, "cast" )

  return true

end

-- ***********************************************
-- * Preparation
-- ***********************************************

function special_preparation_attack()

--  local target = Attack.get_target()
  local duration = Logic.obj_par("special_preparation","duration")
  local speed = Logic.obj_par("special_preparation","power")
--  local krit = Logic.obj_par("special_preparation","krit")
  --local cur_krit=Attack.act_get_par(0, "krit")

  --local krit_bonus=krit-cur_krit
--      if target == nil then

    Attack.act_del_spell(0,"special_preparation")

    kb_tome_v2_spell_apply(Attack.act_apply_spell_begin, 0, "special_preparation", duration, false )
--        Attack.act_apply_par_spell( "krit", krit, 0, 0, duration, false)
--        Attack.act_apply_par_spell( "speed", speed, 0, 0, duration, false)
    Attack.act_apply_spell_end()
--      end
        Attack.act_aseq( 0, "special" )
  return true
end

-- ***********************************************
-- * Suicide
-- ***********************************************

function special_suicide()

  Attack.act_aseq( 0, "death" )
  dmgts = Attack.aseq_time(0, "x")

  kb_tome_v2_spell_effect(Attack.atom_spawn,0, dmgts, "catapultfireball")
  local burn=kb_tome_native_probability("burn", tonumber(Attack.get_custom_param("burn")), attacker)

  local acnt = Attack.act_count()
  for i=1,acnt-1 do
    if (Attack.act_enemy(i) or Attack.act_ally(i)) and Attack.cell_dist(0,i)==1 then      -- contains enemy and level
      if Attack.act_applicable(i) then      -- can receive this attack
         local rnd=Game.CurLocRand(1,100)
         common_cell_apply_damage(i,dmgts)
         if rnd<=burn then
            effect_burn_attack(i,dmgts,3,nil,0)
         end
      end
    end
  end
  Attack.act_kill(0,true)

  return true
end

-- ***********************************************
-- * Summon Bear
-- ***********************************************

function special_cast_bear()

  local target = Attack.get_target()

    Attack.aseq_rotate(0,target)
    Attack.act_aseq( 0, "cast" )
    local dmgts = Attack.aseq_time(0, "x")

    --находим ближайшего врага
  local nearest_dist, nearest_enemy, ang_to_enemy = 10e10, nil, 0
   for i=1,Attack.act_count()-1 do
    if Attack.act_enemy(i) then
      local d = Attack.cell_dist(target,i)
      if d < nearest_dist then nearest_dist = d; nearest_enemy = i; end
    end
   end

    if nearest_enemy ~= nil then ang_to_enemy = Attack.angleto(target, nearest_enemy) end

    local count=Attack.act_size(0)
    local count_bear=tonumber(Attack.get_custom_param("count"))
    local caster=tonumber(Attack.get_custom_param("caster"))
--    local cast_bear=0
    local min_count,max_count=text_range_dec(Attack.get_custom_param("count"))

    local type_bear=Game.CurLocRand(1,100)
    --local d = Attack.atom_spawn(target, dmgts, "effect_cast_bear", Attack.angleto(0,target))
--    local dmgts1 = Attack.aseq_time(d, "x")
    local count_summon=0
    local unit_summon=""
    if type_bear<50 then
      unit_summon="bear2"
    else
          unit_summon="bear"
    end
		-- округление в меньшую сторону, но не меньше 1 юнита. Разнообразнее диапазон
    count_summon=math.max(1,math.ceil(Game.CurLocRand(min_count*count*(1+tonumber(skill_power2("summonner",1)/100)),max_count*count*(1+tonumber(skill_power2("summonner",1)/100)))/Attack.atom_getpar(unit_summon,"hitpoint")))

    kb_tome_v2_spell_spawn(Attack.act_spawn,target, 0, unit_summon, ang_to_enemy,count_summon)

    Attack.act_nodraw(target, true)
    local t = Attack.aseq_time(0) - dmgts
    Attack.act_animate(target, "castbear", dmgts)
    Attack.act_nodraw(target, false, dmgts)
      Attack.log_label("add_blog_summon_") -- работает
      Attack.log_special(count_summon) -- работает

    --Attack.act_aseq( 0, "cast" )

  return true

end

-- ***********************************************
-- * Faery
-- ***********************************************

function special_heal()

  local target = Attack.get_target()
  local count=Attack.act_size(0)

  local heal=tonumber(Attack.get_custom_param("heal"))*count
  Attack.act_aseq( 0, "cure" )
  local dmgts = Attack.aseq_time(0, "x")
  local a = kb_tome_v2_spell_effect(Attack.atom_spawn,target, dmgts, "hll_priest_heal_post")
  local dmgts1 = Attack.aseq_time(a, "x")
        local max_hp = Attack.act_get_par(target,"health")
        local cur_hp = Attack.act_hp(target)
        if heal > max_hp - cur_hp then heal = max_hp - cur_hp end
        kb_tome_v2_spell_cure(Attack.act_cure,target, heal, dmgts)
        Attack.log_label("cure_") -- работает
        Attack.log_special(heal)
  return true
end

function special_presurrect()

  local target = Attack.get_target()
  
  local count=Attack.act_size(0)
  local count_1=Attack.act_size(target)
  local hp_1= Attack.act_hp(target)

  local heal=tonumber(Attack.get_custom_param("heal"))*count*(1+tonumber(skill_power2("resurrection",2)/100))
  
  Attack.act_aseq( 0, "cure" )
  local dmgts = Attack.aseq_time(0, "x")
  local a = kb_tome_v2_spell_effect(Attack.atom_spawn,target, dmgts, "hll_priest_resur_cast")
  local dmgts1 = Attack.aseq_time(a, "x")

--        if max_hp==0 then max_hp=Attack.act_get_par(Attack.cell_get_corpse(target),"health") end

        kb_tome_v2_spell_resurrect(Attack.cell_resurrect,target, heal, dmgts+dmgts1)
  --        if cure>0 and Attack.cell_get_corpse(target)~=nil then res=res+1 end
        Attack.log_label("respawn_") -- работает
    local count_2=Attack.act_size(target)
    local hp_2= Attack.act_hp(target)

      if count_1<count_2 then
        Attack.act_damage_addlog(target,"res_")
        Attack.log_special(count_2-count_1)
		kb_tome_v2_spell_cure(Attack.act_cure,target, -(count_2-count_1), dmgts+dmgts1) -- отрицательное число - только отлет цифр
      elseif count_1>count_2 or (hp_1==0 and count_1==count_2) then
        Attack.act_damage_addlog(target,"res_")
        Attack.log_special(count_2)
      elseif hp_1<hp_2 and hp_1~=0 then --
        Attack.act_damage_addlog(target,"cur_")
        Attack.log_special(hp_2-hp_1)
      end

  return true
end

-- ***********************************************
-- * Dispell
-- ***********************************************

function special_dispell()

  local target = Attack.get_target()
  Attack.act_aseq( 0, "special" )
  local dmgts = Attack.aseq_time(0, "x")

  Attack.act_del_spell(target)
  kb_tome_v2_spell_effect(Attack.atom_spawn,target, dmgts, "magic_dispel")
  return true
end

-- ***********************************************
-- * Battle Mage
-- ***********************************************

function special_battle_mage_attack()

  local duration = Logic.obj_par("special_battle_mage","duration")
  local power = tonumber(Logic.obj_par("special_battle_mage","power"))
  local penalty = tonumber(Logic.obj_par("special_battle_mage","penalty"))
  local shock = Logic.obj_par("special_battle_mage","shock")
  local bon_krit = Logic.obj_par("special_battle_mage","krit")

  local krit = Attack.act_get_par(0, "krit")

    --if target == nil then
    kb_tome_v2_spell_apply(Attack.act_apply_spell_begin, 0, "special_battle_mage", duration, false )
        Attack.act_apply_dmgmin_spell( "magic", 0, power, 0, duration, false)
        Attack.act_apply_dmgmax_spell( "magic", 0, power, 0, duration, false)
        Attack.act_apply_par_spell( "defense", 0, -penalty, 0, duration, false)
        Attack.act_apply_par_spell( "krit", 0, 0, 100, duration, false, 99)
      --Attack.act_apply_par_spell( "disreload", 10, 0, 0, duration, false)
      Attack.act_apply_par_spell( "disspec", 10, 0, 0, duration, false)
    Attack.act_apply_spell_end()
    Attack.act_spell_param(0, "special_battle_mage", "shock", shock)
        Attack.act_aseq( 0, "special" )
    --Attack.resort(0)

        --Attack.atom_spawn(0, 0, "magic_lioncup", Attack.angleto(0))
    --    end
  return true
end

-- ***********************************************
-- * Telekines
-- ***********************************************

function special_telekines()
  local cycle = Attack.get_cycle()
  local target

  Attack.log_label("null")
  if (cycle == 0) then
    Attack.log_label("")
    Attack.val_store("telekines", Attack.get_target())
    if Attack.is_computer_move() then
        local targets = {}
        calccells_telekines( function (i) table.insert(targets,i) end )
        if table.getn(targets) == 0 then return true end
    target = targets[ Game.CurLocRand(1,table.getn(targets)) ]
    cycle = 1
    else
      Attack.next(0)
  end
  end

  if (cycle == 1) then
    local source = Attack.val_restore("telekines")
    if target == nil then target = Attack.get_target() end

    Attack.aseq_rotate(0,source)
    Attack.act_aseq(0,"cast")
    local dmgts = Attack.aseq_time(0, "x")

    local angle = Attack.angleto(target,source)
    kb_tome_v2_spell_effect(Attack.atom_spawn,target, dmgts, "effect_telekines",angle)
    if ((source ~= nil) and (target ~= nil)) then
      Attack.act_move( 1, 3, source, target )
      --common_cell_apply_damage(t2, (movtime0+movtime1)/2)
    end
  end

  return true

end

-- ***********************************************
-- * Прицеливание
-- ***********************************************
function special_aiming_attack()

  local duration = tonumber(Logic.obj_par("special_aiming","duration"))
  local power = tonumber(Logic.obj_par("special_aiming","power"))

--    if target == nil then
    kb_tome_v2_spell_apply(Attack.act_apply_spell_begin, 0, "special_aiming", duration, false )
        Attack.act_apply_par_spell( "attack", 0, power, 0, duration, false)
        Attack.act_apply_dmg_spell( "physical", 0, power, 0, duration, false)
    Attack.act_apply_spell_end()
    Attack.act_aseq( 0, "rare" )
--    end
  return true
end

-- ***********************************************
-- * Эльфийская песня
-- ***********************************************
function special_elf_song_attack()

  local duration = tonumber(Logic.obj_par("special_elf_song","duration"))
  local power = tonumber(Logic.obj_par("special_elf_song","power"))

--    if target == nil then

    Attack.act_aseq(0,"song")
    local dmgts = Attack.aseq_time(0, "x")                   -- x time of attacker

    acnt = Attack.act_count()
    for i=1,acnt-1 do
      if (Attack.act_ally(i)) and (Attack.act_race(i)=="elf") then        -- contains ally
        local a = kb_tome_v2_spell_effect(Attack.atom_spawn,i, dmgts, "effect_elvensong")
        Attack.act_del_spell( i, "special_elf_song" )
        kb_tome_v2_spell_apply(Attack.act_apply_spell_begin, i, "special_elf_song", duration, false )
          Attack.act_apply_par_spell("initiative", power, 0, 0, duration, false)
        Attack.act_apply_spell_end()
       end
    end

--    end
  return true
end

-- ***********************************************
-- * Усыпление фейское
-- ***********************************************

function check_cast_sleep(i, level, nfeatures)

    return Attack.act_enemy(i) and Attack.act_level(i)<=level and not Attack.act_feature(i, nfeatures)

end

function special_cast_sleep()

--  local target = Attack.get_target()
  local duration = tonumber(Attack.get_custom_param("duration"))
  local level = tonumber(Attack.get_custom_param("level"))
  local nfeatures = Attack.get_custom_param("nfeatures")

--      if target == nil then

  Attack.act_aseq( 0, "sleep" )
  local dmgts = Attack.aseq_time(0, "x")                   -- x time of attacker

  local acnt = Attack.act_count()
  for i=1,acnt-1 do
    if check_cast_sleep(i, level, nfeatures) then
      effect_sleep_attack(i,dmgts,duration)
            if Attack.act_size(i)>1 then
              Attack.log(0.001,"add_blog_sleep_2", "targets", "   "..blog_side_unit(i,0))
            else
              Attack.log(0.001,"add_blog_sleep_1", "target", "   "..blog_side_unit(i,0))
            end
    end
  end

        --Attack.atom_spawn(0, 0, "magic_bondage", Attack.angleto(0))
--      end
  return true
end

-- ***********************************************
-- * Giant Quake
-- ***********************************************

function special_giant_quake()

--  local target = Attack.get_target()
  --local dmg_min,dmg_max = text_range_dec(Attack.get_custom_param("damage"))
  --local power=tonumber(Attack.get_custom_param("power"))

  Attack.act_aseq( 0, "special" )
  local dmgts = Attack.aseq_time(0, "x")
  local dmg_min,dmg_max = text_range_dec(Attack.get_custom_param("damage"))
  local k=tonumber(Attack.get_custom_param("k"))
  local typedmg=Attack.get_custom_param("typedmg")

  local acnt = Attack.act_count()
  for i=1,acnt-1 do
    if Attack.act_enemy(i) and Attack.act_mt(i)==0 and Attack.act_applicable(i) then
      local dist = Attack.cell_dist(0,i)-1
      Attack.atk_set_damage(typedmg,dmg_min*(1-k*dist/100),dmg_max*(1-k*dist/100))
      common_cell_apply_damage(i, dmgts)
    end
    if Attack.act_enemy(i) and Attack.act_mt(i)==2 and Attack.act_applicable(i) then
      Attack.act_aseq( i, "takeoff" )
      Attack.act_aseq( i, "descent" )
    end
  end

  --      if target == nil then

  return true
end

-- ***********************************************
-- * Poison Cloud
-- ***********************************************

function special_poison_cloud()

  Attack.act_aseq( 0, "special" )
  dmgts = Attack.aseq_time(0, "x")
  --Attack.atom_spawn(0, dmgts, "hll_shaman_post")
  local spoison=tonumber(Attack.get_custom_param("spoison"))

  local acnt = Attack.act_count()
  for i=1,acnt-1 do
    if (Attack.act_enemy(i) or Attack.act_ally(i)) and Attack.cell_dist(0,i)==1 then      -- contains enemy and level
      if Attack.act_applicable(i) then      -- can receive this attack
         local rnd=Game.CurLocRand(1,100)
         common_cell_apply_damage(i,dmgts)
         if rnd<=spoison then
            effect_poison_attack(i,dmgts,3,0)
         end
      end
    end
  end

  return true
end


function spell_spawn_atom()

  kb_tome_v2_spell_effect(Attack.atom_spawn,atom_spawn_target, 0, atom_spawn_name)
  return true

end

-- ***********************************************
-- * Дрессировка
-- ***********************************************

function special_beast_training()
    local level = tonumber(Attack.get_custom_param("level"))
    local duration = tonumber(Attack.get_custom_param("duration"))
    local target = Attack.get_target()

    Attack.aseq_rotate(0,target)
    Attack.act_aseq( 0, "cast" )
    dmgts = Attack.aseq_time(0, "x")

    effect_charm_attack(target,dmgts ,duration,"effect_beast_training")


  return true
end

-- ***********************************************
-- * Summon Undead
-- ***********************************************

function special_animate_dead()

    local target = Attack.cell_get_corpse(Attack.get_target())

    Attack.aseq_rotate(0,target)
    Attack.act_aseq( 0, "cast" )
    local dmgts = Attack.aseq_time(0, "x")

    local k = Game.CurLocRand(text_range_dec(Attack.get_custom_param("k"))) --коэф.
    local p = necro_get_possible(Attack.get_target(), "leadership", Attack.act_leadership(0) * Attack.act_size(0) * k / 100)
    local unit_animate, animate_real, animate_count, enemy = unpack(p[Game.Random(1,table.getn(p))])

    local bel = 0
    if enemy then --священников и паладинов - в исходных

        local necro_side=Attack.act_belligerent(0)
        -- воскрешенные священники и паладины против некромантов
        if necro_side == 1 or necro_side == 2 then bel = 4 else bel = 2 end

    end

    --if nearest_enemy ~= nil then ang_to_enemy = Attack.angleto(target, nearest_enemy) end

--    local cast_bear=0
      animate_dead(Attack.get_target(), target, Attack.aseq_time(0, "x"), bel, unit_animate, animate_real)

    --Attack.act_aseq(target, "respawn")
--  add_blog_necro_1=^blog_td0^[name] совершает темный ритуал и павшие воины ([target]) поднимаются в виде нежити. [targeta]: [g][special][/c] восстает из праха по воле колдуна.
      if animate_real>1 then
        Attack.log("add_blog_necro_2","name",blog_side_unit(0,1),"target",blog_side_unit(target,0),"targeta",blog_side_unit(Attack.get_target(),0),"special",animate_real)
      else
Attack.log("add_blog_necro_1","name",blog_side_unit(0,1),"target",blog_side_unit(target,0),"targeta",blog_side_unit(Attack.get_target(),0),"special",animate_real)
      end

  return true

end


--special_demoness_charm
-- ***********************************************
-- * Соблазнение
-- ***********************************************

function special_demoness_charm()

  local target = Attack.get_target()

    Attack.aseq_rotate(0,target)
    Attack.act_aseq( 0, "special" )
    local dmgts = Attack.aseq_time(0, "x")

    local k=text_range_dec(Attack.get_custom_param("k"))  --коэф.
    local duration=tonumber(Attack.get_custom_param("duration"))  --коэф.

    local demon_count=Attack.act_size(0)  -- сколько магов
    local demon_name=Attack.act_name(0)
    --лидерство магов и цели
    local demon_lead=Attack.atom_getpar(demon_name,"leadership")
    local target_lead=Attack.act_leadership(target)
    local target_count=Attack.act_size(target)
    -- сколько можно соблазнить по лидерству
    if demon_lead*demon_count*k/100>target_lead*target_count and Attack.act_level(target)<5 and effect_charm_attack(target,dmgts ,duration) then
      Attack.log_label("charm_")
    else
      if Attack.cell_dist(0,target)==1 then
        Attack.act_aseq( 0, "attack" )
      else
        Attack.act_aseq( 0, "longattack" )
      end
      local dmgts1 = Attack.aseq_time(0, "x")

      --local dmg_min,dmg_max = text_range_dec(Attack.get_custom_param("damage"))
      --local typedmg=Attack.get_custom_param("typedmg")
      --Attack.atk_set_damage(typedmg,dmg_min,dmg_max)

      common_cell_apply_damage(target, dmgts1)
      Attack.log_label("")
    end

    return true

end


-- ******************************************************* --
-- * Дистанционный удар (у демонессы, разбойника и змей) * --
-- ******************************************************* --

function special_long_hit()

  local target = Attack.get_target()
  Attack.aseq_rotate(0, target)
  Attack.act_aseq(0, "longattack")

  common_cell_apply_damage(target, Attack.aseq_time(0, "x"))
  local damage,dead=Attack.act_damage_results(target)
  if damage~=nil then
    if damage>0 then
      local sburn=tonumber(Attack.get_custom_param("sburn"))
      if sburn~=nil then
        local rnd=Game.CurLocRand(1,100)
        if rnd<=sburn then
          effect_burn_attack(target,Attack.aseq_time(0, "x"),3,nil,0)
        end
      end
      local spoison=tonumber(Attack.get_custom_param("spoison"))
      if spoison~=nil then
        local rnd=Game.CurLocRand(1,100)
        if rnd<=spoison then
          effect_poison_attack(target,Attack.aseq_time(0, "x"),3,nil,0)
        end
      end
      local sstun=tonumber(Attack.get_custom_param("sstun"))
      if sstun~=nil then
        local rnd=Game.CurLocRand(1,100)
        if rnd<=sstun and Attack.act_level(target)<5 then
          effect_stun_attack(target,Attack.aseq_time(0, "x"),1)
        end
      end
    end
  end
  return true
end

-- ******************************************************* --
-- * Закопаться * --
-- ******************************************************* --

function special_rooted()

  --Attack.aseq_rotate(0, target)
  Attack.act_aseq(0, "rare")
  local name=Attack.act_name(0)
  local base_hp = Attack.atom_getpar(name,"hitpoint")
  local change_hp= tonumber(Attack.get_custom_param("HP"))
  local cur_hp=Attack.act_hp(0)
  local duration=tonumber(Attack.get_custom_param("duration"))  --коэф.

    kb_tome_v2_spell_apply(Attack.act_apply_spell_begin, 0, "special_rooted", duration, false )
      Attack.act_apply_par_spell( "health", 0, change_hp, 0, duration, false)
      Attack.act_apply_par_spell( "dismove", 1, 0, 0, duration, false)
      Attack.act_hp(0,cur_hp+base_hp*change_hp/100) -- прибавить к текущему скока надо
    Attack.act_apply_spell_end()

  return true

end

-- ******************************************************* --
-- * Выкопаться * --
-- ******************************************************* --

function special_digout()

  --Attack.aseq_rotate(0, target)
  Attack.act_del_spell(0,"special_rooted")

  local cur_hp=Attack.act_hp(0)
  local name=Attack.act_name(0)
  local base_hp = Attack.atom_getpar(name,"hitpoint")
  local change_hp= tonumber(Attack.get_custom_param("HP"))

  if cur_hp>base_hp then Attack.act_hp(0,cur_hp-base_hp) end

  Attack.act_charge(0,1)

  return true

end


-- ******************************************************* --
-- * Жадность
-- ******************************************************* --

function special_greediness()

  local target = Attack.get_target()

      Attack.act_aseq(0, "telein")
      kb_tome_v2_spell_effect(Attack.atom_spawn,0, 0, "hll_telein" )

      local t = Attack.aseq_time(0)

      Attack.act_aseq(0, "teleout" )
      kb_tome_v2_spell_effect(Attack.atom_spawn,target, t, "hll_teleout" )

    local box
    for d=0,5 do
      box = Attack.cell_adjacent(target, d)
      if Attack.cell_is_box( box ) then break end --нашли ящЕг
    end

      kb_tome_v2_spell_effect(Attack.act_teleport,0, target, t, Attack.angleto(target,box))
      Attack.act_ap(0, 1);
      if cell_trap(target) then --[[Attack.act_skipmove(0, 1)]] Attack.act_attach_modificator(0, "skipmove" , "sm_trap_greed", 1, 0, 0, 1) end

  return true

end

-- ******************************************************* --
-- * Мародерство* --
-- ******************************************************* --

function special_looter()

  local target = Attack.cell_get_corpse(0)
  --Attack.aseq_rotate(0, target)

  if target~=nil then
    Attack.act_aseq(0,"special")
    local dmgts = Attack.aseq_time(0, "x")                   -- x time of attacker


    Attack.loot_it(dmgts)
    Attack.act_fadeout(target,0,dmgts)
    Attack.cell_remove_last_corpse(target,dmgts+.01)

    return true
  else

--      Game.InvokeMsgBox("warning","<label=warning_loot>")
    return false
  end

end

-- ******************************************************* --
-- * Вопль привидения * --
-- ******************************************************* --

function check_ghost_cry(i, dist)

  return not Attack.act_equal(0,i) and (Attack.cell_dist(0,i)<=dist) and Attack.act_level(i)<4 and not Attack.act_pawn(i)

end

function special_ghost_cry()

  --local target=Attack.get_target()
  --Attack.atom_spawn(0, 0, "hll_post_archmage_lighting")
  local dmg_min,dmg_max = text_range_dec(Attack.get_custom_param("damage"))
  local typedmg=Attack.get_custom_param("typedmg")
  local dist=tonumber(Attack.get_custom_param("dist"))
  Attack.act_aseq(0,"special")
  local dmgts = Attack.aseq_time(0, "x")                   -- x time of attacker

  local busy_cells = {}

  for i=1,Attack.act_count()-1 do

    --local i = Attack.cell_get(c)
    if check_ghost_cry(i,dist) and (Attack.act_enemy(i) or Attack.act_ally(i)) and Attack.act_applicable(i) then      -- берем цель
      -- ищем для цели максимально удаленную от привидения клетку
      local max_dist=Attack.cell_dist(0,i) -- задаем расстояние минимум
      --Attack.atom_spawn(i, 2, "magic_haste")
      local cell=nil
      for j=0,5 do -- перебираем все направления для цели
        local trg=Attack.cell_adjacent(i,j)
        local dist=Attack.cell_dist(0,trg) -- определяем расстояние до привидения из клетки в этом направлении
        if dist>max_dist and Attack.cell_present(trg) and Attack.cell_is_empty(trg)
          and Attack.cell_is_pass(trg) and not busy_cells[Attack.cell_id(trg)] then -- если оно дальше предыдущего найденного, при этом клетка есть, свободна и проходима, то имеем ее в виду
          --Attack.atom_spawn(trg, 4, "magic_slow")
          max_dist=dist
          cell=trg
          busy_cells[Attack.cell_id(trg)]=true
        end
      end

    local time1,time2=1,2
      -- если была найдена удаленная свободная, то юнит сдвигаем:
      if cell~=nil and Attack.act_get_par(i, "dismove") == 0 then
        Attack.act_move(1,2,i,cell)
        time1,time2=2,3
      end

    local d = Attack.cell_dist(0,i)

    if not Attack.act_feature(i,"mind_immunitet,undead") and Attack.act_enemy(i) then
      Attack.atk_set_damage(typedmg,dmg_min/d,dmg_max/d) --*Attack.act_size(0
      common_cell_apply_damage(i, time1 --[[+ time2]])
    end
    end
  end

  return true

end

-- ***********************************************
-- * Green Dragon Rail
-- ***********************************************

function special_dragon_rail()
  --  local count=Attack.act_size(0)      -- количество драконов
    --local dmg_min,dmg_max = text_range_dec(Attack.get_custom_param("damage"))
    --local typedmg=Attack.get_custom_param("typedmg")
    --Attack.atk_set_damage(typedmg,dmg_min,dmg_max)
    local sburn=tonumber(Attack.get_custom_param("sburn"))

    local target = Attack.get_target()
    local angle=Attack.angleto(0,target)
    local dir=Game.Ang2Dir(angle)
    target = Attack.cell_adjacent(0, dir)

    Attack.aseq_rotate(0, target)
    Attack.act_aseq(0, "cast")

    local cell_count=Attack.trace (target, dir)
    local c1=Attack.cell_adjacent(0,dir)
    local c2=Attack.cell_adjacent(c1,dir)
    local c3=Attack.cell_adjacent(c2,dir)
    local c4=Attack.cell_adjacent(c3,dir)

    local d = math.floor(cell_count * 0.7)
    if d > 3 then
      kb_tome_v2_spell_effect(Attack.atom_spawn,c4, Attack.aseq_time(0, "z"), string.format("flame%02ihx",d),angle)
    end
    local dmgts, dt = Attack.aseq_time(0, "x"), Attack.aseq_time("reddragon", "cast", "y")
    for i=0,cell_count-1 do
        local cell_found=Attack.trace(i)
        if Attack.cell_present(cell_found) then
            if --[[(Attack.act_enemy(cell_found) or Attack.act_ally(cell_found))]]Attack.get_caa(cell_found)~=nil and Attack.act_applicable(cell_found) then
                local burn_rnd=Game.CurLocRand(1,100)
                common_cell_apply_damage(cell_found,dmgts)
                if burn_rnd<=sburn then
                    effect_burn_attack(cell_found,dmgts,3,nil,0)
                end
            end
        end
        dmgts = dmgts + dt
    end

  return true
end

function special_reddragon_rail_highlight()

    local target = Attack.get_target()
    local dir = Game.Ang2Dir(Attack.angleto(0,target))
    target = Attack.cell_adjacent(0, dir)

    local cell_count=Attack.trace(target, dir)
    for i=0,cell_count-1 do
        local cell_found=Attack.trace(i)
        if Attack.cell_present(cell_found) then
            if (Attack.act_enemy(cell_found) or Attack.act_ally(cell_found)) and Attack.act_applicable(cell_found) then
                Attack.cell_select(cell_found, "avenemy")
            else
                Attack.cell_select(cell_found, "destination")
            end
        end
    end

    return true

end

function special_reddragon_rail_calccells()

    for dir=0,5 do
        local c = Attack.cell_adjacent(0, dir)
        local cell_count=Attack.trace(c, dir)
        for i=0,cell_count-1 do
            local cell_found=Attack.trace(i)
            if Attack.cell_present(cell_found) then
                Attack.marktarget(cell_found)
            end
        end
    end

    return true

end


-- ******************************************************* --
-- * Источник маны
-- ******************************************************* --

function calccells_gain_mana()
    for j=0,5 do
        local t=Attack.cell_adjacent(0,j)
        if t~=nil and Attack.cell_present(t) and Attack.act_enemy(t) and Attack.act_applicable(t) then
	        Attack.multiselect(0)
	        break
		end
    end
    return true
end

function cur_hero_item_count(name, val)

	local func
	if Attack.act_belligerent()==1 then func = Logic.hero_lu_item
	else func = Logic.enemy_lu_item end

    if val == nil then return func(name,"count")
    else return func(name,"count",val) end

end

function special_gain_mana()

  Attack.act_aseq( 0, "mana" )
  local count=Attack.act_size(0)      -- количество драконов
    local mana_k = tonumber(Attack.get_custom_param("mana_k"))
    local mana, damages = 0, 0

    for j=0,5 do
        local t=Attack.cell_adjacent(0,j)
        if t~=nil and Attack.cell_present(t) and Attack.act_enemy(t) and Attack.act_applicable(t) then
            common_cell_apply_damage(t, Attack.aseq_time(0, "x"))
	  		local damage = Attack.act_damage_results(t)
	  		mana = mana + math.min(Attack.act_totalhp(t),damage)
	  		damages = damages + 1
	  	end
	end

	mana = math.floor(mana/mana_k)

    Attack.log_label("")
	local curmana = cur_hero_item_count("mana")
	if curmana ~= nil then
	    cur_hero_item_count("mana",curmana+mana)
	    if damages > 1 then
	    	Attack.log_label("add_blog_mana_") -- работает
		else
	    	Attack.log_label("add_blog_mana1_") -- работает
		end
	end
    Attack.log_special(mana) -- работает


    return true
end

-- ******************************************************* --
-- * Кровожадность
-- ******************************************************* --

function special_blood()

  local target = Attack.get_target()

  Attack.aseq_rotate(0,target)
  Attack.act_aseq( 0, "cast" )
  local dmgts = Attack.aseq_time(0, "x")

  if target~=nil  then
    local a = kb_tome_v2_spell_effect(Attack.atom_spawn,target,dmgts,"blood_rune",0)
    Attack.act_aseq(a, "appear" )
    Attack.aseq_timeshift(a,dmgts)
  end
  return true
end

-- ***********************************************
-- * Stun
-- ***********************************************

function special_cyclop_push()

  local target = Attack.get_target()

  -- разворачиваем лицом

  Attack.aseq_rotate( 0,target)

  -- толкаем
  Attack.act_aseq( 0, "push" )
  local dmgts = Attack.aseq_time(0, "x") --+ Attack.aseq_time(0,"","x")atomtag, animation, key

  local dir=Game.Ang2Dir(Attack.angleto(0,target))
  local cell=Attack.cell_adjacent(target,dir)

  if Attack.cell_present(cell) and Attack.cell_is_empty(cell) and Attack.cell_is_pass(cell) and Attack.act_get_par(target, "dismove") == 0 then
    Attack.act_move(dmgts, dmgts+1, target, cell)
  end

  common_cell_apply_damage(target,dmgts)

  return true
end

-- ***********************************************
-- * Захват цели
-- ***********************************************

function special_capture_target()

  local target = Attack.get_target()

  -- разворачиваем лицом

  --Attack.aseq_rotate(target,0)
  Attack.aseq_rotate(0,target)

  local dmgtsR = Attack.aseq_time(0)

  -- толкаем
  Attack.act_aseq( 0, "special" )
  local dmgts1 = Attack.aseq_time(0, "x") --+ Attack.aseq_time(0,"","x")atomtag, animation, key
  local dmgts2 = Attack.aseq_time(0, "y") --+ Attack.aseq_time(0,"","x")atomtag, animation, key
  local dmgtsD = Attack.aseq_time(0, "z") --+ Attack.aseq_time(0,"","x")atomtag, animation, key

  local dir=Game.Ang2Dir(Attack.angleto(target,0))
  local cell=Attack.cell_adjacent(target,dir)
  --local pp=0

  --if Attack.cell_present(cell) and Attack.cell_is_empty(cell) and Attack.cell_is_pass(cell) then
    Attack.act_move(dmgts1,dmgts2,target,cell)
  --  pp=dmgts+0.4
  --end

  common_cell_apply_damage(target,dmgtsD)

  return true
end

-- ***********************************************
-- * plague
-- ***********************************************
function special_plague()

  local level = tonumber(Attack.get_custom_param("level"))
  local var = tonumber(Attack.get_custom_param("plague"))
  --calccells_all_enemy_around()
  Attack.act_aseq(0,"cast")
  local dmgts = Attack.aseq_time(0, "x")

  for c=0,Attack.cell_count()-1 do
    local i = Attack.cell_get(c)

    if Attack.act_applicable(i) and (Attack.act_enemy(i) or Attack.act_ally(i)) then                  -- can receive this attack
      local rnd=Game.CurLocRand(1,100)
      if rnd<=var then
        spell_plague_attack(i,level,dmgts)
      end
    end

  end

  return true
end

-- ***********************************************
-- * Griffin split
-- ***********************************************
function special_griffin_split()

  local target = Attack.get_target()

  local halfSize = Attack.act_size(0)/2.
  Attack.act_size( 0, math.ceil(halfSize) )
  local newTroopSize = math.floor(halfSize)
  Attack.act_initsize( 0, Attack.act_initsize(0) - newTroopSize )

  Attack.aseq_rotate(0, target)
  Attack.act_aseq(0, "special")

  kb_tome_v2_spell_spawn(Attack.act_spawn,target, 0, "griffin", Attack.angleto(0,target), newTroopSize, Attack.act_slot(0))

  -- запрещаем деление этого и клонированного отряда
  Attack.val_store(0, "clone", 1)
  Attack.act_enable_attack(0, "split", false)
  Attack.val_store(target, "clone", 1)
  Attack.act_enable_attack(target, "split", false)

  Attack.act_nodraw(target, true)
  local t = Attack.aseq_time(0) - .3
  Attack.act_animate(target, "descent", t)
  Attack.act_nodraw(target, false, t)
  Attack.log_label("add_blog_split_")

  Attack.resort( target ) -- даем походить новому отряду в этом раунде

  return true

end

function griffin_check_split()

    if Attack.val_restore(0, "clone") ~= 1 then -- это не клон
        if Attack.act_size(0) > 1 and Attack.act_belligerent(0)==Attack.act_belligerent(0,nil) then
            Attack.act_enable_attack(0, "split", true)
        else
            Attack.act_enable_attack(0, "split", false)
        end
    end
    return true

end

-- ***********************************************
-- * Ent Reload
-- ***********************************************
function special_reload()

  local count = tonumber(Attack.get_custom_param("count"))
  Attack.act_aseq(0, "special")
  Attack.act_charge(0,count)

  return true

end

-- ***********************************************
-- * Gibe
-- ***********************************************
function special_gibe()

  local target = Attack.get_target()
  Attack.aseq_rotate(0, target)
  Attack.act_aseq(0, "special")
  local dmgts = Attack.aseq_time(0, "x")                   -- x time of attacker

  Attack.val_store(target,"gibe_target",Attack.cell_id(Attack.get_cell(0)))
  Attack.act_attach_modificator(target,"initiative","temp_i",100,0,0,1,false,100,true)
  Attack.act_attach_modificator(target,"autofight","temp_a",1,0,0,1,false,100,true)
    kb_tome_v2_spell_effect(Attack.atom_spawn,target, dmgts, "effect_bullhead",0,true)
      Attack.log_label("add_blog_gibe_") -- работает
  Attack.act_again(target, true)
  Attack.resort()
  return true

end

-- ***********************************************
-- * Fire Power
-- ***********************************************
function special_blackdragon_firepower()

  local path = Attack.calc_path(0, Attack.get_target())
  if path == nil then return false end
  local sburn=tonumber(Attack.get_custom_param("sburn"))
  local burn_rnd
  Attack.act_no_cell_update(0)
    Attack.aseq_rotate(0, path[2].cell)
    Attack.aseq_start(0, "fire_takeoff", "fire_flight")

  local i, dir = 2, path[1].dir

  while i < table.getn(path) do

    local ndir = path[i].dir

    if ndir == dir then
      if i+2 < table.getn(path) and path[i+1].dir == dir and path[i+2].dir == dir then
        Attack.aseq_waft(0, "fire_flight", "fire_waft")
          common_cell_apply_damage(path[i].cell, Attack.aseq_time(0, "v"))
          burn_rnd=Game.CurLocRand(1,100)
          if burn_rnd<=sburn then
            effect_burn_attack(path[i].cell, Attack.aseq_time(0, "v"),3,nil,0)
          end
          common_cell_apply_damage(path[i+1].cell, Attack.aseq_time(0, "w"))
          burn_rnd=Game.CurLocRand(1,100)
          if burn_rnd<=sburn then
            effect_burn_attack(path[i+1].cell, Attack.aseq_time(0, "w"),3,nil,0)
          end
        i = i + 2
      else
        Attack.aseq_move(0, "fire_flight")
      end
    else
      if wrap(ndir - dir, -3, 3) == 1 then
        Attack.aseq_move(0, "fire_flight", "fire_rdivert", 1)
      else
        Attack.aseq_move(0, "fire_flight", "fire_ldivert", -1)
      end

      dir = ndir
    end

        common_cell_apply_damage(path[i].cell, Attack.aseq_time(0, "x"))
        burn_rnd=Game.CurLocRand(1,100)
        if burn_rnd<=sburn then
          effect_burn_attack(path[i].cell, Attack.aseq_time(0, "x"),3,nil,0)
        end
    i = i + 1

  end

  Attack.act_aseq(0, "fire_descent", false, true)
  Attack.atk_min_time(Attack.aseq_time(0) + .5)

  return true

end

function special_blackdragon_firepower_highlight(target)

  local path = Attack.calc_path(0, target)
  if path ~= nil then
    for i=2,table.getn(path)-1 do
      local c = path[i].cell
      if (Attack.act_enemy(c) or Attack.act_ally(c)) and Attack.act_takesdmg(c) then
        Attack.cell_select(c, "avenemy")
      else
        Attack.cell_select(c, "path")
      end
    end
    Attack.cell_select(path[table.getn(path)].cell, "destination")
  end
  return true

end


function special_spell()
-- итого умеем:
-- атакующие: +огненная стрела, +молния, +масляный туман, +магический топор, +ядовитый череп, +призрачный меч
-- баффы: +замедление, +злой рок, +слабость, +беззащитность,
-- под вопросом: +гипноз, +испуг, +карлик, +овца, +ослепление
-- не из книги: +сон, 

    Attack.act_aseq(0,"cast")
    local dmgts = Attack.aseq_time(0, "x")

  local target = Attack.get_target()
  local num=string.gsub(Attack.act_name(0),"evilbook","")
  local level = tonumber(num)

  local spells1 = {spell_magic_axe_attack, spell_fire_arrow_attack,  spell_smile_skull_attack}
  local spells2 = {spell_lightning_attack, spell_magic_axe_attack, spell_smile_skull_attack, spell_ghost_sword_attack}
  local spells3 = {spell_lightning_attack, spell_lightning_attack, spell_magic_axe_attack, spell_ghost_sword_attack, spell_smile_skull_attack,}

  local tmp_spells = {}

  -- исключаем неатакующие заклинания из списка для боссов и паунов
  if not Attack.act_feature(target,"pawn") and not Attack.act_feature(target,"boss") then

  if not Attack.act_feature(target,"plant") and not Attack.act_feature(target,"golem") and not Attack.act_feature(target,"undead") then
    if level>1 then table.insert(tmp_spells, spell_weakness_attack) end
    --if level>1 then table.insert(tmp_spells, effect_curse_attack) end
  end
  if not Attack.act_feature(target,"pawn") and not Attack.act_feature(target,"boss")  then
    if level<3 then table.insert(tmp_spells, spell_slow_attack) end
    --if level>1 then table.insert(tmp_spells, effect_curse_attack) end
  end

    if Attack.act_level(target)>2 and Attack.act_get_par(target,"defense")>5 then   table.insert(tmp_spells, spell_defenseless_attack) end

  if Attack.act_level(target)<=(level+1) then
    if level>2 then table.insert(tmp_spells, spell_ram_attack) end
    if level>1 then table.insert(tmp_spells, spell_pygmy_attack) end
    if level>1 then table.insert(tmp_spells, spell_crue_fate_attack) end
    if not Attack.act_feature(target,"mind_immunitet") and not Attack.act_feature(target,"undead") then
      if level>2 then table.insert(tmp_spells, spell_hypnosis_attack) end
      if level>1 and level<=Attack.act_level(0) then table.insert(tmp_spells, spell_scare_attack) end
      if level>2 then table.insert(tmp_spells, effect_sleep_attack) end
    end
    if not Attack.act_feature(target,"eyeless") then
      if level>2 then table.insert(tmp_spells, spell_blind_attack) end
    end
  end
  end

    if level==1 then
        for i=1,table.getn(spells1) do
            table.insert(tmp_spells,spells1[i])
        end
    end
    if level==2 then
        for i=1,table.getn(spells2) do
            table.insert(tmp_spells,spells2[i])
        end
    end
    if level==3 then
        for i=1,table.getn(spells3) do
            table.insert(tmp_spells,spells3[i])
        end
    end

  cast=Game.CurLocRand(1,table.getn(tmp_spells))
  if tmp_spells[cast]~=effect_curse_attack and tmp_spells[cast]~=effect_sleep_attack then
    tmp_spells[cast](level,dmgts)
  else
    tmp_spells[cast](target,dmgts,level)
  end

    local spell_count = Attack.val_restore(0,"spell_count")
    if spell_count~=nil then
        spell_count=tonumber(spell_count)
        if spell_count>1 then
            Attack.val_store(0,"spell_count",spell_count-1)
        end
        if spell_count==1 then
            Attack.act_enable_attack(0,"gulp")
        Attack.act_charge(0,1,"gulp")
        Attack.val_store(0,"spell_count",0)
    end
  end
  if spell_count==nil then
    Attack.act_enable_attack(0,"gulp")
  end

  Attack.log_label('')

  return true

end

-- ***********************************************
-- * Dominator
-- ***********************************************
function special_dominator()

  local cycle = Attack.get_cycle()

  if cycle == 0 and not Attack.is_computer_move() then
    Attack.val_store("dominator_control", Attack.get_target())
    Attack.next(0)
    return true
  end

  local source
  if Attack.is_computer_move() then
    source = Attack.get_target()
  else
    source = Attack.val_restore("dominator_control")
    local target = Attack.get_target()
    Attack.val_store(source,"gibe_target",Attack.cell_id(Attack.get_cell(target)))
  end

    Attack.aseq_rotate(0, source)
    Attack.act_aseq(0, "special")
    local dmgts = Attack.aseq_time(0, "x")                   -- x time of attacker
    Attack.act_del_spell(source,"effect_charm")
    Attack.act_del_spell(source,"effect_sleep")

    if Attack.act_enemy(source) then
        effect_charm_attack(source,dmgts,1,"magic_hypnosis")
    else
        kb_tome_v2_spell_effect(Attack.atom_spawn,source, dmgts, "magic_hypnosis",Attack.angleto(source))
    end

    --Attack.act_again(source)
    Attack.act_attach_modificator(source,"initiative","temp_i",100,0,0,1,false,100,true)
    Attack.act_attach_modificator(source,"autofight","temp_a",1,0,0,1,false,100,true)
    Attack.act_again(source, true)
    Attack.resort()
		Attack.log_label("null")
    --      Attack.log_label("add_blog_gibe_") -- работает

  return true

end

function special_gulp()

  local target = Attack.get_target()

    Attack.aseq_rotate(0, target, "special")
  local dmgts = Attack.aseq_time(0, "x")                   -- x time of attacke
  Attack.act_nodraw(target, true, dmgts); -- скрываем юнит, когда книга его проглотила
  --Attack.act_kill(target)
  Attack.act_charge(0,2,"attack_spell")
    Attack.val_store(0, "spell_count", 2)
    Attack.act_enable_attack(0,"gulp",false)
    Attack.act_remove(target,dmgts)

  return true

end

-- ***********************************************
-- * Run
-- ***********************************************
function special_run()

    Attack.act_ap(0, Attack.act_ap(0) + tonumber(Attack.get_custom_param("ap")))
    kb_tome_v2_spell_effect(Attack.atom_spawn,0, 0, "effect_run", 0)
	return true

end

-- TOME_SPELLS_BEGIN
local function tome_spell_level()
    return math.max(1, math.min(3, tonumber((Obj.spell_level())) or 1))
end

local function tome_spell_power(id, summon)
    local power = 1
    if kb_tome_spell_power then power = power * math.max(0.1, 1 + kb_tome_spell_power(id, summon) / 100) end
    return power
end

local function tome_summon(id, units, guaranteed)
    local target = Attack.get_target()
    if target == nil or not Attack.cell_is_empty(target) or not Attack.cell_is_pass(target) then return false end
    local fraction = (tome_spell_level() + 1) / 10
    guaranteed = guaranteed or 0
    local count = 0
    local name = units[1]
    do
        local leadership = tonumber((Logic.hero_lu_item("leadership", "count"))) or 0
        local budget = math.floor(leadership * fraction * tome_spell_power(id, true) + 0.000001)
        local allowed = {}
        for index = 1, table.getn(units) do
            local requirement = tonumber((Attack.atom_getpar(units[index], "leadership")))
            if requirement and requirement > 0 and (guaranteed > 0 or requirement <= budget) then
                table.insert(allowed, { name = units[index], count = guaranteed + math.floor(budget / requirement) })
            end
        end
        if table.getn(allowed) == 0 then return false end
        local choice = allowed[Game.CurLocRand(1, table.getn(allowed))]
        name, count = choice.name, choice.count
    end

    local angle = ang_to_nearest_enemy(target, Attack.act_enemy)
    if angle then kb_tome_v2_spell_spawn(Attack.act_spawn,target, 0, name, angle, count)
    else kb_tome_v2_spell_spawn(Attack.act_spawn,target, 0, name, count) end

    if string.sub(name, 1, 13) == "kbtome_spirit" then
        Attack.act_aseq(target, "appear")
    else
        local effect = kb_tome_v2_spell_effect(Attack.atom_spawn,target, 0, "magic_animal_call", Attack.angleto(target))
        Attack.act_nodraw(target, true)
        Attack.act_nodraw(target, false, Attack.aseq_time(effect, "x"))
    end
    Attack.resort(target)
    return true
end

function kbtome_light_spirit() return tome_summon("spell_kbtome_light_spirit", {"kbtome_spirit_light"}, 1) end
function kbtome_storm_spirit() return tome_summon("spell_kbtome_storm_spirit", {"kbtome_spirit_storm"}, 1) end
function kbtome_snow_spirit() return tome_summon("spell_kbtome_snow_spirit", {"kbtome_spirit_snow"}, 1) end
function kbtome_copper_golem() return tome_summon("spell_kbtome_copper_golem", {"kbtome_copper_golem"}, 1) end
function kbtome_root_servant() return tome_summon("spell_kbtome_root_servant", {"kingthorn", "thorn", "thorn_warrior", "ent", "ent2", "satyr"}) end
function kbtome_skeleton() return tome_summon("spell_kbtome_skeleton", {"skeleton", "archer"}) end
function kbtome_fanatic() return tome_summon("spell_kbtome_fanatic", {"priest"}) end

local function tome_enemy(target)
    return target ~= nil and Attack.act_enemy(target) and not Attack.act_ally(target)
        and Attack.act_applicable(target) and Attack.act_takesdmg(target)
        and not Attack.act_feature(target, "magic_immunitet")
end

function kbtome_flash()
    local target = Attack.get_target()
    if not tome_enemy(target) then return false end
    local level = tome_spell_level()
    -- This is the actual configured cast, where the native power API is valid.
    -- Native power already includes intellect, Destroyer and item scaling.
    -- Tome damage rules are applied once by the shared native damage adapter.
    local minimum, maximum = pwr_lightning(level)
    minimum = math.max(1, math.floor(minimum * 0.55))
    maximum = math.max(minimum, math.floor(maximum * 0.55))
    local damage = Game.CurLocRand(minimum, maximum)
    local seen = {}
    local effect = kb_tome_v2_spell_effect(Attack.atom_spawn,target, 0, "magic_lightning")
    local hit = Attack.aseq_time(effect, "x")
    local interval = Attack.aseq_time("magic_lightning", "z")
    for jump = 1, 3 do
        local cell = Attack.get_cell(target)
        seen[Attack.cell_id(cell)] = true
        Attack.atk_set_damage("magic", damage)
        common_cell_apply_damage(target, hit)
        local chance = 10
        if kb_tome_status_chance then chance = kb_tome_status_chance("shock", chance) end
        if Game.CurLocRand(1, 100) <= chance then effect_shock_attack(target, hit + 1) end
        if jump == 3 then break end

        local nearest, distance = nil, 7.3
        for actor = 1, Attack.act_count() - 1 do
            if tome_enemy(actor) and not seen[Attack.cell_id(Attack.get_cell(actor))] then
                local candidate_distance = Attack.cell_mdist(cell, actor)
                if candidate_distance < distance then nearest, distance = actor, candidate_distance end
            end
        end
        if not nearest then break end
        local step = math.min(4, math.max(1, math.floor(distance / 1.8 + 0.5)))
        local bolt = kb_tome_v2_spell_effect(Attack.atom_spawn,cell, hit + interval, "lightning_bolt" .. step .. "hx", Attack.angleto(cell, nearest))
        hit = hit + interval + Attack.aseq_time(bolt, "x")
        damage = math.max(1, math.floor(damage / 2))
        target = nearest
    end
    return true
end

function kbtome_rock_burst()
    local target = Attack.get_target()
    if not tome_enemy(target) then return false end
    local level = tome_spell_level()
    local minimum, maximum = pwr_rockfall(level)
    minimum = math.max(1, math.floor(minimum * 0.55))
    maximum = math.max(minimum, math.floor(maximum * 0.55))
    local rock = kb_tome_v2_spell_effect(Attack.atom_spawn,target, 0, "therock_droprocks")
    Attack.act_aseq(rock, "idle")
    Attack.atk_set_damage("physical", minimum, maximum)
    kb_tome_v2_spell_effect(Attack.act_damage,target)
    local hit = Attack.aseq_time(rock, "bumc")
    Attack.dmg_timeshift(target, hit)
    Attack.aseq_timeshift(target, hit - Attack.aseq_time(target, "x"))
    return true
end

function kbtome_tentacle()
    local target = Attack.get_target()
    if target == nil or not Attack.act_enemy(target) or not Attack.act_applicable(target) then return false end
    Attack.act_del_spell(target, "spell_haste")
    Attack.act_del_spell(target, "spell_slow")
    Attack.act_del_spell(target, "spell_kbtome_tentacle")
    local duration = 1
    local penalty = tome_spell_level() + 3
    kb_tome_v2_spell_apply(Attack.act_apply_spell_begin,target, "spell_kbtome_tentacle", duration, false)
    Attack.act_apply_par_spell("speed", -penalty, 0, 0, duration, false)
    Attack.act_apply_spell_end()
    kb_tome_v2_spell_effect(Attack.atom_spawn,target, 0, "magic_slow")
    return true
end

function kbtome_spirit_heal()
    local target = Attack.get_target()
    if target == nil or not Attack.act_ally(target) or not Attack.act_need_cure(target) then return false end
    local effect = kb_tome_v2_spell_effect(Attack.atom_spawn,target, 0, "hll_priest_heal_post")
    kb_tome_v2_spell_cure(Attack.act_cure,target, 35, Attack.aseq_time(effect, "x"))
    takeoff_spells(target, "penalty")
    return true
end

function kbtome_spirit_freeze(damage, rage, attacker, receiver, preview)
    if preview == 0 and damage > 0 and Game.CurLocRand(1, 100) <= 15 then
        effect_freeze_attack(receiver, 1)
    end
    return damage, rage
end

-- TOME_SPELLS_END

-- KB_TOME_V2_SPELL_CALLBACKS
do
    local native = special_cast_thorn
    special_cast_thorn = function(a,b,c,d,e,f,g,h)
        return kb_tome_v2_unit_summon_cast(native,a,b,c,d,e,f,g,h)
    end
end
do
    local native = special_cast_bear
    special_cast_bear = function(a,b,c,d,e,f,g,h)
        return kb_tome_v2_unit_summon_cast(native,a,b,c,d,e,f,g,h)
    end
end
do
    local native = kbtome_copper_golem
    kbtome_copper_golem = function(a,b,c,d,e,f,g,h)
        return kb_tome_v2_spell_cast("spell_kbtome_copper_golem",native,a,b,c,d,e,f,g,h)
    end
end
do
    local native = kbtome_fanatic
    kbtome_fanatic = function(a,b,c,d,e,f,g,h)
        return kb_tome_v2_spell_cast("spell_kbtome_fanatic",native,a,b,c,d,e,f,g,h)
    end
end
do
    local native = kbtome_flash
    kbtome_flash = function(a,b,c,d,e,f,g,h)
        return kb_tome_v2_spell_cast("spell_kbtome_flash",native,a,b,c,d,e,f,g,h)
    end
end
do
    local native = kbtome_light_spirit
    kbtome_light_spirit = function(a,b,c,d,e,f,g,h)
        return kb_tome_v2_spell_cast("spell_kbtome_light_spirit",native,a,b,c,d,e,f,g,h)
    end
end
do
    local native = kbtome_rock_burst
    kbtome_rock_burst = function(a,b,c,d,e,f,g,h)
        return kb_tome_v2_spell_cast("spell_kbtome_rock_burst",native,a,b,c,d,e,f,g,h)
    end
end
do
    local native = kbtome_root_servant
    kbtome_root_servant = function(a,b,c,d,e,f,g,h)
        return kb_tome_v2_spell_cast("spell_kbtome_root_servant",native,a,b,c,d,e,f,g,h)
    end
end
do
    local native = kbtome_skeleton
    kbtome_skeleton = function(a,b,c,d,e,f,g,h)
        return kb_tome_v2_spell_cast("spell_kbtome_skeleton",native,a,b,c,d,e,f,g,h)
    end
end
do
    local native = kbtome_snow_spirit
    kbtome_snow_spirit = function(a,b,c,d,e,f,g,h)
        return kb_tome_v2_spell_cast("spell_kbtome_snow_spirit",native,a,b,c,d,e,f,g,h)
    end
end
do
    local native = kbtome_storm_spirit
    kbtome_storm_spirit = function(a,b,c,d,e,f,g,h)
        return kb_tome_v2_spell_cast("spell_kbtome_storm_spirit",native,a,b,c,d,e,f,g,h)
    end
end
do
    local native = kbtome_tentacle
    kbtome_tentacle = function(a,b,c,d,e,f,g,h)
        return kb_tome_v2_spell_cast("spell_kbtome_tentacle",native,a,b,c,d,e,f,g,h)
    end
end

-- KB TOME CAMPAIGN START
kb_tome_definition = {["nodes"]={{["id"]="tome_of_alchemy",["tier"]=1,["affinities"]={"materium","nature"},["research"]={"tome_of_alchemy:mysterious_tonic","tome_of_alchemy:antimagic_tincture","tome_of_alchemy:fumigation"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=3},{["kind"]="hero_stat",["stat"]="defense",["amount"]=1}},["save_key"]="kbl_7f109570fb1f83524591"},{["id"]="tome_of_alchemy:mysterious_tonic",["book"]="tome_of_alchemy",["effects"]={{["kind"]="hero_stat",["stat"]="defense",["amount"]=1},{["kind"]="hero_stat",["stat"]="leadership",["amount"]=20}},["save_key"]="kbl_838475cd134334acec40"},{["id"]="tome_of_alchemy:antimagic_tincture",["book"]="tome_of_alchemy",["effects"]={{["kind"]="unit_stat",["stat"]="resistance_magic",["amount"]=5,["target"]={}}},["save_key"]="kbl_eb7743df7b38f78c517a"},{["id"]="tome_of_alchemy:fumigation",["book"]="tome_of_alchemy",["effects"]={{["kind"]="unit_stat",["stat"]="damage",["amount"]=1,["target"]={["excludeRaces"]={"undead","demon","lizard","lizardead","orc"}}}},["save_key"]="kbl_cb53c7afc19231f8aac8"},{["id"]="tome_of_amplification",["tier"]=3,["affinities"]={"astral"},["research"]={"tome_of_amplification:amplifying_imbuement","tome_of_amplification:conjure_amplification_pylon","tome_of_amplification:amplify_minds","tome_of_amplification:astral_blood","tome_of_amplification:chain_lightning"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=8,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_82891719db8c84cf03c5"},{["id"]="tome_of_amplification:amplifying_imbuement",["book"]="tome_of_amplification",["effects"]={},["save_key"]="kbl_cd826f7f3dc41fdddfed"},{["id"]="tome_of_amplification:conjure_amplification_pylon",["book"]="tome_of_amplification",["effects"]={},["save_key"]="kbl_150a9e6252e023eb0b01"},{["id"]="tome_of_amplification:amplify_minds",["book"]="tome_of_amplification",["effects"]={},["save_key"]="kbl_1e6ae0516fe32a47529a"},{["id"]="tome_of_amplification:astral_blood",["book"]="tome_of_amplification",["effects"]={},["save_key"]="kbl_40b9cae930816c1bd48e"},{["id"]="tome_of_amplification:chain_lightning",["book"]="tome_of_amplification",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_lightning"}},["save_key"]="kbl_705358711090d67c528e"},{["id"]="tome_of_artificing",["tier"]=2,["affinities"]={"materium"},["research"]={"tome_of_artificing:artisan_armaments","tome_of_artificing:construct_bolt_repeaters","tome_of_artificing:iron_golem","tome_of_artificing:siege_magic"},["effects"]={{["kind"]="hero_stat",["stat"]="defense",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_e61b76e90c5d291ac200"},{["id"]="tome_of_artificing:artisan_armaments",["book"]="tome_of_artificing",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_magic_axe"}},["save_key"]="kbl_8143a08b4ce164737825"},{["id"]="tome_of_artificing:construct_bolt_repeaters",["book"]="tome_of_artificing",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_shroud"}},["save_key"]="kbl_9ce95c3ff78e46b04360"},{["id"]="tome_of_artificing:iron_golem",["book"]="tome_of_artificing",["effects"]={},["save_key"]="kbl_c91e2650ffa88874aa87"},{["id"]="tome_of_artificing:siege_magic",["book"]="tome_of_artificing",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_fire_ball"}},["save_key"]="kbl_49c2b2e7a00e7765e80f"},{["id"]="tome_of_astral_convergence",["tier"]=4,["affinities"]={"astral"},["research"]={"tome_of_astral_convergence:arcane_accumulation","tome_of_astral_convergence:explosive_manifestation","tome_of_astral_convergence:astral_shattering","tome_of_astral_convergence:astral_attunement","tome_of_astral_convergence:cascading_power"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=10,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_e5c129165899547277f2"},{["id"]="tome_of_astral_convergence:arcane_accumulation",["book"]="tome_of_astral_convergence",["effects"]={},["save_key"]="kbl_6fd40ef87a3a6ba76c39"},{["id"]="tome_of_astral_convergence:explosive_manifestation",["book"]="tome_of_astral_convergence",["effects"]={},["save_key"]="kbl_150a4e01e622a77c607f"},{["id"]="tome_of_astral_convergence:astral_shattering",["book"]="tome_of_astral_convergence",["effects"]={},["save_key"]="kbl_1dd65aec06732e73f469"},{["id"]="tome_of_astral_convergence:astral_attunement",["book"]="tome_of_astral_convergence",["effects"]={},["save_key"]="kbl_f9c32c5fdd3b4f246c24"},{["id"]="tome_of_astral_convergence:cascading_power",["book"]="tome_of_astral_convergence",["effects"]={},["save_key"]="kbl_404e79c370ae68ed5ead"},{["id"]="tome_of_beasts",["tier"]=1,["affinities"]={"nature"},["research"]={"tome_of_beasts:mark_as_prey","tome_of_beasts:animal_kinship","tome_of_beasts:call_wild_animal","tome_of_beasts:call_of_the_wild"},["effects"]={{["kind"]="hero_percent",["stat"]="hero_experience",["amount"]=3}},["save_key"]="kbl_8c1a153aa27ed07299a9"},{["id"]="tome_of_beasts:mark_as_prey",["book"]="tome_of_beasts",["effects"]={{["kind"]="unit_stat",["stat"]="attack",["amount"]=2,["target"]={["units"]={"bear","bear2","bear_white","hyena","snake","snake_green","snake_royal","spider","spider_fire","spider_venom","graywolf","wolf","cerberus"}}}},["save_key"]="kbl_bfa4dd381d409ceb3c9c"},{["id"]="tome_of_beasts:animal_kinship",["book"]="tome_of_beasts",["effects"]={{["kind"]="unit_stat",["stat"]="hp",["amount"]=5,["target"]={["units"]={"bear","bear2","bear_white","hyena","snake","snake_green","snake_royal","spider","spider_fire","spider_venom","graywolf","wolf","cerberus"}}},{["kind"]="summon_power",["amount"]=5,["sources"]={"spell"}}},["save_key"]="kbl_c7250f1974b9db9e3475"},{["id"]="tome_of_beasts:call_wild_animal",["book"]="tome_of_beasts",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_animal_call",["amount"]=1}},["save_key"]="kbl_0b10a10b8162a7289d58"},{["id"]="tome_of_beasts:call_of_the_wild",["book"]="tome_of_beasts",["effects"]={{["kind"]="unit_percent",["stat"]="leadership",["amount"]=-10,["target"]={["units"]={"bear","bear2","bear_white","hyena","snake","snake_green","snake_royal","spider","spider_fire","spider_venom","graywolf","wolf","cerberus"}}}},["save_key"]="kbl_9387ec6ebe039b8e2726"},{["id"]="tome_of_calamity",["tier"]=4,["affinities"]={"chaos","shadow"},["research"]={"tome_of_calamity:comet_of_calamity","tome_of_calamity:desecrate_land","tome_of_calamity:accursed_armors","tome_of_calamity:accursed_imbuement","tome_of_calamity:ritual_of_calamity","tome_of_calamity:summon_calamity_dragon"},["effects"]={{["kind"]="hero_stat",["stat"]="intellect",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_856285c473ec0a3d3398"},{["id"]="tome_of_calamity:comet_of_calamity",["book"]="tome_of_calamity",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_death_star"}},["save_key"]="kbl_363dd269b1e1c4327bc0"},{["id"]="tome_of_calamity:desecrate_land",["book"]="tome_of_calamity",["effects"]={},["save_key"]="kbl_923eac8d531260e1b07d"},{["id"]="tome_of_calamity:accursed_armors",["book"]="tome_of_calamity",["effects"]={},["save_key"]="kbl_fb0047ba257807c569e2"},{["id"]="tome_of_calamity:accursed_imbuement",["book"]="tome_of_calamity",["effects"]={},["save_key"]="kbl_f1d83016d65ec4b4b11a"},{["id"]="tome_of_calamity:ritual_of_calamity",["book"]="tome_of_calamity",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_armageddon"}},["save_key"]="kbl_64575bd9026d50322e72"},{["id"]="tome_of_calamity:summon_calamity_dragon",["book"]="tome_of_calamity",["effects"]={},["save_key"]="kbl_d7c4157ade6e525c9f84"},{["id"]="tome_of_chaos_channeling",["tier"]=4,["affinities"]={"chaos"},["research"]={"tome_of_chaos_channeling:flamer_focus","tome_of_chaos_channeling:fan_the_inferno","tome_of_chaos_channeling:golden_horde","tome_of_chaos_channeling:scion_of_flame","tome_of_chaos_channeling:abyssal_flames","tome_of_chaos_channeling:summon_flame_incarnate"},["effects"]={{["kind"]="hero_stat",["stat"]="rage",["amount"]=10,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_77064dc3f949412e7708"},{["id"]="tome_of_chaos_channeling:flamer_focus",["book"]="tome_of_chaos_channeling",["effects"]={},["save_key"]="kbl_460f511a7511776cf9f8"},{["id"]="tome_of_chaos_channeling:fan_the_inferno",["book"]="tome_of_chaos_channeling",["effects"]={},["save_key"]="kbl_a048aa60e3b3a8fff1f8"},{["id"]="tome_of_chaos_channeling:golden_horde",["book"]="tome_of_chaos_channeling",["effects"]={},["save_key"]="kbl_38f141c507228a0a9248"},{["id"]="tome_of_chaos_channeling:scion_of_flame",["book"]="tome_of_chaos_channeling",["effects"]={},["save_key"]="kbl_d16132b68146b36088ea"},{["id"]="tome_of_chaos_channeling:abyssal_flames",["book"]="tome_of_chaos_channeling",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_fire_breath"}},["save_key"]="kbl_d5bcaa8062e4ae921a1c"},{["id"]="tome_of_chaos_channeling:summon_flame_incarnate",["book"]="tome_of_chaos_channeling",["effects"]={},["save_key"]="kbl_711eb146baca21e4fe8b"},{["id"]="tome_of_corruption",["tier"]=3,["affinities"]={"shadow","astral"},["research"]={"tome_of_corruption:corrupted_boon","tome_of_corruption:gloom_strider","tome_of_corruption:summon_umbral_mistress","tome_of_corruption:treacherous_reflection","tome_of_corruption:umbral_incursion"},["effects"]={{["kind"]="hero_stat",["stat"]="intellect",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_887a001ddbd29522c4c2"},{["id"]="tome_of_corruption:corrupted_boon",["book"]="tome_of_corruption",["effects"]={},["save_key"]="kbl_8c38cc16b481799f0795"},{["id"]="tome_of_corruption:gloom_strider",["book"]="tome_of_corruption",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_evilbook"}},["save_key"]="kbl_581e60469f7b3d9f2da5"},{["id"]="tome_of_corruption:summon_umbral_mistress",["book"]="tome_of_corruption",["effects"]={},["save_key"]="kbl_4eb1e1ee453fdec4a644"},{["id"]="tome_of_corruption:treacherous_reflection",["book"]="tome_of_corruption",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_pain_mirror"}},["save_key"]="kbl_e5c73abc282cc493db4e"},{["id"]="tome_of_corruption:umbral_incursion",["book"]="tome_of_corruption",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_demonologist"}},["save_key"]="kbl_7f815fe70f71b2212c25"},{["id"]="tome_of_cryomancy",["tier"]=1,["affinities"]={"shadow"},["research"]={"tome_of_cryomancy:ice_coffin","tome_of_cryomancy:frost_arrows","tome_of_cryomancy:summon_lesser_snow_spirit","tome_of_cryomancy:frost_blades","tome_of_cryomancy:blizzard"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=4}},["save_key"]="kbl_de0966f886e2ae56b4d6"},{["id"]="tome_of_cryomancy:ice_coffin",["book"]="tome_of_cryomancy",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_icethorn",["amount"]=1}},["save_key"]="kbl_52b9631ba314fe52fb9b"},{["id"]="tome_of_cryomancy:frost_arrows",["book"]="tome_of_cryomancy",["effects"]={{["kind"]="proc",["status"]="freeze",["chance"]=3,["trigger"]="attack",["target"]={["attackType"]="pierce",["range"]="ranged"}}},["save_key"]="kbl_164e55f575eec481cc42"},{["id"]="tome_of_cryomancy:summon_lesser_snow_spirit",["book"]="tome_of_cryomancy",["effects"]={{["kind"]="special_spell",["spellId"]="spell_kbtome_snow_spirit",["baseSpellId"]="spell_phoenix",["mana"]=10,["unit"]="tome_snow_spirit",["baseUnit"]="phoenix_young",["visual"]="ice",["scale"]=0.65,["statPercent"]=50,["rebirth"]=false,["status"]="freeze",["chance"]=15}},["save_key"]="kbl_fac9e212ee1739d36cd1"},{["id"]="tome_of_cryomancy:frost_blades",["book"]="tome_of_cryomancy",["effects"]={{["kind"]="proc",["status"]="freeze",["chance"]=3,["trigger"]="attack",["target"]={["attackType"]="normal",["range"]="melee"}}},["save_key"]="kbl_8fe52c2d0b1bf3cf60c3"},{["id"]="tome_of_cryomancy:blizzard",["book"]="tome_of_cryomancy",["effects"]={{["kind"]="unit_stat",["stat"]="attack",["amount"]=3,["terrain"]="snow",["target"]={}},{["kind"]="unit_stat",["stat"]="defense",["amount"]=3,["terrain"]="snow",["target"]={}}},["save_key"]="kbl_90535a446756ee63c11c"},{["id"]="tome_of_cycles",["tier"]=3,["affinities"]={"nature"},["research"]={"tome_of_cycles:diffuse_health","tome_of_cycles:parting_gifts","tome_of_cycles:cycle_of_seasons","tome_of_cycles:druid_of_the_cycle","tome_of_cycles:blades_of_decay","tome_of_cycles:blooming_imbuement"},["effects"]={{["kind"]="hero_percent",["stat"]="hero_experience",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_c73ab03fa9457b992abf"},{["id"]="tome_of_cycles:diffuse_health",["book"]="tome_of_cycles",["effects"]={},["save_key"]="kbl_6d078a56e7c1c86bd5ae"},{["id"]="tome_of_cycles:parting_gifts",["book"]="tome_of_cycles",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_zlogn"}},["save_key"]="kbl_3d18054a0577b58e044a"},{["id"]="tome_of_cycles:cycle_of_seasons",["book"]="tome_of_cycles",["effects"]={},["save_key"]="kbl_f98a989cb5e3d20ab561"},{["id"]="tome_of_cycles:druid_of_the_cycle",["book"]="tome_of_cycles",["effects"]={},["save_key"]="kbl_88b0ea3c9b5779b62909"},{["id"]="tome_of_cycles:blades_of_decay",["book"]="tome_of_cycles",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_splash"}},["save_key"]="kbl_3e1b1fa8865d5f2e32c1"},{["id"]="tome_of_cycles:blooming_imbuement",["book"]="tome_of_cycles",["effects"]={},["save_key"]="kbl_ad05c32706a0e79c3144"},{["id"]="tome_of_devastation",["tier"]=3,["affinities"]={"chaos"},["research"]={"tome_of_devastation:construct_devastator_spheres","tome_of_devastation:monstrous_rebirth","tome_of_devastation:flameburst_weapons","tome_of_devastation:focus_of_devastation"},["effects"]={{["kind"]="hero_stat",["stat"]="attack",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_2151e0ec0a229f6d362d"},{["id"]="tome_of_devastation:construct_devastator_spheres",["book"]="tome_of_devastation",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_kamikaze"}},["save_key"]="kbl_aee95c485b497cc3329f"},{["id"]="tome_of_devastation:monstrous_rebirth",["book"]="tome_of_devastation",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_phoenix"}},["save_key"]="kbl_f35a31e71d71a417b989"},{["id"]="tome_of_devastation:flameburst_weapons",["book"]="tome_of_devastation",["effects"]={},["save_key"]="kbl_70d9886a6cf40e5f604f"},{["id"]="tome_of_devastation:focus_of_devastation",["book"]="tome_of_devastation",["effects"]={},["save_key"]="kbl_e07688574279ae841d20"},{["id"]="tome_of_discipline",["tier"]=1,["affinities"]={"materium","order"},["research"]={"tome_of_discipline:empowered_strikes","tome_of_discipline:focus_aim","tome_of_discipline:inner_mastery"},["effects"]={{["kind"]="hero_stat",["stat"]="attack",["amount"]=1},{["kind"]="hero_stat",["stat"]="defense",["amount"]=1}},["save_key"]="kbl_5ea7b205bc05c63afb53"},{["id"]="tome_of_discipline:empowered_strikes",["book"]="tome_of_discipline",["effects"]={{["kind"]="unit_stat",["stat"]="attack",["amount"]=1,["target"]={["range"]="melee"}},{["kind"]="unit_stat",["stat"]="critical",["amount"]=3,["trigger"]="retaliation",["target"]={["range"]="melee"}}},["save_key"]="kbl_242b059ec4e33b7533ce"},{["id"]="tome_of_discipline:focus_aim",["book"]="tome_of_discipline",["effects"]={{["kind"]="unit_stat",["stat"]="attack",["amount"]=2,["target"]={["range"]="ranged"}}},["save_key"]="kbl_51161b88a0f16d7488a7"},{["id"]="tome_of_discipline:inner_mastery",["book"]="tome_of_discipline",["effects"]={{["kind"]="unit_stat",["stat"]="defense",["amount"]=4,["round"]=1,["target"]={}}},["save_key"]="kbl_a77bfd3d4a723c6ea7d5"},{["id"]="tome_of_dragons",["tier"]=3,["affinities"]={"nature","chaos"},["research"]={"tome_of_dragons:dragon_attack","tome_of_dragons:draconian_transformation","tome_of_dragons:purifying_flame"},["effects"]={{["kind"]="hero_percent",["stat"]="pet_experience",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_a0495a72923c213181a1"},{["id"]="tome_of_dragons:dragon_attack",["book"]="tome_of_dragons",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_dragon_slayer"}},["save_key"]="kbl_dff89550f8f731fbcb95"},{["id"]="tome_of_dragons:draconian_transformation",["book"]="tome_of_dragons",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_dragon_wake"}},["save_key"]="kbl_53d5541c4a04f35759e2"},{["id"]="tome_of_dragons:purifying_flame",["book"]="tome_of_dragons",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_dispell"}},["save_key"]="kbl_f69e173a23400fffdea3"},{["id"]="tome_of_enchantment",["tier"]=1,["affinities"]={"materium"},["research"]={"tome_of_enchantment:summon_copper_golem","tome_of_enchantment:spell_tempered_shields","tome_of_enchantment:purging_arrows","tome_of_enchantment:awakened_tools","tome_of_enchantment:sundering_blades"},["effects"]={{["kind"]="hero_stat",["stat"]="defense",["amount"]=1},{["kind"]="hero_stat",["stat"]="mana",["amount"]=2}},["save_key"]="kbl_5ee210610cee65c0e34e"},{["id"]="tome_of_enchantment:summon_copper_golem",["book"]="tome_of_enchantment",["effects"]={{["kind"]="special_spell",["spellId"]="spell_kbtome_copper_golem",["baseSpellId"]="spell_phoenix",["unit"]="tome_copper_golem",["baseUnit"]="cyclop",["visual"]="copper",["scale"]=0.65,["range"]="melee",["rebirth"]=false}},["save_key"]="kbl_2ce633d341cee8dd40c5"},{["id"]="tome_of_enchantment:spell_tempered_shields",["book"]="tome_of_enchantment",["effects"]={{["kind"]="unit_stat",["stat"]="defense",["amount"]=2,["target"]={["armorType"]="medium"}},{["kind"]="unit_stat",["stat"]="resistance_physical",["amount"]=3,["target"]={["armorType"]="medium"}}},["save_key"]="kbl_c278663833ec5e52574a"},{["id"]="tome_of_enchantment:purging_arrows",["book"]="tome_of_enchantment",["effects"]={{["kind"]="proc",["status"]="dispel",["chance"]=3,["trigger"]="attack",["target"]={["attackType"]="pierce",["range"]="ranged"}}},["save_key"]="kbl_15ff4e0a472ad54af2a5"},{["id"]="tome_of_enchantment:awakened_tools",["book"]="tome_of_enchantment",["effects"]={{["kind"]="grant_skill",["skillId"]="accuracy",["amount"]=1}},["save_key"]="kbl_75169a9b272d5838b02e"},{["id"]="tome_of_enchantment:sundering_blades",["book"]="tome_of_enchantment",["effects"]={{["kind"]="unit_stat",["stat"]="damage",["amount"]=2,["target"]={["attackType"]="normal"}}},["save_key"]="kbl_afc80523abee10929b8e"},{["id"]="tome_of_evocation",["tier"]=1,["affinities"]={"astral"},["research"]={"tome_of_evocation:lightning_focus","tome_of_evocation:fulmination","tome_of_evocation:lightning_blades","tome_of_evocation:summon_lesser_storm_spirit","tome_of_evocation:evoker","tome_of_evocation:lightning_torrent"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=5}},["save_key"]="kbl_7d524ec9b62def35191c"},{["id"]="tome_of_evocation:lightning_focus",["book"]="tome_of_evocation",["effects"]={{["kind"]="hero_stat",["stat"]="intellect",["amount"]=1},{["kind"]="hero_stat",["stat"]="mana",["amount"]=5}},["save_key"]="kbl_7c18cc347a6a57424896"},{["id"]="tome_of_evocation:fulmination",["book"]="tome_of_evocation",["effects"]={{["kind"]="special_spell",["spellId"]="spell_kbtome_flash",["baseSpellId"]="spell_lightning",["powerPercent"]=55,["maxTargets"]=3,["status"]="shock",["chance"]=10}},["save_key"]="kbl_c2efce496b37aadaf74d"},{["id"]="tome_of_evocation:lightning_blades",["book"]="tome_of_evocation",["effects"]={{["kind"]="proc",["status"]="shock",["chance"]=2,["trigger"]="attack",["target"]={["range"]="melee"}}},["save_key"]="kbl_bfd78dd10d1c14329c03"},{["id"]="tome_of_evocation:summon_lesser_storm_spirit",["book"]="tome_of_evocation",["effects"]={{["kind"]="special_spell",["spellId"]="spell_kbtome_storm_spirit",["baseSpellId"]="spell_phoenix",["mana"]=10,["unit"]="tome_storm_spirit",["baseUnit"]="phoenix_young",["visual"]="storm",["scale"]=0.65,["statPercent"]=50,["rebirth"]=false,["status"]="shock",["chance"]=10}},["save_key"]="kbl_dd7f55ec2c86443008f8"},{["id"]="tome_of_evocation:evoker",["book"]="tome_of_evocation",["effects"]={{["kind"]="summon_power",["amount"]=10,["sources"]={"spell","ability"}}},["save_key"]="kbl_563b5e9137e600c429b8"},{["id"]="tome_of_evocation:lightning_torrent",["book"]="tome_of_evocation",["effects"]={{["kind"]="status_chance",["status"]="shock",["amount"]=2}},["save_key"]="kbl_a3fb24baca4be98be220"},{["id"]="tome_of_evolution",["tier"]=1,["affinities"]={"nature","chaos"},["research"]={"tome_of_evolution:youthful_rejuvenation","tome_of_evolution:rapid_evolution_enchantment","tome_of_evolution:draconic_vitality"},["effects"]={{["kind"]="hero_stat",["stat"]="rage",["amount"]=2},{["kind"]="hero_stat",["stat"]="intellect",["amount"]=1}},["save_key"]="kbl_dd51266aa275abe65567"},{["id"]="tome_of_evolution:youthful_rejuvenation",["book"]="tome_of_evolution",["effects"]={{["kind"]="hero_stat",["stat"]="rage",["amount"]=3},{["kind"]="hero_stat",["stat"]="leadership",["amount"]=50}},["save_key"]="kbl_37bc06b231267ac8dbdd"},{["id"]="tome_of_evolution:rapid_evolution_enchantment",["book"]="tome_of_evolution",["effects"]={{["kind"]="hero_percent",["stat"]="hero_experience",["amount"]=10}},["save_key"]="kbl_4fbff7bc26a78c5f35c5"},{["id"]="tome_of_evolution:draconic_vitality",["book"]="tome_of_evolution",["effects"]={{["kind"]="hero_percent",["stat"]="pet_experience",["amount"]=10}},["save_key"]="kbl_9088fd6e0317858d303d"},{["id"]="tome_of_exaltation",["tier"]=4,["affinities"]={"order"},["research"]={"tome_of_exaltation:ascended_warriors","tome_of_exaltation:resurrect_unit","tome_of_exaltation:shrine_of_smiting","tome_of_exaltation:angelic_transformation"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=4,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_cc7dea2c1358a751c34d"},{["id"]="tome_of_exaltation:ascended_warriors",["book"]="tome_of_exaltation",["effects"]={},["save_key"]="kbl_785cd82c1d977080d456"},{["id"]="tome_of_exaltation:resurrect_unit",["book"]="tome_of_exaltation",["effects"]={},["save_key"]="kbl_cef4418e7a3f147b11bc"},{["id"]="tome_of_exaltation:shrine_of_smiting",["book"]="tome_of_exaltation",["effects"]={},["save_key"]="kbl_f5f551dcb5bae496e84e"},{["id"]="tome_of_exaltation:angelic_transformation",["book"]="tome_of_exaltation",["effects"]={},["save_key"]="kbl_03c40193da1061565f9e"},{["id"]="tome_of_faith",["tier"]=1,["affinities"]={"order"},["research"]={"tome_of_faith:faithful_whispers","tome_of_faith:wrath_of_the_faithful","tome_of_faith:staves_of_mending","tome_of_faith:army_heal","tome_of_faith:summon_lesser_light_spirit"},["effects"]={{["kind"]="hero_stat",["stat"]="leadership",["amount"]=50}},["save_key"]="kbl_abd2d9ce0c51a676fc09"},{["id"]="tome_of_faith:faithful_whispers",["book"]="tome_of_faith",["effects"]={{["kind"]="spell_power",["amount"]=8,["spellIds"]={"spell_healing","spell_bless","spell_holy_rain","spell_resurrection"}}},["save_key"]="kbl_cde2010ef81bba8c9178"},{["id"]="tome_of_faith:wrath_of_the_faithful",["book"]="tome_of_faith",["effects"]={{["kind"]="unit_stat",["stat"]="attack",["amount"]=1,["target"]={["units"]={"priest","priest2","paladin"}}},{["kind"]="unit_stat",["stat"]="critical",["amount"]=2,["target"]={["units"]={"priest","priest2","paladin"}}}},["save_key"]="kbl_297eda553fd060f646b5"},{["id"]="tome_of_faith:staves_of_mending",["book"]="tome_of_faith",["effects"]={{["kind"]="combat_heal",["amount"]=100,["trigger"]="round_start",["selection"]="random_ally"}},["save_key"]="kbl_fa583dfee5610d599e74"},{["id"]="tome_of_faith:army_heal",["book"]="tome_of_faith",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_healing",["amount"]=1}},["save_key"]="kbl_a9aaf37ce79432c6a3d1"},{["id"]="tome_of_faith:summon_lesser_light_spirit",["book"]="tome_of_faith",["effects"]={{["kind"]="special_spell",["spellId"]="spell_kbtome_light_spirit",["baseSpellId"]="spell_phoenix",["mana"]=10,["unit"]="tome_light_spirit",["baseUnit"]="phoenix_young",["visual"]="light",["scale"]=0.65,["statPercent"]=50,["rebirth"]=false,["ability"]="priest_heal"}},["save_key"]="kbl_40d29dc0582e9a583cd9"},{["id"]="tome_of_fertility",["tier"]=2,["affinities"]={"nature"},["research"]={"tome_of_fertility:restore_the_land","tome_of_fertility:blossom_of_life","tome_of_fertility:summon_nymph"},["effects"]={{["kind"]="hero_stat",["stat"]="leadership",["amount"]=100,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_d23b18563339f57d5157"},{["id"]="tome_of_fertility:restore_the_land",["book"]="tome_of_fertility",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_fishes"}},["save_key"]="kbl_7fed1bff7335887ab85c"},{["id"]="tome_of_fertility:blossom_of_life",["book"]="tome_of_fertility",["effects"]={},["save_key"]="kbl_a7a43848f5830a7e8f81"},{["id"]="tome_of_fertility:summon_nymph",["book"]="tome_of_fertility",["effects"]={},["save_key"]="kbl_57d2bc3d43de07f7b9c5"},{["id"]="tome_of_fey_mists",["tier"]=2,["affinities"]={"nature","astral"},["research"]={"tome_of_fey_mists:summon_mistling","tome_of_fey_mists:fey_embrace","tome_of_fey_mists:feytouched","tome_of_fey_mists:lingering_mists","tome_of_fey_mists:staves_of_mist"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=2,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_6f7362468cc085457dba"},{["id"]="tome_of_fey_mists:summon_mistling",["book"]="tome_of_fey_mists",["effects"]={},["save_key"]="kbl_896eb3ad7d10e31e0ce2"},{["id"]="tome_of_fey_mists:fey_embrace",["book"]="tome_of_fey_mists",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_invisibility"}},["save_key"]="kbl_3d5d219c0dd9e2b5201c"},{["id"]="tome_of_fey_mists:feytouched",["book"]="tome_of_fey_mists",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_pygmy"}},["save_key"]="kbl_479e3e21df1e210243bf"},{["id"]="tome_of_fey_mists:lingering_mists",["book"]="tome_of_fey_mists",["effects"]={},["save_key"]="kbl_485364d4ac16d089f7fd"},{["id"]="tome_of_fey_mists:staves_of_mist",["book"]="tome_of_fey_mists",["effects"]={},["save_key"]="kbl_ff1293bdf9a27e7916d0"},{["id"]="tome_of_geomancy",["tier"]=3,["affinities"]={"materium","astral"},["research"]={"tome_of_geomancy:resonant_weapons","tome_of_geomancy:summon_elemental","tome_of_geomancy:geomantic_crystallization","tome_of_geomancy:geomancer"},["effects"]={{["kind"]="hero_stat",["stat"]="defense",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_8a4fce0e76384d564b30"},{["id"]="tome_of_geomancy:resonant_weapons",["book"]="tome_of_geomancy",["effects"]={},["save_key"]="kbl_37c678db7f3f32b57d90"},{["id"]="tome_of_geomancy:summon_elemental",["book"]="tome_of_geomancy",["effects"]={},["save_key"]="kbl_e6fad78ca58a27ed1db6"},{["id"]="tome_of_geomancy:geomantic_crystallization",["book"]="tome_of_geomancy",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_geyser"}},["save_key"]="kbl_60d6665f07df85f7ecb1"},{["id"]="tome_of_geomancy:geomancer",["book"]="tome_of_geomancy",["effects"]={},["save_key"]="kbl_1c748370bc188dd0f55e"},{["id"]="tome_of_glades",["tier"]=2,["affinities"]={"nature"},["research"]={"tome_of_glades:animate_flora","tome_of_glades:create_forest","tome_of_glades:leafskin","tome_of_glades:aspect_of_the_root"},["effects"]={{["kind"]="hero_stat",["stat"]="leadership",["amount"]=100,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_535229e01460cd95a825"},{["id"]="tome_of_glades:animate_flora",["book"]="tome_of_glades",["effects"]={},["save_key"]="kbl_d3e054481b8706842f45"},{["id"]="tome_of_glades:create_forest",["book"]="tome_of_glades",["effects"]={},["save_key"]="kbl_f537e98d2fb778ed60f2"},{["id"]="tome_of_glades:leafskin",["book"]="tome_of_glades",["effects"]={},["save_key"]="kbl_c9224778882599fda4b0"},{["id"]="tome_of_glades:aspect_of_the_root",["book"]="tome_of_glades",["effects"]={},["save_key"]="kbl_52d7e97a93a80604f13c"},{["id"]="tome_of_mayhem",["tier"]=2,["affinities"]={"chaos"},["research"]={"tome_of_mayhem:curse_of_misfortune","tome_of_mayhem:mark_of_misfortune","tome_of_mayhem:incite_revolution","tome_of_mayhem:sow_confusion"},["effects"]={{["kind"]="hero_stat",["stat"]="rage",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_8f2df652cb945045d232"},{["id"]="tome_of_mayhem:curse_of_misfortune",["book"]="tome_of_mayhem",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_crue_fate"}},["save_key"]="kbl_68d5cefc7350080d3b19"},{["id"]="tome_of_mayhem:mark_of_misfortune",["book"]="tome_of_mayhem",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_weakness"}},["save_key"]="kbl_fb54c2206b36d44a8134"},{["id"]="tome_of_mayhem:incite_revolution",["book"]="tome_of_mayhem",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_berserker"}},["save_key"]="kbl_40b1cb1e96394316a802"},{["id"]="tome_of_mayhem:sow_confusion",["book"]="tome_of_mayhem",["effects"]={},["save_key"]="kbl_96696b8c41bc68486b36"},{["id"]="tome_of_nature_s_wrath",["tier"]=4,["affinities"]={"nature"},["research"]={"tome_of_nature_s_wrath:frenzying_imbuement","tome_of_nature_s_wrath:awaken_instincts","tome_of_nature_s_wrath:devolve","tome_of_nature_s_wrath:destructive_regrowth","tome_of_nature_s_wrath:awaken_the_forest"},["effects"]={{["kind"]="hero_stat",["stat"]="leadership",["amount"]=350,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_f5980eef44ea8dd6e78e"},{["id"]="tome_of_nature_s_wrath:frenzying_imbuement",["book"]="tome_of_nature_s_wrath",["effects"]={},["save_key"]="kbl_2c6af91b7191598c830c"},{["id"]="tome_of_nature_s_wrath:awaken_instincts",["book"]="tome_of_nature_s_wrath",["effects"]={},["save_key"]="kbl_61cf526a57ee382f2f38"},{["id"]="tome_of_nature_s_wrath:devolve",["book"]="tome_of_nature_s_wrath",["effects"]={},["save_key"]="kbl_821fa1bb1a282558fb35"},{["id"]="tome_of_nature_s_wrath:destructive_regrowth",["book"]="tome_of_nature_s_wrath",["effects"]={},["save_key"]="kbl_8202b068ab2ef26cf8db"},{["id"]="tome_of_nature_s_wrath:awaken_the_forest",["book"]="tome_of_nature_s_wrath",["effects"]={},["save_key"]="kbl_b1705a858ce4dd979f4f"},{["id"]="tome_of_necromancy",["tier"]=1,["affinities"]={"shadow"},["research"]={"tome_of_necromancy:soul_collection","tome_of_necromancy:necrotize","tome_of_necromancy:necrotic_projectiles","tome_of_necromancy:rotting_explosion","tome_of_necromancy:skeleton_reanimation"},["effects"]={{["kind"]="hero_stat",["stat"]="intellect",["amount"]=1},{["kind"]="hero_stat",["stat"]="mana",["amount"]=2}},["save_key"]="kbl_ff0179f2fd5ff06539ff"},{["id"]="tome_of_necromancy:soul_collection",["book"]="tome_of_necromancy",["effects"]={{["kind"]="spell_power",["amount"]=5,["spellIds"]={"spell_necromancy","spell_kbtome_skeleton"}}},["save_key"]="kbl_9aac1534fb52f5428f15"},{["id"]="tome_of_necromancy:necrotize",["book"]="tome_of_necromancy",["effects"]={{["kind"]="hero_stat",["stat"]="intellect",["amount"]=1},{["kind"]="unit_stat",["stat"]="defense",["amount"]=1,["target"]={["races"]={"undead"}}}},["save_key"]="kbl_94c53b6473bf83b4e16e"},{["id"]="tome_of_necromancy:necrotic_projectiles",["book"]="tome_of_necromancy",["effects"]={{["kind"]="proc",["status"]="plague",["chance"]=5,["trigger"]="attack",["target"]={["attackType"]="magic",["range"]="ranged"}}},["save_key"]="kbl_f16e50fe3363b5b3de1c"},{["id"]="tome_of_necromancy:rotting_explosion",["book"]="tome_of_necromancy",["effects"]={{["kind"]="unit_stat",["stat"]="damage",["amount"]=3,["target"]={["units"]={"necromant","nc_herolich"}}}},["save_key"]="kbl_836f2fa4ee37295b91a9"},{["id"]="tome_of_necromancy:skeleton_reanimation",["book"]="tome_of_necromancy",["effects"]={{["kind"]="special_spell",["spellId"]="spell_kbtome_skeleton",["baseSpellId"]="spell_animal_call",["unitPool"]={"skeleton","archer"},["selection"]="random_within_leadership",["placement"]="adjacent_ally"}},["save_key"]="kbl_75f2f69b9bbdafb870a4"},{["id"]="tome_of_oblivion",["tier"]=4,["affinities"]={"shadow"},["research"]={"tome_of_oblivion:devouring_void","tome_of_oblivion:ritual_of_somnia","tome_of_oblivion:sleep_of_oblivion","tome_of_oblivion:summon_living_fog","tome_of_oblivion:fog_of_insanity"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=10,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_2d40e6ca0e9bc6abaead"},{["id"]="tome_of_oblivion:devouring_void",["book"]="tome_of_oblivion",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_darkhole"}},["save_key"]="kbl_172a7e158f9957e4407f"},{["id"]="tome_of_oblivion:ritual_of_somnia",["book"]="tome_of_oblivion",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_ram"}},["save_key"]="kbl_5c6f60d0476ff5da9bc5"},{["id"]="tome_of_oblivion:sleep_of_oblivion",["book"]="tome_of_oblivion",["effects"]={},["save_key"]="kbl_9c45a9faa354f659b372"},{["id"]="tome_of_oblivion:summon_living_fog",["book"]="tome_of_oblivion",["effects"]={},["save_key"]="kbl_f2d0fd159d442113fddc"},{["id"]="tome_of_oblivion:fog_of_insanity",["book"]="tome_of_oblivion",["effects"]={},["save_key"]="kbl_7d1634a093a1f7b37a7b"},{["id"]="tome_of_pandemonium",["tier"]=3,["affinities"]={"chaos"},["research"]={"tome_of_pandemonium:havoc_magic","tome_of_pandemonium:mass_hysteria","tome_of_pandemonium:summon_chaos_eater","tome_of_pandemonium:infectious_insanity","tome_of_pandemonium:vessels_of_chaos"},["effects"]={{["kind"]="hero_stat",["stat"]="rage",["amount"]=4,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_fffe2d75f4aa2ec0ba4d"},{["id"]="tome_of_pandemonium:havoc_magic",["book"]="tome_of_pandemonium",["effects"]={},["save_key"]="kbl_a77360a46ae9a819f07a"},{["id"]="tome_of_pandemonium:mass_hysteria",["book"]="tome_of_pandemonium",["effects"]={},["save_key"]="kbl_1b73b534e2ad4597d7a1"},{["id"]="tome_of_pandemonium:summon_chaos_eater",["book"]="tome_of_pandemonium",["effects"]={},["save_key"]="kbl_200fa850ede510f5420f"},{["id"]="tome_of_pandemonium:infectious_insanity",["book"]="tome_of_pandemonium",["effects"]={},["save_key"]="kbl_ebff8080b47506d75d4f"},{["id"]="tome_of_pandemonium:vessels_of_chaos",["book"]="tome_of_pandemonium",["effects"]={},["save_key"]="kbl_9159947c0c9570a6d23a"},{["id"]="tome_of_paradise",["tier"]=4,["affinities"]={"nature"},["research"]={"tome_of_paradise:enchanted_bloom","tome_of_paradise:exhilarating_pollen","tome_of_paradise:nature_s_bounty","tome_of_paradise:blessing_of_paradise","tome_of_paradise:fortress_of_vines","tome_of_paradise:gaia_s_chosen"},["effects"]={{["kind"]="hero_percent",["stat"]="hero_experience",["amount"]=4,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_998a956a8049a191a4ed"},{["id"]="tome_of_paradise:enchanted_bloom",["book"]="tome_of_paradise",["effects"]={},["save_key"]="kbl_53f85865fdeede39fa11"},{["id"]="tome_of_paradise:exhilarating_pollen",["book"]="tome_of_paradise",["effects"]={},["save_key"]="kbl_3a05bdc811cbb48de27d"},{["id"]="tome_of_paradise:nature_s_bounty",["book"]="tome_of_paradise",["effects"]={},["save_key"]="kbl_bbcf009555a452fa52d2"},{["id"]="tome_of_paradise:blessing_of_paradise",["book"]="tome_of_paradise",["effects"]={},["save_key"]="kbl_f4ab0f4ce0af18656e42"},{["id"]="tome_of_paradise:fortress_of_vines",["book"]="tome_of_paradise",["effects"]={},["save_key"]="kbl_3546c0d7d72daa9c9129"},{["id"]="tome_of_paradise:gaia_s_chosen",["book"]="tome_of_paradise",["effects"]={},["save_key"]="kbl_787aeb1fac770d129cb5"},{["id"]="tome_of_prophecies",["tier"]=3,["affinities"]={"order","astral"},["research"]={"tome_of_prophecies:prescient_circlets","tome_of_prophecies:fateful_imbuement","tome_of_prophecies:foresee_downfall","tome_of_prophecies:battle_divination"},["effects"]={{["kind"]="hero_stat",["stat"]="intellect",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_ac533784342ea600fc13"},{["id"]="tome_of_prophecies:prescient_circlets",["book"]="tome_of_prophecies",["effects"]={},["save_key"]="kbl_2ebbd97750dfc698e279"},{["id"]="tome_of_prophecies:fateful_imbuement",["book"]="tome_of_prophecies",["effects"]={},["save_key"]="kbl_25e4825ae147899f0c06"},{["id"]="tome_of_prophecies:foresee_downfall",["book"]="tome_of_prophecies",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_magic_bondage"}},["save_key"]="kbl_f2fa6bb154fe6e2e8bf7"},{["id"]="tome_of_prophecies:battle_divination",["book"]="tome_of_prophecies",["effects"]={},["save_key"]="kbl_d427fb91350a69261caf"},{["id"]="tome_of_prosperity",["tier"]=4,["affinities"]={"order","nature"},["research"]={"tome_of_prosperity:grand_protection","tome_of_prosperity:blessed_armors","tome_of_prosperity:staves_of_grace","tome_of_prosperity:summon_prosperity_dragon"},["effects"]={{["kind"]="hero_percent",["stat"]="battle_gold",["amount"]=8,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_f809035f78b382c9e7c8"},{["id"]="tome_of_prosperity:grand_protection",["book"]="tome_of_prosperity",["effects"]={},["save_key"]="kbl_0f27a0b2fbc401eb0723"},{["id"]="tome_of_prosperity:blessed_armors",["book"]="tome_of_prosperity",["effects"]={},["save_key"]="kbl_d78cae30a19881af6e45"},{["id"]="tome_of_prosperity:staves_of_grace",["book"]="tome_of_prosperity",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_holy_rain"}},["save_key"]="kbl_9efec3933fd815a754f4"},{["id"]="tome_of_prosperity:summon_prosperity_dragon",["book"]="tome_of_prosperity",["effects"]={},["save_key"]="kbl_10a921e196f211e30135"},{["id"]="tome_of_pyromancy",["tier"]=1,["affinities"]={"chaos"},["research"]={"tome_of_pyromancy:ignite","tome_of_pyromancy:searing_blades","tome_of_pyromancy:pyromancer","tome_of_pyromancy:fiery_imbuement","tome_of_pyromancy:immolate"},["effects"]={{["kind"]="hero_stat",["stat"]="attack",["amount"]=1},{["kind"]="hero_stat",["stat"]="intellect",["amount"]=1}},["save_key"]="kbl_16ed2bd0e471325cc530"},{["id"]="tome_of_pyromancy:ignite",["book"]="tome_of_pyromancy",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_fire_arrow",["amount"]=1},{["kind"]="spell_power",["amount"]=20,["spellIds"]={"spell_fire_arrow"}}},["save_key"]="kbl_e6ca277ff6d0bf6495cd"},{["id"]="tome_of_pyromancy:searing_blades",["book"]="tome_of_pyromancy",["effects"]={{["kind"]="proc",["status"]="burn",["chance"]=5,["trigger"]="attack",["target"]={["attackType"]="normal",["range"]="melee"}}},["save_key"]="kbl_c588ba4b08dc855d75fb"},{["id"]="tome_of_pyromancy:pyromancer",["book"]="tome_of_pyromancy",["effects"]={{["kind"]="spell_power",["amount"]=10,["spellIds"]={"spell_fire_arrow","spell_fire_ball","spell_fire_rain","spell_phoenix","spell_armageddon"}}},["save_key"]="kbl_06b54a626f3071fa7a5b"},{["id"]="tome_of_pyromancy:fiery_imbuement",["book"]="tome_of_pyromancy",["effects"]={{["kind"]="proc",["status"]="burn",["chance"]=5,["trigger"]="attack",["target"]={["attackType"]="pierce",["range"]="ranged"}}},["save_key"]="kbl_d56964134cbcd72374b8"},{["id"]="tome_of_pyromancy:immolate",["book"]="tome_of_pyromancy",["effects"]={{["kind"]="status_chance",["status"]="burn",["amount"]=3}},["save_key"]="kbl_febd43b2b841c66c7ef1"},{["id"]="tome_of_revelry",["tier"]=2,["affinities"]={"chaos"},["research"]={"tome_of_revelry:bloodfury_weapons","tome_of_revelry:revels_of_carnage","tome_of_revelry:revels_of_blood","tome_of_revelry:reveler_s_heart"},["effects"]={{["kind"]="hero_stat",["stat"]="rage",["amount"]=6,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_72d2365229953b350fcd"},{["id"]="tome_of_revelry:bloodfury_weapons",["book"]="tome_of_revelry",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_balance"}},["save_key"]="kbl_36e63c5884f24b613927"},{["id"]="tome_of_revelry:revels_of_carnage",["book"]="tome_of_revelry",["effects"]={},["save_key"]="kbl_d006c62a07b77380e322"},{["id"]="tome_of_revelry:revels_of_blood",["book"]="tome_of_revelry",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_adrenalin"}},["save_key"]="kbl_f3cc870c6cd0bbb35baf"},{["id"]="tome_of_revelry:reveler_s_heart",["book"]="tome_of_revelry",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_anger_management"}},["save_key"]="kbl_893e8895a870f39d6070"},{["id"]="tome_of_rock",["tier"]=1,["affinities"]={"materium"},["research"]={"tome_of_rock:rock_blast","tome_of_rock:stone_skin","tome_of_rock:earthkin","tome_of_rock:obsidian_weapons"},["effects"]={{["kind"]="hero_stat",["stat"]="defense",["amount"]=2}},["save_key"]="kbl_717c9d41527946d9d15b"},{["id"]="tome_of_rock:rock_blast",["book"]="tome_of_rock",["effects"]={{["kind"]="special_spell",["spellId"]="spell_kbtome_rock_burst",["baseSpellId"]="spell_rockfall",["powerPercent"]=55,["maxTargets"]=1,["radius"]=0}},["save_key"]="kbl_da49d27667ca2ed24879"},{["id"]="tome_of_rock:stone_skin",["book"]="tome_of_rock",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_stone_skin",["amount"]=1}},["save_key"]="kbl_edad3472b6c4cb26e763"},{["id"]="tome_of_rock:earthkin",["book"]="tome_of_rock",["effects"]={{["kind"]="unit_stat",["stat"]="hp",["amount"]=10,["target"]={["armorType"]="fortified"}}},["save_key"]="kbl_f16df6f301dffdda4978"},{["id"]="tome_of_rock:obsidian_weapons",["book"]="tome_of_rock",["effects"]={{["kind"]="unit_stat",["stat"]="attack",["amount"]=2,["target"]={["attackType"]="pierce"}}},["save_key"]="kbl_04d435e5463d23a86022"},{["id"]="tome_of_roots",["tier"]=1,["affinities"]={"nature"},["research"]={"tome_of_roots:healing_roots","tome_of_roots:blight_blades","tome_of_roots:summon_entwined_thrall","tome_of_roots:vine_prison","tome_of_roots:poison_arrows"},["effects"]={{["kind"]="hero_percent",["stat"]="battle_gold",["amount"]=5}},["save_key"]="kbl_02aaeec61feef6bd2ba7"},{["id"]="tome_of_roots:healing_roots",["book"]="tome_of_roots",["effects"]={{["kind"]="combat_heal",["amount"]=20,["trigger"]="turn_start",["selection"]="acting_unit",["target"]={["units"]={"kingthorn","thorn","thorn_warrior","ent","ent2","satyr"}}}},["save_key"]="kbl_5bd55ffbc2a74eec71b5"},{["id"]="tome_of_roots:blight_blades",["book"]="tome_of_roots",["effects"]={{["kind"]="proc",["status"]="poison",["chance"]=2,["trigger"]="attack",["target"]={["attackType"]="normal"}}},["save_key"]="kbl_355da0ad4fcc9282dfe0"},{["id"]="tome_of_roots:summon_entwined_thrall",["book"]="tome_of_roots",["effects"]={{["kind"]="special_spell",["spellId"]="spell_kbtome_root_servant",["baseSpellId"]="spell_animal_call",["unitPool"]={"kingthorn","thorn","thorn_warrior","ent","ent2","satyr"},["selection"]="random_within_leadership"}},["save_key"]="kbl_053f00f79d48ee4c3353"},{["id"]="tome_of_roots:vine_prison",["book"]="tome_of_roots",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_slow",["amount"]=1}},["save_key"]="kbl_25d0972cc31dd0d11b27"},{["id"]="tome_of_roots:poison_arrows",["book"]="tome_of_roots",["effects"]={{["kind"]="proc",["status"]="poison",["chance"]=2,["trigger"]="attack",["target"]={["attackType"]="pierce"}}},["save_key"]="kbl_b407cbbe70e1e5ed8dce"},{["id"]="tome_of_sanctuary",["tier"]=3,["affinities"]={"order"},["research"]={"tome_of_sanctuary:consecrated_domain","tome_of_sanctuary:anointed_people","tome_of_sanctuary:keeper_s_mark","tome_of_sanctuary:salvation","tome_of_sanctuary:summon_light_spirit"},["effects"]={{["kind"]="hero_stat",["stat"]="defense",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_e6100e25ae051dde960e"},{["id"]="tome_of_sanctuary:consecrated_domain",["book"]="tome_of_sanctuary",["effects"]={},["save_key"]="kbl_21c237b37f097e019a49"},{["id"]="tome_of_sanctuary:anointed_people",["book"]="tome_of_sanctuary",["effects"]={},["save_key"]="kbl_dc0a86c2063d7913cbea"},{["id"]="tome_of_sanctuary:keeper_s_mark",["book"]="tome_of_sanctuary",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_divine_armor"}},["save_key"]="kbl_5038c508f2570ea0b20f"},{["id"]="tome_of_sanctuary:salvation",["book"]="tome_of_sanctuary",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_resurrection"}},["save_key"]="kbl_f6ecf1deec7f70a4a970"},{["id"]="tome_of_sanctuary:summon_light_spirit",["book"]="tome_of_sanctuary",["effects"]={},["save_key"]="kbl_85a3ddba81b05c677632"},{["id"]="tome_of_scrying",["tier"]=2,["affinities"]={"astral"},["research"]={"tome_of_scrying:mental_mark","tome_of_scrying:scry_enemy","tome_of_scrying:summon_watcher","tome_of_scrying:guided_projectiles"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=6,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_559424ea50bdb9acc8f4"},{["id"]="tome_of_scrying:mental_mark",["book"]="tome_of_scrying",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_defenseless"}},["save_key"]="kbl_dd08b92ab8fbbcdc1b48"},{["id"]="tome_of_scrying:scry_enemy",["book"]="tome_of_scrying",["effects"]={},["save_key"]="kbl_736b6b703844e1fdce0d"},{["id"]="tome_of_scrying:summon_watcher",["book"]="tome_of_scrying",["effects"]={},["save_key"]="kbl_6aaec0f2b55b78408a3c"},{["id"]="tome_of_scrying:guided_projectiles",["book"]="tome_of_scrying",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_accuracy"}},["save_key"]="kbl_50d6bdd75e5521a4e203"},{["id"]="tome_of_severing",["tier"]=4,["affinities"]={"materium","shadow"},["research"]={"tome_of_severing:astral_severance","tome_of_severing:final_banishment","tome_of_severing:null_shield","tome_of_severing:conjure_spellward","tome_of_severing:disrupting_blades","tome_of_severing:severing_golem"},["effects"]={{["kind"]="hero_stat",["stat"]="intellect",["amount"]=2,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_ec586ca307a486453355"},{["id"]="tome_of_severing:astral_severance",["book"]="tome_of_severing",["effects"]={},["save_key"]="kbl_0b20e99cf7a5b1e1f349"},{["id"]="tome_of_severing:final_banishment",["book"]="tome_of_severing",["effects"]={},["save_key"]="kbl_37775d94f78cf7a79737"},{["id"]="tome_of_severing:null_shield",["book"]="tome_of_severing",["effects"]={},["save_key"]="kbl_a623a9f351acb8cab8d5"},{["id"]="tome_of_severing:conjure_spellward",["book"]="tome_of_severing",["effects"]={},["save_key"]="kbl_2eb8f75fd86a98fb5e31"},{["id"]="tome_of_severing:disrupting_blades",["book"]="tome_of_severing",["effects"]={},["save_key"]="kbl_1ed5c8221adad0fd8089"},{["id"]="tome_of_severing:severing_golem",["book"]="tome_of_severing",["effects"]={},["save_key"]="kbl_46a501b84c66d74aa530"},{["id"]="tome_of_shades",["tier"]=2,["affinities"]={"materium","shadow"},["research"]={"tome_of_shades:shade","tome_of_shades:shadow_weapons","tome_of_shades:living_shadows","tome_of_shades:rending_shadows"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=2,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_1544aac7fc29747b05ea"},{["id"]="tome_of_shades:shade",["book"]="tome_of_shades",["effects"]={},["save_key"]="kbl_e466a991f54bf2b3a84f"},{["id"]="tome_of_shades:shadow_weapons",["book"]="tome_of_shades",["effects"]={},["save_key"]="kbl_a0a5b158092e6adaaf1e"},{["id"]="tome_of_shades:living_shadows",["book"]="tome_of_shades",["effects"]={},["save_key"]="kbl_b09b645b942b540424e6"},{["id"]="tome_of_shades:rending_shadows",["book"]="tome_of_shades",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_ghost_sword"}},["save_key"]="kbl_362bd5dd8a08c5158157"},{["id"]="tome_of_souls",["tier"]=2,["affinities"]={"shadow"},["research"]={"tome_of_souls:soulbinders","tome_of_souls:soul_overflow","tome_of_souls:feast_of_souls","tome_of_souls:summon_banshee","tome_of_souls:bone_horror_reanimation"},["effects"]={{["kind"]="hero_percent",["stat"]="pet_experience",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_c8313edc7b580b8756c2"},{["id"]="tome_of_souls:soulbinders",["book"]="tome_of_souls",["effects"]={},["save_key"]="kbl_6cceff234edbeea71e09"},{["id"]="tome_of_souls:soul_overflow",["book"]="tome_of_souls",["effects"]={},["save_key"]="kbl_3159b086b10751d9c46c"},{["id"]="tome_of_souls:feast_of_souls",["book"]="tome_of_souls",["effects"]={},["save_key"]="kbl_f8c419e54056d78e20bc"},{["id"]="tome_of_souls:summon_banshee",["book"]="tome_of_souls",["effects"]={},["save_key"]="kbl_6d6dfe3c63c8d7f08ea6"},{["id"]="tome_of_souls:bone_horror_reanimation",["book"]="tome_of_souls",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_necromancy"}},["save_key"]="kbl_2aff996bf521b5adf476"},{["id"]="tome_of_subjugation",["tier"]=3,["affinities"]={"order"},["research"]={"tome_of_subjugation:final_ultimatum","tome_of_subjugation:subjugating_raid","tome_of_subjugation:tyrant_knight","tome_of_subjugation:intimidation_aura"},["effects"]={{["kind"]="hero_stat",["stat"]="leadership",["amount"]=200,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_9c0a6783f5c4b36d1344"},{["id"]="tome_of_subjugation:final_ultimatum",["book"]="tome_of_subjugation",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_hypnosis"}},["save_key"]="kbl_0d99f7b4b79dc5202884"},{["id"]="tome_of_subjugation:subjugating_raid",["book"]="tome_of_subjugation",["effects"]={},["save_key"]="kbl_a92012c1d113ed459db3"},{["id"]="tome_of_subjugation:tyrant_knight",["book"]="tome_of_subjugation",["effects"]={},["save_key"]="kbl_6c8186d41de8849b4b83"},{["id"]="tome_of_subjugation:intimidation_aura",["book"]="tome_of_subjugation",["effects"]={},["save_key"]="kbl_72413e33d69d83ffbc75"},{["id"]="tome_of_summoning",["tier"]=2,["affinities"]={"astral"},["research"]={"tome_of_summoning:arcane_restoration","tome_of_summoning:arcane_supercharge","tome_of_summoning:arcane_bond"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=6,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_fe95150dcdab30c829ba"},{["id"]="tome_of_summoning:arcane_restoration",["book"]="tome_of_summoning",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_magic_source"}},["save_key"]="kbl_87a33b488a50701e6c37"},{["id"]="tome_of_summoning:arcane_supercharge",["book"]="tome_of_summoning",["effects"]={},["save_key"]="kbl_ba604a6f0cb4ffd70c64"},{["id"]="tome_of_summoning:arcane_bond",["book"]="tome_of_summoning",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_phantom"}},["save_key"]="kbl_ecc754ebc4e20143e7bb"},{["id"]="tome_of_supremacy",["tier"]=4,["affinities"]={"order"},["research"]={"tome_of_supremacy:condemn_army","tome_of_supremacy:exemplar","tome_of_supremacy:anthem_of_victory","tome_of_supremacy:supreme_magic"},["effects"]={{["kind"]="hero_stat",["stat"]="leadership",["amount"]=700,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_60da65b1ccb7b47d687f"},{["id"]="tome_of_supremacy:condemn_army",["book"]="tome_of_supremacy",["effects"]={},["save_key"]="kbl_380505e299b8e5029a64"},{["id"]="tome_of_supremacy:exemplar",["book"]="tome_of_supremacy",["effects"]={},["save_key"]="kbl_72d70bd3a9a95a23701c"},{["id"]="tome_of_supremacy:anthem_of_victory",["book"]="tome_of_supremacy",["effects"]={},["save_key"]="kbl_c331ff7c494ac68e5eec"},{["id"]="tome_of_supremacy:supreme_magic",["book"]="tome_of_supremacy",["effects"]={},["save_key"]="kbl_07b7c4943d3c5f2032af"},{["id"]="tome_of_teleportation",["tier"]=3,["affinities"]={"astral"},["research"]={"tome_of_teleportation:summon_phase_beast","tome_of_teleportation:mass_recall","tome_of_teleportation:emergency_teleportation","tome_of_teleportation:phasing_enchantment"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=8,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_86f7646097f2246ca7e5"},{["id"]="tome_of_teleportation:summon_phase_beast",["book"]="tome_of_teleportation",["effects"]={},["save_key"]="kbl_201d5bf1e8d080c1c24a"},{["id"]="tome_of_teleportation:mass_recall",["book"]="tome_of_teleportation",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_time_return"}},["save_key"]="kbl_3308c56357f1dac79456"},{["id"]="tome_of_teleportation:emergency_teleportation",["book"]="tome_of_teleportation",["effects"]={},["save_key"]="kbl_a30abf80421204a859b4"},{["id"]="tome_of_teleportation:phasing_enchantment",["book"]="tome_of_teleportation",["effects"]={},["save_key"]="kbl_b1db0e0f4565aceae978"},{["id"]="tome_of_terramancy",["tier"]=3,["affinities"]={"materium"},["research"]={"tome_of_terramancy:crushing_earth","tome_of_terramancy:earth_shatter","tome_of_terramancy:seismic_shock","tome_of_terramancy:tremor_ritual"},["effects"]={{["kind"]="hero_stat",["stat"]="defense",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_f5cad54f50981ca2c865"},{["id"]="tome_of_terramancy:crushing_earth",["book"]="tome_of_terramancy",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_rockfall"}},["save_key"]="kbl_5ec7023b5d924d2c3053"},{["id"]="tome_of_terramancy:earth_shatter",["book"]="tome_of_terramancy",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_quake"}},["save_key"]="kbl_928d27fb11683eb899a9"},{["id"]="tome_of_terramancy:seismic_shock",["book"]="tome_of_terramancy",["effects"]={},["save_key"]="kbl_f6728a6675ed2b7a5e11"},{["id"]="tome_of_terramancy:tremor_ritual",["book"]="tome_of_terramancy",["effects"]={},["save_key"]="kbl_b1a78a9180384a922d22"},{["id"]="tome_of_the_arch_mage",["tier"]=5,["affinities"]={"astral"},["research"]={"tome_of_the_arch_mage:time_stop","tome_of_the_arch_mage:astral_travel","tome_of_the_arch_mage:cosmic_overdrive","tome_of_the_arch_mage:disruption_wave"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=40,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_5cea3c9b34339945c1eb"},{["id"]="tome_of_the_arch_mage:time_stop",["book"]="tome_of_the_arch_mage",["effects"]={},["save_key"]="kbl_d762d7d2b1e6dc1f0534"},{["id"]="tome_of_the_arch_mage:astral_travel",["book"]="tome_of_the_arch_mage",["effects"]={},["save_key"]="kbl_d606e3e618e249969797"},{["id"]="tome_of_the_arch_mage:cosmic_overdrive",["book"]="tome_of_the_arch_mage",["effects"]={},["save_key"]="kbl_c8430084b3bd648c9418"},{["id"]="tome_of_the_arch_mage:disruption_wave",["book"]="tome_of_the_arch_mage",["effects"]={},["save_key"]="kbl_1ca18158798a7e51a6ff"},{["id"]="tome_of_the_archon",["tier"]=4,["affinities"]={"order"},["research"]={"tome_of_the_archon:holy_aura","tome_of_the_archon:celestial_guardians","tome_of_the_archon:ascended_rebirth","tome_of_the_archon:pure_soul","tome_of_the_archon:summon_astra"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=10,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_3e45b1908d85eb3b5338"},{["id"]="tome_of_the_archon:holy_aura",["book"]="tome_of_the_archon",["effects"]={},["save_key"]="kbl_538dc1cee4c418388952"},{["id"]="tome_of_the_archon:celestial_guardians",["book"]="tome_of_the_archon",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_angel_avenger"}},["save_key"]="kbl_664047e5dd116bfbd181"},{["id"]="tome_of_the_archon:ascended_rebirth",["book"]="tome_of_the_archon",["effects"]={},["save_key"]="kbl_f29300a5944946dd3eb7"},{["id"]="tome_of_the_archon:pure_soul",["book"]="tome_of_the_archon",["effects"]={},["save_key"]="kbl_0cfaac96408b7a95a2ad"},{["id"]="tome_of_the_archon:summon_astra",["book"]="tome_of_the_archon",["effects"]={},["save_key"]="kbl_37d4a1fd1be6623682f6"},{["id"]="tome_of_the_astral_mirror",["tier"]=4,["affinities"]={"astral"},["research"]={"tome_of_the_astral_mirror:summon_mirror_mimic","tome_of_the_astral_mirror:astral_revelation","tome_of_the_astral_mirror:summon_astral_reflections","tome_of_the_astral_mirror:mirror_veil"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=10,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_4336d7fd617817ba5df6"},{["id"]="tome_of_the_astral_mirror:summon_mirror_mimic",["book"]="tome_of_the_astral_mirror",["effects"]={},["save_key"]="kbl_4ec205d0f54d1e926eb8"},{["id"]="tome_of_the_astral_mirror:astral_revelation",["book"]="tome_of_the_astral_mirror",["effects"]={},["save_key"]="kbl_86f0e93d02b7bbbe71c0"},{["id"]="tome_of_the_astral_mirror:summon_astral_reflections",["book"]="tome_of_the_astral_mirror",["effects"]={},["save_key"]="kbl_d4899f698c7375d61c24"},{["id"]="tome_of_the_astral_mirror:mirror_veil",["book"]="tome_of_the_astral_mirror",["effects"]={},["save_key"]="kbl_484ef6aaa3d29a18a978"},{["id"]="tome_of_the_beacon",["tier"]=2,["affinities"]={"order"},["research"]={"tome_of_the_beacon:conjure_divine_beacon","tome_of_the_beacon:covenant_of_the_faith","tome_of_the_beacon:summon_blessed_soul","tome_of_the_beacon:mighty_meek","tome_of_the_beacon:chaplain"},["effects"]={{["kind"]="hero_stat",["stat"]="leadership",["amount"]=100,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_dac5a5118a99cb740fd6"},{["id"]="tome_of_the_beacon:conjure_divine_beacon",["book"]="tome_of_the_beacon",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_target"}},["save_key"]="kbl_d2968f86d3caf44fc6b0"},{["id"]="tome_of_the_beacon:covenant_of_the_faith",["book"]="tome_of_the_beacon",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_bless"}},["save_key"]="kbl_0212070f0c8ea41a7f2c"},{["id"]="tome_of_the_beacon:summon_blessed_soul",["book"]="tome_of_the_beacon",["effects"]={},["save_key"]="kbl_742c320484e5237e7a64"},{["id"]="tome_of_the_beacon:mighty_meek",["book"]="tome_of_the_beacon",["effects"]={},["save_key"]="kbl_00224fe1869ac91770bd"},{["id"]="tome_of_the_beacon:chaplain",["book"]="tome_of_the_beacon",["effects"]={},["save_key"]="kbl_75ba48fa203149b8ba4a"},{["id"]="tome_of_the_blood_rite",["tier"]=1,["affinities"]={"chaos","shadow"},["research"]={"tome_of_the_blood_rite:rite_of_bloodletting","tome_of_the_blood_rite:rite_of_life_leeching","tome_of_the_blood_rite:blood_drinking_blades","tome_of_the_blood_rite:flesh_carved_runes","tome_of_the_blood_rite:sanguine_focus"},["effects"]={{["kind"]="hero_stat",["stat"]="rage",["amount"]=2},{["kind"]="hero_stat",["stat"]="mana",["amount"]=2}},["save_key"]="kbl_ce58a03d91a650cca7b5"},{["id"]="tome_of_the_blood_rite:rite_of_bloodletting",["book"]="tome_of_the_blood_rite",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_sacrifice",["amount"]=1}},["save_key"]="kbl_a5f90243e6b9c5d22d6b"},{["id"]="tome_of_the_blood_rite:rite_of_life_leeching",["book"]="tome_of_the_blood_rite",["effects"]={{["kind"]="combat_heal",["amount"]=5,["percentOf"]="unit_hp",["trigger"]="after_attack",["selection"]="acting_unit",["target"]={["races"]={"demon"},["orUnits"]={"vampire","vampire2","bat","bat2"}}}},["save_key"]="kbl_f22b326fee3337be1334"},{["id"]="tome_of_the_blood_rite:blood_drinking_blades",["book"]="tome_of_the_blood_rite",["effects"]={{["kind"]="unit_stat",["stat"]="attack",["amount"]=3,["target"]={["units"]={"demon","demon2","nc_chaosorcrange","vampire","vampire2","bat","bat2","assassin"}}}},["save_key"]="kbl_fd122129a8082933f010"},{["id"]="tome_of_the_blood_rite:flesh_carved_runes",["book"]="tome_of_the_blood_rite",["effects"]={{["kind"]="hero_stat",["stat"]="rage",["amount"]=10},{["kind"]="unit_stat",["stat"]="adrenaline_max",["amount"]=10,["target"]={}}},["save_key"]="kbl_fff70d673dda369bbdc3"},{["id"]="tome_of_the_blood_rite:sanguine_focus",["book"]="tome_of_the_blood_rite",["effects"]={{["kind"]="unit_stat",["stat"]="hp",["amount"]=2,["target"]={["armorType"]="unarmored"}}},["save_key"]="kbl_538b01ec94668b5628b6"},{["id"]="tome_of_the_chaos_lord",["tier"]=5,["affinities"]={"chaos"},["research"]={"tome_of_the_chaos_lord:call_forth_avatar_of_chaos","tome_of_the_chaos_lord:demonic_onslaught","tome_of_the_chaos_lord:incite_rebellion","tome_of_the_chaos_lord:demonic_siphon"},["effects"]={{["kind"]="hero_stat",["stat"]="rage",["amount"]=60,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_0a67c7e320c085f70286"},{["id"]="tome_of_the_chaos_lord:call_forth_avatar_of_chaos",["book"]="tome_of_the_chaos_lord",["effects"]={},["save_key"]="kbl_20b4a33570baf7ad074b"},{["id"]="tome_of_the_chaos_lord:demonic_onslaught",["book"]="tome_of_the_chaos_lord",["effects"]={},["save_key"]="kbl_7a3d8717db7af226929b"},{["id"]="tome_of_the_chaos_lord:incite_rebellion",["book"]="tome_of_the_chaos_lord",["effects"]={},["save_key"]="kbl_f79d9fb974133a5ab726"},{["id"]="tome_of_the_chaos_lord:demonic_siphon",["book"]="tome_of_the_chaos_lord",["effects"]={},["save_key"]="kbl_cf8d78e192f4dd7c8690"},{["id"]="tome_of_the_cleansing_flame",["tier"]=3,["affinities"]={"order","chaos"},["research"]={"tome_of_the_cleansing_flame:pureflame_staves","tome_of_the_cleansing_flame:zealous_ignition","tome_of_the_cleansing_flame:consecrating_firestorm","tome_of_the_cleansing_flame:flame_blessed_champions","tome_of_the_cleansing_flame:pyre_templar"},["effects"]={{["kind"]="hero_stat",["stat"]="attack",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_7a0d38a6ba2c996c5446"},{["id"]="tome_of_the_cleansing_flame:pureflame_staves",["book"]="tome_of_the_cleansing_flame",["effects"]={},["save_key"]="kbl_8162b28fc9c3e4018944"},{["id"]="tome_of_the_cleansing_flame:zealous_ignition",["book"]="tome_of_the_cleansing_flame",["effects"]={},["save_key"]="kbl_8875cf64fd7ffd505969"},{["id"]="tome_of_the_cleansing_flame:consecrating_firestorm",["book"]="tome_of_the_cleansing_flame",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_fire_rain"}},["save_key"]="kbl_4d1e20e86be57a303594"},{["id"]="tome_of_the_cleansing_flame:flame_blessed_champions",["book"]="tome_of_the_cleansing_flame",["effects"]={},["save_key"]="kbl_3b06f1eb5d9b4b800fe7"},{["id"]="tome_of_the_cleansing_flame:pyre_templar",["book"]="tome_of_the_cleansing_flame",["effects"]={},["save_key"]="kbl_165b4a1755fe654d4972"},{["id"]="tome_of_the_cold_dark",["tier"]=3,["affinities"]={"shadow"},["research"]={"tome_of_the_cold_dark:flash_freeze","tome_of_the_cold_dark:veil_of_darkness","tome_of_the_cold_dark:summon_snow_spirit","tome_of_the_cold_dark:marching_winter","tome_of_the_cold_dark:frostling_transformation"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_a31b62df6ea584e7db38"},{["id"]="tome_of_the_cold_dark:flash_freeze",["book"]="tome_of_the_cold_dark",["effects"]={},["save_key"]="kbl_939ed25ddd72cc813d2b"},{["id"]="tome_of_the_cold_dark:veil_of_darkness",["book"]="tome_of_the_cold_dark",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_orb"}},["save_key"]="kbl_62123a67f759bf4d6872"},{["id"]="tome_of_the_cold_dark:summon_snow_spirit",["book"]="tome_of_the_cold_dark",["effects"]={},["save_key"]="kbl_72c718bcf602ef94e38e"},{["id"]="tome_of_the_cold_dark:marching_winter",["book"]="tome_of_the_cold_dark",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_ice_serpent"}},["save_key"]="kbl_8491f1d8988019462b2b"},{["id"]="tome_of_the_cold_dark:frostling_transformation",["book"]="tome_of_the_cold_dark",["effects"]={},["save_key"]="kbl_7155f402d1a159e8255e"},{["id"]="tome_of_the_construct",["tier"]=2,["affinities"]={"materium","order"},["research"]={"tome_of_the_construct:cascading_command_defend","tome_of_the_construct:cascading_command_reposition","tome_of_the_construct:bronze_golem","tome_of_the_construct:compounding_defense","tome_of_the_construct:linked_minds"},["effects"]={{["kind"]="hero_percent",["stat"]="battle_gold",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_a273a68a21016ec02ac5"},{["id"]="tome_of_the_construct:cascading_command_defend",["book"]="tome_of_the_construct",["effects"]={},["save_key"]="kbl_accbb8ed31fcbd6a860a"},{["id"]="tome_of_the_construct:cascading_command_reposition",["book"]="tome_of_the_construct",["effects"]={},["save_key"]="kbl_18473ce6b5a8c336d592"},{["id"]="tome_of_the_construct:bronze_golem",["book"]="tome_of_the_construct",["effects"]={},["save_key"]="kbl_70a8464b704e1a83523b"},{["id"]="tome_of_the_construct:compounding_defense",["book"]="tome_of_the_construct",["effects"]={},["save_key"]="kbl_0399950c808740ae7cf9"},{["id"]="tome_of_the_construct:linked_minds",["book"]="tome_of_the_construct",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_gizmo"}},["save_key"]="kbl_5a61bebeb2b6a2ee6d6a"},{["id"]="tome_of_the_cosmos",["tier"]=5,["affinities"]={"astral","shadow","chaos","nature","materium","order"},["research"]={"tome_of_the_cosmos:summon_avatar_of_the_cosmos","tome_of_the_cosmos:cosmos_awakening","tome_of_the_cosmos:prismatic_balance"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"},{["kind"]="hero_stat",["stat"]="rage",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"},{["kind"]="hero_stat",["stat"]="attack",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"},{["kind"]="hero_stat",["stat"]="defense",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"},{["kind"]="hero_stat",["stat"]="intellect",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"},{["kind"]="hero_percent",["stat"]="hero_experience",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"},{["kind"]="hero_percent",["stat"]="pet_experience",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"},{["kind"]="hero_percent",["stat"]="battle_gold",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"},{["kind"]="hero_stat",["stat"]="leadership",["amount"]=200,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_e2f8723bf640f348c06b"},{["id"]="tome_of_the_cosmos:summon_avatar_of_the_cosmos",["book"]="tome_of_the_cosmos",["effects"]={},["save_key"]="kbl_a694694e6b72d65263c3"},{["id"]="tome_of_the_cosmos:cosmos_awakening",["book"]="tome_of_the_cosmos",["effects"]={},["save_key"]="kbl_03aa90d8c9e666abb747"},{["id"]="tome_of_the_cosmos:prismatic_balance",["book"]="tome_of_the_cosmos",["effects"]={},["save_key"]="kbl_25771544e52b2f500f74"},{["id"]="tome_of_the_creator",["tier"]=5,["affinities"]={"materium"},["research"]={"tome_of_the_creator:call_the_titan_of_the_earth","tome_of_the_creator:tectonic_shatter","tome_of_the_creator:create_earthshatter_engines","tome_of_the_creator:shaper_s_touch"},["effects"]={{["kind"]="hero_stat",["stat"]="defense",["amount"]=15,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_7001bba493a0856839ba"},{["id"]="tome_of_the_creator:call_the_titan_of_the_earth",["book"]="tome_of_the_creator",["effects"]={},["save_key"]="kbl_bd59a83240c71423fd18"},{["id"]="tome_of_the_creator:tectonic_shatter",["book"]="tome_of_the_creator",["effects"]={},["save_key"]="kbl_46114698885e34959e06"},{["id"]="tome_of_the_creator:create_earthshatter_engines",["book"]="tome_of_the_creator",["effects"]={},["save_key"]="kbl_c315c077efb35fa0afa8"},{["id"]="tome_of_the_creator:shaper_s_touch",["book"]="tome_of_the_creator",["effects"]={},["save_key"]="kbl_6088a70ce346dc4ab66a"},{["id"]="tome_of_the_crimson_reign",["tier"]=4,["affinities"]={"chaos","shadow"},["research"]={"tome_of_the_crimson_reign:tears_of_the_crimson_sovereign","tome_of_the_crimson_reign:mantle_of_the_blood_noble","tome_of_the_crimson_reign:gift_of_the_old_blood","tome_of_the_crimson_reign:summon_blood_exarch"},["effects"]={{["kind"]="hero_stat",["stat"]="leadership",["amount"]=350,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_28b71e9e8d0a5501df1e"},{["id"]="tome_of_the_crimson_reign:tears_of_the_crimson_sovereign",["book"]="tome_of_the_crimson_reign",["effects"]={},["save_key"]="kbl_1842859652850271b217"},{["id"]="tome_of_the_crimson_reign:mantle_of_the_blood_noble",["book"]="tome_of_the_crimson_reign",["effects"]={},["save_key"]="kbl_15719e9952dad507fb2d"},{["id"]="tome_of_the_crimson_reign:gift_of_the_old_blood",["book"]="tome_of_the_crimson_reign",["effects"]={},["save_key"]="kbl_60ad04bded9b057d385b"},{["id"]="tome_of_the_crimson_reign:summon_blood_exarch",["book"]="tome_of_the_crimson_reign",["effects"]={},["save_key"]="kbl_aa5fe900ebafb7c604cd"},{["id"]="tome_of_the_crucible",["tier"]=4,["affinities"]={"materium"},["research"]={"tome_of_the_crucible:lava_burst","tome_of_the_crucible:pyroclastic_eruption","tome_of_the_crucible:meteor_shower","tome_of_the_crucible:meteor_imbuement"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=10,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_613016e95d63f1128d9a"},{["id"]="tome_of_the_crucible:lava_burst",["book"]="tome_of_the_crucible",["effects"]={},["save_key"]="kbl_4cee05c9c342f17a6510"},{["id"]="tome_of_the_crucible:pyroclastic_eruption",["book"]="tome_of_the_crucible",["effects"]={},["save_key"]="kbl_f43a852d54e16d2a6b95"},{["id"]="tome_of_the_crucible:meteor_shower",["book"]="tome_of_the_crucible",["effects"]={},["save_key"]="kbl_70e3252be3f704f6929e"},{["id"]="tome_of_the_crucible:meteor_imbuement",["book"]="tome_of_the_crucible",["effects"]={},["save_key"]="kbl_1cf4900fa7cf7c7f19d0"},{["id"]="tome_of_the_demon_gate",["tier"]=4,["affinities"]={"chaos"},["research"]={"tome_of_the_demon_gate:sacrificial_slaughter","tome_of_the_demon_gate:demonic_summoning","tome_of_the_demon_gate:fight_for_power","tome_of_the_demon_gate:gremlin_ambushers","tome_of_the_demon_gate:demonkin","tome_of_the_demon_gate:summon_balor"},["effects"]={{["kind"]="hero_stat",["stat"]="rage",["amount"]=6,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_6924647a2a5a3a94a1f6"},{["id"]="tome_of_the_demon_gate:sacrificial_slaughter",["book"]="tome_of_the_demon_gate",["effects"]={},["save_key"]="kbl_3b72790e3f153baf0f7a"},{["id"]="tome_of_the_demon_gate:demonic_summoning",["book"]="tome_of_the_demon_gate",["effects"]={},["save_key"]="kbl_3c95a5475ff405dbc47f"},{["id"]="tome_of_the_demon_gate:fight_for_power",["book"]="tome_of_the_demon_gate",["effects"]={},["save_key"]="kbl_92e399daaa59982be783"},{["id"]="tome_of_the_demon_gate:gremlin_ambushers",["book"]="tome_of_the_demon_gate",["effects"]={},["save_key"]="kbl_762804628d9fd92c450e"},{["id"]="tome_of_the_demon_gate:demonkin",["book"]="tome_of_the_demon_gate",["effects"]={},["save_key"]="kbl_de4ae57c691ac39c042d"},{["id"]="tome_of_the_demon_gate:summon_balor",["book"]="tome_of_the_demon_gate",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_inferno_dragon"}},["save_key"]="kbl_a4b06373d7fda85e377f"},{["id"]="tome_of_the_doomherald",["tier"]=2,["affinities"]={"shadow"},["research"]={"tome_of_the_doomherald:cause_despair","tome_of_the_doomherald:prelude_of_doom","tome_of_the_doomherald:summon_corrupt_soul","tome_of_the_doomherald:cruel_weaponry","tome_of_the_doomherald:joy_siphoners"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=2,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_ac98b29265b0744ae309"},{["id"]="tome_of_the_doomherald:cause_despair",["book"]="tome_of_the_doomherald",["effects"]={},["save_key"]="kbl_636ab7f8bc4cd51d44c4"},{["id"]="tome_of_the_doomherald:prelude_of_doom",["book"]="tome_of_the_doomherald",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_scare"}},["save_key"]="kbl_fa87a469ea3cefb21efb"},{["id"]="tome_of_the_doomherald:summon_corrupt_soul",["book"]="tome_of_the_doomherald",["effects"]={},["save_key"]="kbl_33592f744984a8b513f7"},{["id"]="tome_of_the_doomherald:cruel_weaponry",["book"]="tome_of_the_doomherald",["effects"]={},["save_key"]="kbl_3cc5c08f556992763f55"},{["id"]="tome_of_the_doomherald:joy_siphoners",["book"]="tome_of_the_doomherald",["effects"]={},["save_key"]="kbl_2ae55a5920635bc62099"},{["id"]="tome_of_the_dreadnought",["tier"]=3,["affinities"]={"materium","chaos"},["research"]={"tome_of_the_dreadnought:warding_metals","tome_of_the_dreadnought:construct_great_bombard","tome_of_the_dreadnought:tuning_kits"},["effects"]={{["kind"]="hero_stat",["stat"]="attack",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_a739d596b6f2f812daca"},{["id"]="tome_of_the_dreadnought:warding_metals",["book"]="tome_of_the_dreadnought",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_armor"}},["save_key"]="kbl_8ec31848addd39b5151c"},{["id"]="tome_of_the_dreadnought:construct_great_bombard",["book"]="tome_of_the_dreadnought",["effects"]={},["save_key"]="kbl_034163d59f13440f3e80"},{["id"]="tome_of_the_dreadnought:tuning_kits",["book"]="tome_of_the_dreadnought",["effects"]={},["save_key"]="kbl_149a4e3f333ab65ba6b0"},{["id"]="tome_of_the_dungeon_depths",["tier"]=2,["affinities"]={"materium"},["research"]={"tome_of_the_dungeon_depths:raiders_of_the_deep","tome_of_the_dungeon_depths:dungeon_hazard","tome_of_the_dungeon_depths:underground_discipline"},["effects"]={{["kind"]="hero_stat",["stat"]="defense",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_47133ed9a05fdc7ba971"},{["id"]="tome_of_the_dungeon_depths:raiders_of_the_deep",["book"]="tome_of_the_dungeon_depths",["effects"]={},["save_key"]="kbl_7cd6abfb6197d586f637"},{["id"]="tome_of_the_dungeon_depths:dungeon_hazard",["book"]="tome_of_the_dungeon_depths",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_trap"}},["save_key"]="kbl_74db2fe06948ae1f90fb"},{["id"]="tome_of_the_dungeon_depths:underground_discipline",["book"]="tome_of_the_dungeon_depths",["effects"]={},["save_key"]="kbl_5132375728b0cd03e54a"},{["id"]="tome_of_the_eternal_lord",["tier"]=5,["affinities"]={"shadow"},["research"]={"tome_of_the_eternal_lord:withering_mist","tome_of_the_eternal_lord:raise_undead_army","tome_of_the_eternal_lord:true_death_magic","tome_of_the_eternal_lord:battlefield_reanimation"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=20,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_a4961e06e7d0a0dd61e5"},{["id"]="tome_of_the_eternal_lord:withering_mist",["book"]="tome_of_the_eternal_lord",["effects"]={},["save_key"]="kbl_8d6cfa17b87fd5af4d41"},{["id"]="tome_of_the_eternal_lord:raise_undead_army",["book"]="tome_of_the_eternal_lord",["effects"]={},["save_key"]="kbl_6497cbd61ee3461b5e87"},{["id"]="tome_of_the_eternal_lord:true_death_magic",["book"]="tome_of_the_eternal_lord",["effects"]={},["save_key"]="kbl_5aea34325f1279aed55b"},{["id"]="tome_of_the_eternal_lord:battlefield_reanimation",["book"]="tome_of_the_eternal_lord",["effects"]={},["save_key"]="kbl_320ff22c671f7ad536e4"},{["id"]="tome_of_the_god_emperor",["tier"]=5,["affinities"]={"order"},["research"]={"tome_of_the_god_emperor:exalted_champion","tome_of_the_god_emperor:divine_protection","tome_of_the_god_emperor:wrath_of_the_emperor","tome_of_the_god_emperor:mass_revive"},["effects"]={{["kind"]="hero_stat",["stat"]="leadership",["amount"]=4000,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_618a93281cf9f42b2397"},{["id"]="tome_of_the_god_emperor:exalted_champion",["book"]="tome_of_the_god_emperor",["effects"]={},["save_key"]="kbl_063f6a3b54763c646d8c"},{["id"]="tome_of_the_god_emperor:divine_protection",["book"]="tome_of_the_god_emperor",["effects"]={},["save_key"]="kbl_8add62f895c549f02bcd"},{["id"]="tome_of_the_god_emperor:wrath_of_the_emperor",["book"]="tome_of_the_god_emperor",["effects"]={},["save_key"]="kbl_65fb1a1e8f9360a6c33b"},{["id"]="tome_of_the_god_emperor:mass_revive",["book"]="tome_of_the_god_emperor",["effects"]={},["save_key"]="kbl_ee9b5608d8fad5ecaf0e"},{["id"]="tome_of_the_goddess_of_nature",["tier"]=5,["affinities"]={"nature"},["research"]={"tome_of_the_goddess_of_nature:forest_awareness","tome_of_the_goddess_of_nature:force_of_nature","tome_of_the_goddess_of_nature:mass_rejuvenation"},["effects"]={{["kind"]="hero_percent",["stat"]="hero_experience",["amount"]=20,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"},{["kind"]="hero_percent",["stat"]="pet_experience",["amount"]=20,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_90418831f957ea32671e"},{["id"]="tome_of_the_goddess_of_nature:forest_awareness",["book"]="tome_of_the_goddess_of_nature",["effects"]={},["save_key"]="kbl_0ee952753b9e5eab11b5"},{["id"]="tome_of_the_goddess_of_nature:force_of_nature",["book"]="tome_of_the_goddess_of_nature",["effects"]={},["save_key"]="kbl_7fc0e07fe6a1dd1e61ed"},{["id"]="tome_of_the_goddess_of_nature:mass_rejuvenation",["book"]="tome_of_the_goddess_of_nature",["effects"]={},["save_key"]="kbl_11065c40e6a066e1c45e"},{["id"]="tome_of_the_great_transformation",["tier"]=3,["affinities"]={"shadow"},["research"]={"tome_of_the_great_transformation:desecrate_structure","tome_of_the_great_transformation:domain_of_death","tome_of_the_great_transformation:fetid_legion","tome_of_the_great_transformation:wightborn","tome_of_the_great_transformation:bone_dragon_reanimation"},["effects"]={{["kind"]="hero_stat",["stat"]="leadership",["amount"]=200,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_d7dc8acd08f39b899839"},{["id"]="tome_of_the_great_transformation:desecrate_structure",["book"]="tome_of_the_great_transformation",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_plague"}},["save_key"]="kbl_a2be249b5eec724d7a25"},{["id"]="tome_of_the_great_transformation:domain_of_death",["book"]="tome_of_the_great_transformation",["effects"]={},["save_key"]="kbl_6c73856653ffe9f0a913"},{["id"]="tome_of_the_great_transformation:fetid_legion",["book"]="tome_of_the_great_transformation",["effects"]={},["save_key"]="kbl_e4c6894fe4312809d290"},{["id"]="tome_of_the_great_transformation:wightborn",["book"]="tome_of_the_great_transformation",["effects"]={},["save_key"]="kbl_bbf36258220080c95778"},{["id"]="tome_of_the_great_transformation:bone_dragon_reanimation",["book"]="tome_of_the_great_transformation",["effects"]={},["save_key"]="kbl_190445f2c5ff853bd854"},{["id"]="tome_of_the_horde",["tier"]=1,["affinities"]={"chaos"},["research"]={"tome_of_the_horde:fury_of_the_horde","tome_of_the_horde:unleash_the_war_hounds","tome_of_the_horde:spawnkin","tome_of_the_horde:blaze_of_the_horde","tome_of_the_horde:summon_irregulars"},["effects"]={{["kind"]="hero_stat",["stat"]="rage",["amount"]=5}},["save_key"]="kbl_ee2f43f98b4fd4009a7c"},{["id"]="tome_of_the_horde:fury_of_the_horde",["book"]="tome_of_the_horde",["effects"]={{["kind"]="unit_stat",["stat"]="attack",["amount"]=1,["target"]={["races"]={"orc"}}},{["kind"]="unit_stat",["stat"]="defense",["amount"]=1,["target"]={["races"]={"orc"}}}},["save_key"]="kbl_0d194b81f50eb7d23f4d"},{["id"]="tome_of_the_horde:unleash_the_war_hounds",["book"]="tome_of_the_horde",["effects"]={{["kind"]="unit_stat",["stat"]="hp",["amount"]=10,["target"]={["units"]={"orc_hunter","nc_wolfrider"}}},{["kind"]="unit_stat",["stat"]="damage",["amount"]=3,["target"]={["units"]={"orc_hunter","nc_wolfrider"}}}},["save_key"]="kbl_0245b053c5f154195960"},{["id"]="tome_of_the_horde:spawnkin",["book"]="tome_of_the_horde",["effects"]={{["kind"]="unit_stat",["stat"]="initiative",["amount"]=1,["target"]={["units"]={"goblin","goblin2","goblin_shaman","catapult"}}},{["kind"]="unit_stat",["stat"]="resistance_physical",["amount"]=5,["target"]={["units"]={"goblin","goblin2","goblin_shaman","catapult"}}}},["save_key"]="kbl_4bffc9a0950806f553f0"},{["id"]="tome_of_the_horde:blaze_of_the_horde",["book"]="tome_of_the_horde",["effects"]={{["kind"]="hero_percent",["stat"]="rage_gain",["amount"]=5},{["kind"]="spell_damage",["amount"]=5,["school"]="chaos"},{["kind"]="grant_spell",["spellId"]="spell_totem_adrenalin",["amount"]=1}},["save_key"]="kbl_0a644fa2151c528a9fae"},{["id"]="tome_of_the_horde:summon_irregulars",["book"]="tome_of_the_horde",["effects"]={{["kind"]="unit_stat",["stat"]="adrenaline_max",["amount"]=10,["target"]={["races"]={"orc"}}},{["kind"]="summon_power",["amount"]=5,["sources"]={"spell"}}},["save_key"]="kbl_3d795a63d08d3c95b63f"},{["id"]="tome_of_the_inquisition",["tier"]=2,["affinities"]={"order"},["research"]={"tome_of_the_inquisition:inquisitor","tome_of_the_inquisition:mass_condemnation","tome_of_the_inquisition:burden_of_guilt","tome_of_the_inquisition:inquisitor_s_mark","tome_of_the_inquisition:summon_lightbringer"},["effects"]={{["kind"]="hero_stat",["stat"]="intellect",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_191cde1544183772fce0"},{["id"]="tome_of_the_inquisition:inquisitor",["book"]="tome_of_the_inquisition",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_demon_slayer"}},["save_key"]="kbl_3af312541aa57fc7f3a8"},{["id"]="tome_of_the_inquisition:mass_condemnation",["book"]="tome_of_the_inquisition",["effects"]={},["save_key"]="kbl_94e532ed4bf231c3cb5a"},{["id"]="tome_of_the_inquisition:burden_of_guilt",["book"]="tome_of_the_inquisition",["effects"]={},["save_key"]="kbl_63080b4e6b868f9f0eea"},{["id"]="tome_of_the_inquisition:inquisitor_s_mark",["book"]="tome_of_the_inquisition",["effects"]={},["save_key"]="kbl_4ee9a469ca6d3bf731da"},{["id"]="tome_of_the_inquisition:summon_lightbringer",["book"]="tome_of_the_inquisition",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_exorcism"}},["save_key"]="kbl_d283d190906263222583"},{["id"]="tome_of_the_reaper",["tier"]=4,["affinities"]={"shadow"},["research"]={"tome_of_the_reaper:soul_siphon_ritual","tome_of_the_reaper:greater_reanimation","tome_of_the_reaper:harvest_population","tome_of_the_reaper:marked_for_death","tome_of_the_reaper:summon_reaper"},["effects"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=10,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_7ca82b665f8a585f1fd2"},{["id"]="tome_of_the_reaper:soul_siphon_ritual",["book"]="tome_of_the_reaper",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_souldrain"}},["save_key"]="kbl_9d034c7078f8f6e5ce89"},{["id"]="tome_of_the_reaper:greater_reanimation",["book"]="tome_of_the_reaper",["effects"]={},["save_key"]="kbl_d9d7c76f3e9a0f8f77d3"},{["id"]="tome_of_the_reaper:harvest_population",["book"]="tome_of_the_reaper",["effects"]={},["save_key"]="kbl_2f62966e56e2e2516c79"},{["id"]="tome_of_the_reaper:marked_for_death",["book"]="tome_of_the_reaper",["effects"]={},["save_key"]="kbl_09a6bffd511a93124c95"},{["id"]="tome_of_the_reaper:summon_reaper",["book"]="tome_of_the_reaper",["effects"]={},["save_key"]="kbl_06ceefa222d7ab3b34de"},{["id"]="tome_of_the_revenant",["tier"]=4,["affinities"]={"order","shadow"},["research"]={"tome_of_the_revenant:unholy_champion","tome_of_the_revenant:revenant_whispers","tome_of_the_revenant:undead_resentment","tome_of_the_revenant:summon_fallen_angel"},["effects"]={{["kind"]="hero_stat",["stat"]="defense",["amount"]=2,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_5d142df958013f110562"},{["id"]="tome_of_the_revenant:unholy_champion",["book"]="tome_of_the_revenant",["effects"]={},["save_key"]="kbl_cfadf5409651a5083cc1"},{["id"]="tome_of_the_revenant:revenant_whispers",["book"]="tome_of_the_revenant",["effects"]={},["save_key"]="kbl_435a9f1ca0bd9537df43"},{["id"]="tome_of_the_revenant:undead_resentment",["book"]="tome_of_the_revenant",["effects"]={},["save_key"]="kbl_a8574342901471671662"},{["id"]="tome_of_the_revenant:summon_fallen_angel",["book"]="tome_of_the_revenant",["effects"]={},["save_key"]="kbl_4aef4d55d359983cd2ac"},{["id"]="tome_of_the_stormborne",["tier"]=4,["affinities"]={"nature","astral"},["research"]={"tome_of_the_stormborne:bounty_of_the_sea","tome_of_the_stormborne:downpour","tome_of_the_stormborne:lightning_storm","tome_of_the_stormborne:naga_transformation","tome_of_the_stormborne:stormbringer"},["effects"]={{["kind"]="status_chance",["status"]="shock",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=4,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_cbec7090287a3f471fbf"},{["id"]="tome_of_the_stormborne:bounty_of_the_sea",["book"]="tome_of_the_stormborne",["effects"]={},["save_key"]="kbl_e9f8779e9dfb667565d5"},{["id"]="tome_of_the_stormborne:downpour",["book"]="tome_of_the_stormborne",["effects"]={},["save_key"]="kbl_6b01f5798932cdadfdf3"},{["id"]="tome_of_the_stormborne:lightning_storm",["book"]="tome_of_the_stormborne",["effects"]={},["save_key"]="kbl_115593d733d2804009f5"},{["id"]="tome_of_the_stormborne:naga_transformation",["book"]="tome_of_the_stormborne",["effects"]={},["save_key"]="kbl_e26b5d544ac3c7967a4a"},{["id"]="tome_of_the_stormborne:stormbringer",["book"]="tome_of_the_stormborne",["effects"]={},["save_key"]="kbl_76cf97792f2705825c60"},{["id"]="tome_of_the_tentacle",["tier"]=1,["affinities"]={"shadow","astral"},["research"]={"tome_of_the_tentacle:constrictor","tome_of_the_tentacle:constricting_focus","tome_of_the_tentacle:retaliating_growths"},["effects"]={{["kind"]="hero_stat",["stat"]="intellect",["amount"]=1},{["kind"]="hero_stat",["stat"]="defense",["amount"]=1}},["save_key"]="kbl_368bb0538ca330ed5710"},{["id"]="tome_of_the_tentacle:constrictor",["book"]="tome_of_the_tentacle",["effects"]={{["kind"]="unit_stat",["stat"]="speed",["amount"]=1,["target"]={["units"]={"snake","snake_green","snake_royal","spider","spider_fire","spider_undead","spider_venom"}}}},["save_key"]="kbl_3e9575bc4d929d97ee74"},{["id"]="tome_of_the_tentacle:constricting_focus",["book"]="tome_of_the_tentacle",["effects"]={{["kind"]="special_spell",["spellId"]="spell_kbtome_tentacle",["baseSpellId"]="spell_slow",["amount"]=4,["duration"]=1}},["save_key"]="kbl_4ba3a70d26980aae0bc1"},{["id"]="tome_of_the_tentacle:retaliating_growths",["book"]="tome_of_the_tentacle",["effects"]={{["kind"]="hero_percent",["stat"]="hero_experience",["amount"]=5},{["kind"]="hero_stat",["stat"]="defense",["amount"]=2}},["save_key"]="kbl_511ae8a6c4695070247c"},{["id"]="tome_of_torment",["tier"]=3,["affinities"]={"shadow"},["research"]={"tome_of_torment:tormenting_imbuement","tome_of_torment:agonize","tome_of_torment:painbound","tome_of_torment:pain_bringer"},["effects"]={{["kind"]="hero_stat",["stat"]="attack",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_2e0b141d424da430665b"},{["id"]="tome_of_torment:tormenting_imbuement",["book"]="tome_of_torment",["effects"]={},["save_key"]="kbl_24a4e1d2e7f4b0aaaee0"},{["id"]="tome_of_torment:agonize",["book"]="tome_of_torment",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_smile_skull"}},["save_key"]="kbl_c06a2c1d13c15f5b4cbd"},{["id"]="tome_of_torment:painbound",["book"]="tome_of_torment",["effects"]={},["save_key"]="kbl_40d1a8a0166966b78351"},{["id"]="tome_of_torment:pain_bringer",["book"]="tome_of_torment",["effects"]={},["save_key"]="kbl_302f6cf6d5f43067a971"},{["id"]="tome_of_transmutation",["tier"]=3,["affinities"]={"materium"},["research"]={"tome_of_transmutation:melt_armor","tome_of_transmutation:transmuter","tome_of_transmutation:transmute_resources","tome_of_transmutation:adaptive_armor","tome_of_transmutation:steel_skin"},["effects"]={{["kind"]="hero_percent",["stat"]="battle_gold",["amount"]=4,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_a400b6de945888180a4f"},{["id"]="tome_of_transmutation:melt_armor",["book"]="tome_of_transmutation",["effects"]={},["save_key"]="kbl_36dbf1b80404dae96b06"},{["id"]="tome_of_transmutation:transmuter",["book"]="tome_of_transmutation",["effects"]={},["save_key"]="kbl_440a4f2e0700ee3fa505"},{["id"]="tome_of_transmutation:transmute_resources",["book"]="tome_of_transmutation",["effects"]={},["save_key"]="kbl_3bd1e30bb350109c93f1"},{["id"]="tome_of_transmutation:adaptive_armor",["book"]="tome_of_transmutation",["effects"]={},["save_key"]="kbl_cb73cf151ed9b17cba55"},{["id"]="tome_of_transmutation:steel_skin",["book"]="tome_of_transmutation",["effects"]={},["save_key"]="kbl_a6b599f3c986be9dde2f"},{["id"]="tome_of_vigor",["tier"]=3,["affinities"]={"nature"},["research"]={"tome_of_vigor:call_greater_animal","tome_of_vigor:totem_of_the_wild","tome_of_vigor:empowered_beasts","tome_of_vigor:supergrowth","tome_of_vigor:unleash_beast"},["effects"]={{["kind"]="hero_stat",["stat"]="leadership",["amount"]=200,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_b26b45f48250d9382763"},{["id"]="tome_of_vigor:call_greater_animal",["book"]="tome_of_vigor",["effects"]={},["save_key"]="kbl_ec4101f76886f3887254"},{["id"]="tome_of_vigor:totem_of_the_wild",["book"]="tome_of_vigor",["effects"]={},["save_key"]="kbl_b0371dce7aed6e4c3b99"},{["id"]="tome_of_vigor:empowered_beasts",["book"]="tome_of_vigor",["effects"]={},["save_key"]="kbl_0a8b2e32f304aa92d1b5"},{["id"]="tome_of_vigor:supergrowth",["book"]="tome_of_vigor",["effects"]={},["save_key"]="kbl_4ad412b6079923af031f"},{["id"]="tome_of_vigor:unleash_beast",["book"]="tome_of_vigor",["effects"]={},["save_key"]="kbl_06da4ea116eb4be8359c"},{["id"]="tome_of_virtue",["tier"]=2,["affinities"]={"order"},["research"]={"tome_of_virtue:heroic_stand","tome_of_virtue:virtuous_spirit","tome_of_virtue:summon_vigil","tome_of_virtue:paladin"},["effects"]={{["kind"]="hero_stat",["stat"]="defense",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_1b35246a4ad67a3c9b58"},{["id"]="tome_of_virtue:heroic_stand",["book"]="tome_of_virtue",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_reaction"}},["save_key"]="kbl_bb1c91352d37d8c94c1f"},{["id"]="tome_of_virtue:virtuous_spirit",["book"]="tome_of_virtue",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_pacifism"}},["save_key"]="kbl_ffea6b961b927403c9b6"},{["id"]="tome_of_virtue:summon_vigil",["book"]="tome_of_virtue",["effects"]={},["save_key"]="kbl_31c1185e2e03bc8372c3"},{["id"]="tome_of_virtue:paladin",["book"]="tome_of_virtue",["effects"]={},["save_key"]="kbl_c18b30798392e6c301d9"},{["id"]="tome_of_warding",["tier"]=1,["affinities"]={"astral"},["research"]={"tome_of_warding:staves_of_warding","tome_of_warding:mark_of_invulnerability","tome_of_warding:magical_wards","tome_of_warding:static_shield"},["effects"]={{["kind"]="hero_stat",["stat"]="defense",["amount"]=1},{["kind"]="hero_stat",["stat"]="leadership",["amount"]=15}},["save_key"]="kbl_0b650b270d1fa3042ae0"},{["id"]="tome_of_warding:staves_of_warding",["book"]="tome_of_warding",["effects"]={{["kind"]="unit_stat",["stat"]="defense",["amount"]=3,["target"]={["attackType"]="magic",["range"]="ranged"}}},["save_key"]="kbl_220d096fc2e523692ee9"},{["id"]="tome_of_warding:mark_of_invulnerability",["book"]="tome_of_warding",["effects"]={{["kind"]="unit_stat",["stat"]="resistance_physical",["amount"]=1,["target"]={}},{["kind"]="unit_stat",["stat"]="resistance_magic",["amount"]=1,["target"]={}},{["kind"]="unit_stat",["stat"]="resistance_fire",["amount"]=1,["target"]={}},{["kind"]="unit_stat",["stat"]="resistance_astral",["amount"]=1,["target"]={}}},["save_key"]="kbl_11b9eb8aaa13112c82f6"},{["id"]="tome_of_warding:magical_wards",["book"]="tome_of_warding",["effects"]={{["kind"]="hero_stat",["stat"]="mana_regen",["amount"]=1}},["save_key"]="kbl_69ca4f681e26d7067901"},{["id"]="tome_of_warding:static_shield",["book"]="tome_of_warding",["effects"]={{["kind"]="hero_stat",["stat"]="defense",["amount"]=2}},["save_key"]="kbl_62b50f8f118508ea86ab"},{["id"]="tome_of_winds",["tier"]=2,["affinities"]={"materium"},["research"]={"tome_of_winds:abducting_cyclone","tome_of_winds:dust_storm","tome_of_winds:favorable_winds","tome_of_winds:seeker_arrows"},["effects"]={{["kind"]="hero_percent",["stat"]="pet_experience",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers"}},["save_key"]="kbl_199c1bf003cb43b515d5"},{["id"]="tome_of_winds:abducting_cyclone",["book"]="tome_of_winds",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_teleport"}},["save_key"]="kbl_c21848c6ff758a339fca"},{["id"]="tome_of_winds:dust_storm",["book"]="tome_of_winds",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_blind"}},["save_key"]="kbl_62475e8e2ca6177cf4d8"},{["id"]="tome_of_winds:favorable_winds",["book"]="tome_of_winds",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_haste"}},["save_key"]="kbl_e3af800dcb82b371d055"},{["id"]="tome_of_winds:seeker_arrows",["book"]="tome_of_winds",["effects"]={{["kind"]="grant_spell",["spellId"]="spell_dragon_arrow"}},["save_key"]="kbl_38df2beb36006621a314"},{["id"]="tome_of_zeal",["tier"]=1,["affinities"]={"order"},["research"]={"tome_of_zeal:condemnation","tome_of_zeal:summon_zealot","tome_of_zeal:fanatical_workforce","tome_of_zeal:legion_of_zeal","tome_of_zeal:inspiring_chant"},["effects"]={{["kind"]="hero_stat",["stat"]="leadership",["amount"]=50}},["save_key"]="kbl_34208df57eb03924eb0d"},{["id"]="tome_of_zeal:condemnation",["book"]="tome_of_zeal",["effects"]={{["kind"]="unit_stat",["stat"]="attack",["amount"]=-2,["target"]={["side"]="enemy",["races"]={"demon","undead"}}},{["kind"]="unit_stat",["stat"]="defense",["amount"]=-2,["target"]={["side"]="enemy",["races"]={"demon","undead"}}}},["save_key"]="kbl_db0f5b15632f28da68f5"},{["id"]="tome_of_zeal:summon_zealot",["book"]="tome_of_zeal",["effects"]={{["kind"]="special_spell",["spellId"]="spell_kbtome_fanatic",["baseSpellId"]="spell_animal_call",["unitPool"]={"priest"},["selection"]="within_leadership"}},["save_key"]="kbl_a258d3cafb204de96fbc"},{["id"]="tome_of_zeal:fanatical_workforce",["book"]="tome_of_zeal",["effects"]={{["kind"]="hero_stat",["stat"]="rage",["amount"]=5},{["kind"]="hero_stat",["stat"]="mana",["amount"]=5}},["save_key"]="kbl_8fd4a7e9d781beedd0fe"},{["id"]="tome_of_zeal:legion_of_zeal",["book"]="tome_of_zeal",["effects"]={{["kind"]="unit_stat",["stat"]="hp",["amount"]=2,["target"]={["excludeRaces"]={"demon","undead"}}}},["save_key"]="kbl_c004645b9e653f6eaca8"},{["id"]="tome_of_zeal:inspiring_chant",["book"]="tome_of_zeal",["effects"]={{["kind"]="unit_stat",["stat"]="morale",["amount"]=1,["target"]={["units"]={"priest","priest2","paladin"}},["nativeSkill"]="kbtome_inspiring_chant"}},["save_key"]="kbl_a85838797ebaefac1fb5"},{["id"]="affinity_shadow_rank2",["save_key"]="kba_0a3398343b6ab5f6fe96",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_shadow_rank3",["save_key"]="kba_58f3a506d6010d0156b7",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_materium_rank2",["save_key"]="kba_0586960442d893dd2ecb",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_materium_rank3",["save_key"]="kba_1063c2aa6e2aaefce029",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_nature_rank2",["save_key"]="kba_53375d2b6aaec651bdc5",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_nature_rank3",["save_key"]="kba_b02806f0294b18ae90cb",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_order_rank2",["save_key"]="kba_b13dcb70136d9b364e96",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_order_rank3",["save_key"]="kba_2660fa4be71ba488f9ad",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_astral_rank2",["save_key"]="kba_81ce0396f705ad5e66ea",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_astral_rank3",["save_key"]="kba_9f384116af2de427e9b5",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_chaos_rank2",["save_key"]="kba_2bc298d75fa164c8fa10",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_chaos_rank3",["save_key"]="kba_487040b6b746c0a11fba",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_shadow_harvest",["save_key"]="kba_a8a5daf06af1f4b4cc7f",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_shadow_souldrain",["save_key"]="kba_76a845a3a612a75a5f11",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_shadow_black_helm",["save_key"]="kba_1e6b8f78c41a015eb3fa",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_shadow_necromancy",["save_key"]="kba_a7bc930047f987d3a581",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_shadow_skeleton",["save_key"]="kba_c049b43136a44ca2b144",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_shadow_skull",["save_key"]="kba_b1d5f5bd06d1e83ffef7",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_materium_balance",["save_key"]="kba_43522550bdfe69b11c35",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_materium_hammer_kingtorn",["save_key"]="kba_baca0c251c3f48a03cbf",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_materium_titan",["save_key"]="kba_6bd64030bd215cd76671",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_materium_rockfall",["save_key"]="kba_65324c2d5ff48c79ea3c",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_materium_stoneskin",["save_key"]="kba_a7a8e9906c9d91bebe1f",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_materium_gizmo",["save_key"]="kba_7e0863826a337f44be79",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_nature_virgin_ring",["save_key"]="kba_41a6618a3290e02b0579",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_nature_harmony",["save_key"]="kba_127da2c3ea6faa31d88b",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_nature_ancestral",["save_key"]="kba_e889f1dbbd94f6ac6f71",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_nature_servant",["save_key"]="kba_a56b00550338a1a2913f",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_nature_slow",["save_key"]="kba_6fd8c9b04b9a59046540",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_order_tactics",["save_key"]="kba_450dae148c51d9562a9f",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_order_true_belief_banner",["save_key"]="kba_71f1860273e03c72d1c4",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_order_armor",["save_key"]="kba_e47620e3faf9c01eac41",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_order_angel",["save_key"]="kba_b9ec418a1a35c0e0d260",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_order_heroism_banner",["save_key"]="kba_9b13809aeb8059432ad1",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_order_healing",["save_key"]="kba_f702dddbfebbf29781c6",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_order_spirit",["save_key"]="kba_5b2046fca06cbda542c3",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_astral_second_cast",["save_key"]="kba_a5f08f3e6e8935dffaa6",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_astral_picture_magic",["save_key"]="kba_0aa0066654ba544cedda",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_astral_flow",["save_key"]="kba_046d92e783a854219d65",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_astral_lightning",["save_key"]="kba_14404a5e68d000543c55",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_astral_teleport",["save_key"]="kba_381c555a3ff441763ee9",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_astral_spirit",["save_key"]="kba_9ecc4465c35d64e7aced",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_chaos_bloodlust",["save_key"]="kba_4ef4f0d7c6fdfdbefaae",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_chaos_salamander_banner",["save_key"]="kba_37c58c67c765cef951b9",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_chaos_dragon",["save_key"]="kba_99eec2420d6562d478ab",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_chaos_gaze",["save_key"]="kba_770d4e26f7639c1c2c1b",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_chaos_rage",["save_key"]="kba_2bb56caa1636a3bea70a",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_chaos_armageddon",["save_key"]="kba_6f8b1263bc705b4119d5",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_free_power",["save_key"]="kba_536b61c7e3d0fe9c5755",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_free_sword",["save_key"]="kba_6755350ee31fa01e22c1",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_free_rage",["save_key"]="kba_976ec4ab9f2817fc3678",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_free_wake",["save_key"]="kba_70265e0e693e1d857585",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_free_ram",["save_key"]="kba_93368d390168f29c13d8",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_free_phantom",["save_key"]="kba_44c33c6b9b512a63910b",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_free_young_ring",["save_key"]="kba_804cbdace0dd55176208",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_free_picture_inspirit",["save_key"]="kba_fb819260fd25ae32cbc0",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_free_pictures_book",["save_key"]="kba_2deac20344838615f11b",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_free_dragon_heart",["save_key"]="kba_d216fbae83cc393c4c97",["effects"]={},["affinity_tree"]=true},{["id"]="affinity_free_rage_predator",["save_key"]="kba_f63a8839d1cddbae957e",["effects"]={},["affinity_tree"]=true}},["rules"]={{["kind"]="hero_stat",["stat"]="mana",["amount"]=8,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_amplification",["rule_id"]="tome_of_amplification:rule:1"},{["kind"]="triggered_effect",["trigger"]="base_attack_hit",["target"]={["attackType"]="magic"},["limit"]="once_per_actor_per_round",["chance"]=25,["effects"]={{["kind"]="apply_status",["status"]="shock",["target"]="receiver",["nativeDuration"]=true}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_amplification:amplifying_imbuement",["rule_id"]="tome_of_amplification:amplifying_imbuement:rule:1"},{["kind"]="formation_aura",["recalculate"]="round_start",["radius"]=1,["sourceTarget"]={["attackType"]="magic"},["receiverTarget"]={["attackType"]="magic"},["excludeSelf"]=true,["minimumSources"]=1,["stacking"]="maximum",["duration"]="until_next_round",["effects"]={{["kind"]="unit_stat",["stat"]="attack",["amount"]=3}},["implementationStatus"]="proposal",["implementationFamily"]="formation_rules",["owner_id"]="tome_of_amplification:conjure_amplification_pylon",["rule_id"]="tome_of_amplification:conjure_amplification_pylon:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_lightning","spell_ghost_sword"},["damagePercent"]=15,["conditionalDamage"]={{["enemyStatus"]="shock",["amount"]=10,["checkBeforeHit"]=true}},["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_amplification:amplify_minds",["rule_id"]="tome_of_amplification:amplify_minds:rule:1"},{["kind"]="triggered_effect",["trigger"]="received_base_ranged_hit",["target"]={["attackType"]="magic"},["limit"]="once_per_actor_per_round",["sharedResourceCap"]={["resource"]="mana",["amount"]=6,["period"]="round"},["effects"]={{["kind"]="restore_hero_mana",["amount"]=2}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_amplification:astral_blood",["rule_id"]="tome_of_amplification:astral_blood:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_lightning",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_amplification:chain_lightning",["rule_id"]="tome_of_amplification:chain_lightning:rule:1"},{["kind"]="unit_stat",["stat"]="defense",["amount"]=1,["target"]={["races"]={"dwarf"},["armorType"]="heavy",["side"]="player"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_artificing",["rule_id"]="tome_of_artificing:rule:1"},{["kind"]="hero_stat",["stat"]="defense",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_artificing",["rule_id"]="tome_of_artificing:rule:2"},{["kind"]="unlock_spell",["spellId"]="spell_magic_axe",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_artificing:artisan_armaments",["rule_id"]="tome_of_artificing:artisan_armaments:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_shroud",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_artificing:construct_bolt_repeaters",["rule_id"]="tome_of_artificing:construct_bolt_repeaters:rule:1"},{["kind"]="triggered_effect",["event"]="receive_hit",["condition"]={["victim"]={["side"]="player",["featuresAny"]={"mech"}},["onlyBaseAttack"]=true,["attackRange"]="ranged"},["action"]={["kind"]="modify_incoming_damage",["percent"]=-20},["phase"]="before_damage",["limit"]={["perRound"]=1,["scope"]="victim"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_artificing:iron_golem",["rule_id"]="tome_of_artificing:iron_golem:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_fire_ball",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_artificing:siege_magic",["rule_id"]="tome_of_artificing:siege_magic:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=10,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_astral_convergence",["rule_id"]="tome_of_astral_convergence:rule:1"},{["kind"]="triggered_effect",["event"]="round_start",["actions"]={{["action"]="mana",["amountPerMatchingEnemy"]=2,["cap"]=6}},["firstRound"]=2,["countEnemies"]={["status"]="effect_shock"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_astral_convergence:arcane_accumulation",["rule_id"]="tome_of_astral_convergence:arcane_accumulation:rule:1"},{["kind"]="conditional_damage",["amount"]=25,["onlyBaseAttacks"]=true,["attacker"]={["summoned"]=true},["condition"]={["firstBaseHitForAttacker"]=true},["limit"]={["perActorBattle"]=1},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_astral_convergence:explosive_manifestation",["rule_id"]="tome_of_astral_convergence:explosive_manifestation:rule:1"},{["kind"]="conditional_damage",["amount"]=35,["onlyBaseAttacks"]=true,["condition"]={["defenderStatus"]="effect_shock"},["limit"]={["perDefenderRound"]=1},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_astral_convergence:astral_shattering",["rule_id"]="tome_of_astral_convergence:astral_shattering:rule:1"},{["kind"]="triggered_effect",["event"]="unit_kill",["actions"]={{["action"]="mana",["amount"]=4}},["source"]={["attackType"]="magic"},["victim"]={["originalEnemy"]=true},["limit"]={["perArmyRound"]=1},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_astral_convergence:astral_attunement",["rule_id"]="tome_of_astral_convergence:astral_attunement:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_lightning","spell_geyser"},["powerPercent"]=15,["component"]="damage",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_astral_convergence:cascading_power",["rule_id"]="tome_of_astral_convergence:cascading_power:rule:1"},{["kind"]="triggered_effect",["event"]="hero_spell_success",["actions"]={{["action"]="mana",["amount"]=3}},["spellIds"]={"spell_lightning","spell_geyser"},["limit"]={["perArmyRound"]=1},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_astral_convergence:cascading_power",["rule_id"]="tome_of_astral_convergence:cascading_power:rule:2"},{["kind"]="hero_stat",["stat"]="intellect",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_calamity",["rule_id"]="tome_of_calamity:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_death_star",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_calamity:comet_of_calamity",["rule_id"]="tome_of_calamity:comet_of_calamity:rule:1"},{["kind"]="conditional_damage",["amount"]=15,["onlyBaseAttacks"]=true,["condition"]={["defenderSpell"]="spell_weakness"},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_calamity:desecrate_land",["rule_id"]="tome_of_calamity:desecrate_land:rule:1"},{["kind"]="triggered_effect",["event"]="receive_base_hit",["actions"]={{["action"]="apply_native_spell",["spellId"]="spell_weakness",["durationRounds"]=1,["strength"]="base",["recipient"]="attacker"}},["target"]={["originalAlly"]=true},["limit"]={["perDefenderBattle"]=1},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_calamity:accursed_armors",["rule_id"]="tome_of_calamity:accursed_armors:rule:1"},{["kind"]="triggered_effect",["event"]="deal_base_hit",["actions"]={{["action"]="stat_modifier",["stat"]="defense",["amount"]=-3,["duration"]="two_rounds",["stacking"]="refresh",["recipient"]="defender"}},["victim"]={["armorTypes"]={"heavy","fortified"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_calamity:accursed_imbuement",["rule_id"]="tome_of_calamity:accursed_imbuement:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_armageddon",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_calamity:ritual_of_calamity",["rule_id"]="tome_of_calamity:ritual_of_calamity:rule:1"},{["kind"]="conditional_damage",["amount"]=25,["onlyBaseAttacks"]=true,["attacker"]={["attackType"]="hero"},["condition"]={["firstHeroTypeHitToDefender"]=true},["limit"]={["perDefenderBattle"]=1},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_calamity:summon_calamity_dragon",["rule_id"]="tome_of_calamity:summon_calamity_dragon:rule:1"},{["kind"]="hero_stat",["stat"]="rage",["amount"]=10,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_chaos_channeling",["rule_id"]="tome_of_chaos_channeling:rule:1"},{["kind"]="triggered_effect",["event"]="hero_spell_success",["actions"]={{["action"]="mana",["amount"]=3}},["spellIds"]={"spell_fire_arrow","spell_fire_ball","spell_fire_rain"},["limit"]={["perArmyRound"]=1},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_chaos_channeling:flamer_focus",["rule_id"]="tome_of_chaos_channeling:flamer_focus:rule:1"},{["kind"]="status_power",["status"]="burn",["amount"]=20,["sourceSide"]="player",["implementationStatus"]="proposal",["implementationFamily"]="status_rules",["owner_id"]="tome_of_chaos_channeling:fan_the_inferno",["rule_id"]="tome_of_chaos_channeling:fan_the_inferno:rule:1"},{["kind"]="triggered_effect",["event"]="unit_kill",["actions"]={{["action"]="rage",["amount"]=5}},["victim"]={["originalEnemy"]=true,["statusBeforeDeath"]="effect_burn"},["limit"]={["resourceCapBattle"]=20},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_chaos_channeling:golden_horde",["rule_id"]="tome_of_chaos_channeling:golden_horde:rule:1"},{["kind"]="incoming_damage",["amount"]=-15,["target"]={["races"]={"demon"}},["condition"]={["attackerStatus"]="effect_burn"},["onlyBaseAttacks"]=true,["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_chaos_channeling:scion_of_flame",["rule_id"]="tome_of_chaos_channeling:scion_of_flame:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_fire_breath",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_chaos_channeling:abyssal_flames",["rule_id"]="tome_of_chaos_channeling:abyssal_flames:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=20,["target"]={["units"]={"phoenix_young","phoenix","phoenix_old"}},["relativeBase"]=true,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_chaos_channeling:summon_flame_incarnate",["rule_id"]="tome_of_chaos_channeling:summon_flame_incarnate:rule:1"},{["kind"]="unit_stat",["stat"]="speed",["amount"]=1,["target"]={["units"]={"phoenix_young","phoenix","phoenix_old"}},["stacking"]="once_per_actor",["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_chaos_channeling:summon_flame_incarnate",["rule_id"]="tome_of_chaos_channeling:summon_flame_incarnate:rule:2"},{["kind"]="unit_stat",["stat"]="defense",["amount"]=1,["target"]={["races"]={"demon"},["armorType"]="medium"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_corruption",["rule_id"]="tome_of_corruption:rule:1"},{["kind"]="hero_stat",["stat"]="intellect",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_corruption",["rule_id"]="tome_of_corruption:rule:2"},{["kind"]="triggered_effect",["trigger"]="enemy_stack_destroyed",["target"]={["races"]={"demon"}},["limit"]="once_per_actor_per_battle",["victimFilter"]={["original"]=true,["enemy"]=true,["excludePawns"]=true,["excludeSummons"]=true},["effects"]={{["kind"]="combat_restore",["restorePercentInitialHP"]=15,["minimumHP"]=0,["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["target"]="self"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_corruption:corrupted_boon",["rule_id"]="tome_of_corruption:corrupted_boon:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_evilbook",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_corruption:gloom_strider",["rule_id"]="tome_of_corruption:gloom_strider:rule:1"},{["kind"]="triggered_effect",["trigger"]="base_attack_hit",["target"]={["races"]={"demon"}},["limit"]="once_per_actor_per_round",["effects"]={{["kind"]="unit_stat",["stat"]="resistance_magic",["amount"]=-8,["target"]="receiver",["duration"]="until_next_round",["stacking"]="refresh",["minimumFinal"]=0}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_corruption:summon_umbral_mistress",["rule_id"]="tome_of_corruption:summon_umbral_mistress:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_pain_mirror",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_corruption:treacherous_reflection",["rule_id"]="tome_of_corruption:treacherous_reflection:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_demonologist",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_corruption:umbral_incursion",["rule_id"]="tome_of_corruption:umbral_incursion:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=3,["basis"]="base",["target"]={["races"]={"elf"},["armorType"]="medium"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_cycles",["rule_id"]="tome_of_cycles:rule:1"},{["kind"]="hero_percent",["stat"]="hero_experience",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_cycles",["rule_id"]="tome_of_cycles:rule:2"},{["kind"]="combat_restore",["restorePercentInitialHP"]=12,["minimumHP"]=400,["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["target"]={["races"]={"elf","neutral"}},["rounds"]={3},["selection"]="lowest_initial_hp_ratio",["implementationStatus"]="proposal",["implementationFamily"]="troop_restoration",["owner_id"]="tome_of_cycles:diffuse_health",["rule_id"]="tome_of_cycles:diffuse_health:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_zlogn",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_cycles:parting_gifts",["rule_id"]="tome_of_cycles:parting_gifts:rule:1"},{["kind"]="triggered_effect",["trigger"]="base_attack_hit",["target"]={},["condition"]={["enemyStatus"]="poison",["checkBeforeHit"]=true},["limit"]="once_per_actor_per_round",["sourceFilter"]={["original"]=true},["effects"]={{["kind"]="combat_restore",["restorePercentInitialHP"]=4,["minimumHP"]=0,["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["target"]="self"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_cycles:cycle_of_seasons",["rule_id"]="tome_of_cycles:cycle_of_seasons:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_healing","spell_holy_rain"},["healingPercent"]=20,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_cycles:druid_of_the_cycle",["rule_id"]="tome_of_cycles:druid_of_the_cycle:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_splash",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_cycles:blades_of_decay",["rule_id"]="tome_of_cycles:blades_of_decay:rule:1"},{["kind"]="triggered_effect",["trigger"]="received_base_melee_hit",["target"]={["tags"]={"plant"}},["limit"]="once_per_actor_per_round",["effects"]={{["kind"]="apply_status",["status"]="poison",["target"]="attacker",["nativeDuration"]=true,["requireLivingTarget"]=true}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_cycles:blooming_imbuement",["rule_id"]="tome_of_cycles:blooming_imbuement:rule:1"},{["kind"]="unit_stat",["stat"]="attack",["amount"]=1,["target"]={["attackType"]="siege"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_devastation",["rule_id"]="tome_of_devastation:rule:1"},{["kind"]="hero_stat",["stat"]="attack",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_devastation",["rule_id"]="tome_of_devastation:rule:2"},{["kind"]="unlock_spell",["spellId"]="spell_kamikaze",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_devastation:construct_devastator_spheres",["rule_id"]="tome_of_devastation:construct_devastator_spheres:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_phoenix",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_devastation:monstrous_rebirth",["rule_id"]="tome_of_devastation:monstrous_rebirth:rule:1"},{["kind"]="triggered_effect",["trigger"]="enemy_stack_destroyed",["target"]={["attackType"]="siege"},["limit"]="once_per_player_per_round",["victimFilter"]={["original"]=true,["enemy"]=true,["excludePawns"]=true,["excludeSummons"]=true},["effects"]={{["kind"]="area_status",["status"]="burn",["center"]="victim_cell",["radius"]=1,["side"]="enemy",["nativeDuration"]=true}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_devastation:flameburst_weapons",["rule_id"]="tome_of_devastation:flameburst_weapons:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_fire_ball","spell_fire_rain"},["damagePercent"]=20,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_devastation:focus_of_devastation",["rule_id"]="tome_of_devastation:focus_of_devastation:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=3,["basis"]="base",["target"]={["races"]={"neutral","undead"},["attackType"]="hero"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_dragons",["rule_id"]="tome_of_dragons:rule:1"},{["kind"]="hero_percent",["stat"]="pet_experience",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_dragons",["rule_id"]="tome_of_dragons:rule:2"},{["kind"]="unlock_spell",["spellId"]="spell_dragon_slayer",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_dragons:dragon_attack",["rule_id"]="tome_of_dragons:dragon_attack:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_dragon_wake",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_dragons:draconian_transformation",["rule_id"]="tome_of_dragons:draconian_transformation:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_dispell",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_dragons:purifying_flame",["rule_id"]="tome_of_dragons:purifying_flame:rule:1"},{["kind"]="spell_power",["spellIds"]={"spell_healing","spell_holy_rain","spell_resurrection"},["component"]="healing",["amount"]=5,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_exaltation",["rule_id"]="tome_of_exaltation:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=4,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_exaltation",["rule_id"]="tome_of_exaltation:rule:2"},{["kind"]="triggered_effect",["event"]="hero_heal_applied",["actions"]={{["action"]="stat_modifier",["stat"]="attack",["amount"]=3,["duration"]="next_round_end",["stacking"]="refresh",["recipient"]="healed_actor"}},["spellIds"]={"spell_healing","spell_holy_rain","spell_resurrection"},["condition"]={["actualHpRestoredPositive"]=true},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_exaltation:ascended_warriors",["rule_id"]="tome_of_exaltation:ascended_warriors:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_resurrection"},["powerPercent"]=20,["component"]="healing",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_exaltation:resurrect_unit",["rule_id"]="tome_of_exaltation:resurrect_unit:rule:1"},{["kind"]="conditional_damage",["amount"]=25,["onlyBaseAttacks"]=true,["condition"]={["retaliation"]=true},["defender"]={["races"]={"undead","demon"}},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_exaltation:shrine_of_smiting",["rule_id"]="tome_of_exaltation:shrine_of_smiting:rule:1"},{["kind"]="triggered_effect",["event"]="round_start",["actions"]={{["action"]="stat_modifier",["stat"]="defense",["amount"]=5,["duration"]="round_end",["stacking"]="refresh"}},["target"]={["originalAlly"]=true},["condition"]={["currentCountAtMostInitialPercent"]=75},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_exaltation:angelic_transformation",["rule_id"]="tome_of_exaltation:angelic_transformation:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=3,["target"]={["races"]={"elf"},["attackType"]="magic",["armorType"]="unarmored",["side"]="player"},["relativeBase"]=true,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_fertility",["rule_id"]="tome_of_fertility:rule:1"},{["kind"]="hero_stat",["stat"]="leadership",["amount"]=100,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_fertility",["rule_id"]="tome_of_fertility:rule:2"},{["kind"]="unlock_spell",["spellId"]="spell_fishes",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_fertility:restore_the_land",["rule_id"]="tome_of_fertility:restore_the_land:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_healing"},["parameter"]="power",["amount"]=15,["operation"]="percent",["component"]="healing",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_fertility:blossom_of_life",["rule_id"]="tome_of_fertility:blossom_of_life:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_healing"},["parameter"]="mana_refund",["amount"]=1,["operation"]="add",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_fertility:blossom_of_life",["rule_id"]="tome_of_fertility:blossom_of_life:rule:2"},{["kind"]="combat_restore",["target"]={["side"]="player",["excludeRaces"]={"undead","demon"},["excludeFeatures"]={"mech","pawn","golem"}},["rounds"]={2,4},["selection"]="all",["restorePercentInitialHP"]=2,["minimumHP"]=40,["maximumHP"]=150,["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["implementationStatus"]="proposal",["implementationFamily"]="troop_restoration",["owner_id"]="tome_of_fertility:summon_nymph",["rule_id"]="tome_of_fertility:summon_nymph:rule:1"},{["kind"]="unit_stat",["stat"]="defense",["amount"]=1,["target"]={["races"]={"elf"},["attackType"]="magic",["armorType"]="unarmored",["side"]="player"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_fey_mists",["rule_id"]="tome_of_fey_mists:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=2,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_fey_mists",["rule_id"]="tome_of_fey_mists:rule:2"},{["kind"]="triggered_effect",["event"]="receive_hit",["condition"]={["victim"]={["side"]="player",["units"]={"sprite","sprite_lake","dryad","satyr"}},["onlyBaseAttack"]=true,["attackRange"]="ranged"},["action"]={["kind"]="modify_incoming_damage",["percent"]=-20},["phase"]="before_damage",["limit"]={["perRound"]=1,["scope"]="victim"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_fey_mists:summon_mistling",["rule_id"]="tome_of_fey_mists:summon_mistling:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_invisibility",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_fey_mists:fey_embrace",["rule_id"]="tome_of_fey_mists:fey_embrace:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_pygmy",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_fey_mists:feytouched",["rule_id"]="tome_of_fey_mists:feytouched:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_invisibility"},["parameter"]="duration",["amount"]=1,["operation"]="add",["maximumDuration"]=4,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_fey_mists:lingering_mists",["rule_id"]="tome_of_fey_mists:lingering_mists:rule:1"},{["kind"]="triggered_effect",["event"]="base_hit",["condition"]={["attacker"]={["side"]="player",["races"]={"elf"},["attackType"]="magic"},["receiver"]={["side"]="enemy"},["positiveDamage"]=true,["notRetaliation"]=true},["action"]={["kind"]="named_stat_buff",["id"]="fey_mist_slow",["stat"]="speed",["amount"]=-1,["minimumFinal"]=1,["duration"]="until_next_round",["stacking"]="refresh"},["phase"]="after_damage",["limit"]={["perRound"]=1,["scope"]="attacker"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_fey_mists:staves_of_mist",["rule_id"]="tome_of_fey_mists:staves_of_mist:rule:1"},{["kind"]="unit_stat",["stat"]="defense",["amount"]=1,["target"]={["armorType"]="heavy"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_geomancy",["rule_id"]="tome_of_geomancy:rule:1"},{["kind"]="hero_stat",["stat"]="defense",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_geomancy",["rule_id"]="tome_of_geomancy:rule:2"},{["kind"]="triggered_effect",["trigger"]="base_attack_hit",["target"]={},["receiverFilter"]={["armorTypes"]={"heavy","fortified"}},["effects"]={{["kind"]="stacking_debuff",["stat"]="defense",["amount"]=-2,["target"]="receiver",["maxStacks"]=3,["duration"]="until_next_round",["stacking"]="add_then_refresh"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_geomancy:resonant_weapons",["rule_id"]="tome_of_geomancy:resonant_weapons:rule:1"},{["kind"]="conditional_damage",["direction"]="incoming",["amount"]=-30,["onlyBaseAttacks"]=true,["range"]="melee",["selfSpell"]="spell_stone_skin",["limit"]="once_per_receiver_per_round",["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_geomancy:summon_elemental",["rule_id"]="tome_of_geomancy:summon_elemental:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_geyser",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_geomancy:geomantic_crystallization",["rule_id"]="tome_of_geomancy:geomantic_crystallization:rule:1"},{["kind"]="spell_power",["amount"]=15,["spellIds"]={"spell_rockfall","spell_quake"},["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_geomancy:geomancer",["rule_id"]="tome_of_geomancy:geomancer:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=3,["target"]={["races"]={"elf"},["attackType"]="normal",["armorType"]="medium",["side"]="player"},["relativeBase"]=true,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_glades",["rule_id"]="tome_of_glades:rule:1"},{["kind"]="hero_stat",["stat"]="leadership",["amount"]=100,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_glades",["rule_id"]="tome_of_glades:rule:2"},{["kind"]="triggered_effect",["event"]="receive_hit",["condition"]={["victim"]={["side"]="player",["units"]={"thorn","thorn_warrior","kingthorn","ent","ent2"}},["attacker"]={["side"]="enemy"},["onlyBaseAttack"]=true,["attackRange"]="melee",["positiveDamage"]=true},["action"]={["kind"]="named_stat_buff",["recipient"]="attacker",["id"]="root_grasp",["stat"]="speed",["amount"]=-1,["minimumFinal"]=1,["duration"]="until_next_round",["stacking"]="refresh"},["phase"]="after_damage",["limit"]={["perRound"]=1,["scope"]="attacker"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_glades:animate_flora",["rule_id"]="tome_of_glades:animate_flora:rule:1"},{["kind"]="round_effect",["rounds"]="each",["source"]={["side"]="player",["units"]={"ent","ent2"}},["target"]={["side"]="player",["excludeSource"]=true},["cellDistance"]=1,["action"]={["kind"]="named_stat_buff",["id"]="ent_shelter",["stat"]="defense",["amount"]=3,["duration"]="until_next_round",["stacking"]="maximum"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_glades:create_forest",["rule_id"]="tome_of_glades:create_forest:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_stone_skin"},["parameter"]="duration",["amount"]=1,["operation"]="add",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_glades:leafskin",["rule_id"]="tome_of_glades:leafskin:rule:1"},{["kind"]="combat_restore",["target"]={["side"]="player",["units"]={"thorn","thorn_warrior","kingthorn","ent","ent2"}},["rounds"]={2,4},["selection"]="all",["restorePercentInitialHP"]=3,["minimumHP"]=60,["maximumHP"]=200,["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["implementationStatus"]="proposal",["implementationFamily"]="troop_restoration",["owner_id"]="tome_of_glades:aspect_of_the_root",["rule_id"]="tome_of_glades:aspect_of_the_root:rule:1"},{["kind"]="unit_stat",["stat"]="attack",["amount"]=1,["target"]={["races"]={"orc"},["attackType"]="normal",["armorType"]="medium",["side"]="player"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_mayhem",["rule_id"]="tome_of_mayhem:rule:1"},{["kind"]="hero_stat",["stat"]="rage",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_mayhem",["rule_id"]="tome_of_mayhem:rule:2"},{["kind"]="unlock_spell",["spellId"]="spell_crue_fate",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_mayhem:curse_of_misfortune",["rule_id"]="tome_of_mayhem:curse_of_misfortune:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_weakness",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_mayhem:mark_of_misfortune",["rule_id"]="tome_of_mayhem:mark_of_misfortune:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_berserker",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_mayhem:incite_revolution",["rule_id"]="tome_of_mayhem:incite_revolution:rule:1"},{["kind"]="conditional_damage",["amount"]=12,["target"]={["side"]="player"},["enemyStatusesAny"]={"spell_weakness","spell_crue_fate"},["onlyBaseAttacks"]=true,["stacking"]="once_per_ability",["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_mayhem:sow_confusion",["rule_id"]="tome_of_mayhem:sow_confusion:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_animal_call"},["powerPercent"]=5,["component"]="summon",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_nature_s_wrath",["rule_id"]="tome_of_nature_s_wrath:rule:1"},{["kind"]="hero_stat",["stat"]="leadership",["amount"]=350,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_nature_s_wrath",["rule_id"]="tome_of_nature_s_wrath:rule:2"},{["kind"]="conditional_damage",["amount"]=20,["onlyBaseAttacks"]=true,["attacker"]={["group"]="beasts"},["condition"]={["defenderStatus"]="effect_poison"},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_nature_s_wrath:frenzying_imbuement",["rule_id"]="tome_of_nature_s_wrath:frenzying_imbuement:rule:1"},{["kind"]="triggered_effect",["event"]="unit_kill",["actions"]={{["action"]="stat_modifier",["stat"]="speed",["amount"]=1,["duration"]="battle_end",["stacking"]="refresh",["recipient"]="killer",["starts"]="next_round"}},["source"]={["group"]="beasts"},["victim"]={["originalEnemy"]=true},["limit"]={["perActorBattle"]=1},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_nature_s_wrath:awaken_instincts",["rule_id"]="tome_of_nature_s_wrath:awaken_instincts:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_pygmy"},["durationAdd"]=1,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_nature_s_wrath:devolve",["rule_id"]="tome_of_nature_s_wrath:devolve:rule:1"},{["kind"]="conditional_damage",["amount"]=30,["onlyBaseAttacks"]=true,["attacker"]={["group"]="plants"},["condition"]={["retaliation"]=true},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_nature_s_wrath:destructive_regrowth",["rule_id"]="tome_of_nature_s_wrath:destructive_regrowth:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_animal_call"},["powerPercent"]=25,["component"]="summon",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_nature_s_wrath:awaken_the_forest",["rule_id"]="tome_of_nature_s_wrath:awaken_the_forest:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=10,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_oblivion",["rule_id"]="tome_of_oblivion:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_darkhole",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_oblivion:devouring_void",["rule_id"]="tome_of_oblivion:devouring_void:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_ram",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_oblivion:ritual_of_somnia",["rule_id"]="tome_of_oblivion:ritual_of_somnia:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_blind"},["durationAdd"]=1,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_oblivion:sleep_of_oblivion",["rule_id"]="tome_of_oblivion:sleep_of_oblivion:rule:1"},{["kind"]="incoming_damage",["amount"]=-40,["target"]={["group"]="ghosts"},["condition"]={["ranged"]=true},["limit"]={["perDefenderRound"]=1},["onlyBaseAttacks"]=true,["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_oblivion:summon_living_fog",["rule_id"]="tome_of_oblivion:summon_living_fog:rule:1"},{["kind"]="triggered_effect",["event"]="round_start",["actions"]={{["action"]="stat_modifier",["stat"]="defense",["amount"]=-4,["duration"]="round_end",["stacking"]="refresh",["recipient"]="matching_enemy"}},["target"]={["side"]="enemy",["spell"]="spell_blind",["excludeBosses"]=true,["excludePawns"]=true},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_oblivion:fog_of_insanity",["rule_id"]="tome_of_oblivion:fog_of_insanity:rule:1"},{["kind"]="unit_stat",["stat"]="attack",["amount"]=1,["target"]={["races"]={"demon"},["attackType"]="normal"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_pandemonium",["rule_id"]="tome_of_pandemonium:rule:1"},{["kind"]="hero_stat",["stat"]="rage",["amount"]=4,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_pandemonium",["rule_id"]="tome_of_pandemonium:rule:2"},{["kind"]="spell_modifier",["spellIds"]={"spell_crue_fate"},["durationAdd"]=1,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_pandemonium:havoc_magic",["rule_id"]="tome_of_pandemonium:havoc_magic:rule:1"},{["kind"]="triggered_effect",["trigger"]="base_critical_hit",["target"]={},["limit"]="once_per_receiver_per_round",["effects"]={{["kind"]="unit_stat",["stat"]="morale",["amount"]=-1,["target"]="receiver",["duration"]="until_next_round",["stacking"]="refresh",["respectMoraleImmunity"]=true}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_pandemonium:mass_hysteria",["rule_id"]="tome_of_pandemonium:mass_hysteria:rule:1"},{["kind"]="triggered_effect",["trigger"]="enemy_stack_destroyed",["target"]={["races"]={"demon"}},["condition"]={["victimMoraleBelow"]=0},["limit"]="twice_per_player_per_battle",["victimFilter"]={["original"]=true,["enemy"]=true,["excludePawns"]=true,["excludeSummons"]=true},["effects"]={{["kind"]="restore_hero_rage",["amount"]=6}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_pandemonium:summon_chaos_eater",["rule_id"]="tome_of_pandemonium:summon_chaos_eater:rule:1"},{["kind"]="conditional_damage",["amount"]=15,["target"]={["races"]={"orc","demon"}},["enemyMoraleBelow"]=0,["onlyBaseAttacks"]=true,["respectMoraleImmunity"]=true,["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_pandemonium:infectious_insanity",["rule_id"]="tome_of_pandemonium:infectious_insanity:rule:1"},{["kind"]="army_composition",["evaluate"]="battle_start",["requireAll"]={{["races"]={"orc"},["minimumStacks"]=1},{["races"]={"demon"},["minimumStacks"]=1}},["countOnlyOriginal"]=true,["target"]={["races"]={"orc","demon"}},["effects"]={{["kind"]="unit_stat",["stat"]="morale",["amount"]=1,["respectMoraleImmunity"]=true}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_pandemonium:vessels_of_chaos",["rule_id"]="tome_of_pandemonium:vessels_of_chaos:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_healing","spell_holy_rain"},["powerPercent"]=5,["component"]="healing",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_paradise",["rule_id"]="tome_of_paradise:rule:1"},{["kind"]="hero_percent",["stat"]="hero_experience",["amount"]=4,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_paradise",["rule_id"]="tome_of_paradise:rule:2"},{["kind"]="spell_modifier",["spellIds"]={"spell_healing","spell_holy_rain"},["powerPercent"]=20,["component"]="healing",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_paradise:enchanted_bloom",["rule_id"]="tome_of_paradise:enchanted_bloom:rule:1"},{["kind"]="triggered_effect",["event"]="hero_heal_applied",["actions"]={{["action"]="stat_modifier",["stat"]="critical",["amount"]=5,["duration"]="next_round_end",["stacking"]="refresh",["recipient"]="healed_actor"}},["spellIds"]={"spell_healing","spell_holy_rain"},["condition"]={["actualHpRestoredPositive"]=true},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_paradise:exhilarating_pollen",["rule_id"]="tome_of_paradise:exhilarating_pollen:rule:1"},{["kind"]="combat_restore",["target"]={["eligibility"]="living",["originalAlly"]=true},["restorePercentInitialHP"]=8,["minimumHP"]=400,["rounds"]={2,4},["selection"]="most_missing_total_hp",["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["implementationStatus"]="proposal",["implementationFamily"]="troop_restoration",["owner_id"]="tome_of_paradise:nature_s_bounty",["rule_id"]="tome_of_paradise:nature_s_bounty:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_bless"},["durationAdd"]=1,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_paradise:blessing_of_paradise",["rule_id"]="tome_of_paradise:blessing_of_paradise:rule:1"},{["kind"]="triggered_effect",["event"]="round_start",["actions"]={{["action"]="stat_modifier",["stat"]="defense",["amount"]=6,["duration"]="round_end",["stacking"]="refresh"}},["firstRound"]=2,["target"]={["group"]="plants"},["condition"]={["sameCellAsPreviousRoundStart"]=true},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_paradise:fortress_of_vines",["rule_id"]="tome_of_paradise:fortress_of_vines:rule:1"},{["kind"]="composition_bonus",["snapshot"]="battle_start",["condition"]={["allOriginalAllies"]="living"},["effects"]={{["kind"]="spell_modifier",["spellIds"]={"spell_healing","spell_holy_rain","spell_resurrection"},["powerPercent"]=15,["component"]="healing"}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_paradise:gaia_s_chosen",["rule_id"]="tome_of_paradise:gaia_s_chosen:rule:1"},{["kind"]="unit_stat",["stat"]="attack",["amount"]=1,["target"]={["races"]={"human","elf"},["attackType"]="pierce"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_prophecies",["rule_id"]="tome_of_prophecies:rule:1"},{["kind"]="hero_stat",["stat"]="intellect",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_prophecies",["rule_id"]="tome_of_prophecies:rule:2"},{["kind"]="conditional_damage",["direction"]="incoming",["amount"]=-30,["onlyBaseAttacks"]=true,["requireCritical"]=true,["limit"]="once_per_receiver_per_round",["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_prophecies:prescient_circlets",["rule_id"]="tome_of_prophecies:prescient_circlets:rule:1"},{["kind"]="conditional_damage",["amount"]=30,["onlyBaseAttacks"]=true,["excludeRetaliation"]=true,["sourceFilter"]={["original"]=true},["hitCounter"]={["period"]="battle",["every"]=3,["resetAfterProc"]=true},["limit"]="once_per_actor_per_round",["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_prophecies:fateful_imbuement",["rule_id"]="tome_of_prophecies:fateful_imbuement:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_magic_bondage",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_prophecies:foresee_downfall",["rule_id"]="tome_of_prophecies:foresee_downfall:rule:1"},{["kind"]="conditional_damage",["amount"]=20,["onlyBaseAttacks"]=true,["requireRetaliation"]=true,["limit"]="once_per_actor_per_round",["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_prophecies:battle_divination",["rule_id"]="tome_of_prophecies:battle_divination:rule:1"},{["kind"]="hero_percent",["stat"]="battle_gold",["amount"]=8,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_prosperity",["rule_id"]="tome_of_prosperity:rule:1"},{["kind"]="incoming_damage",["amount"]=-30,["target"]={["originalAlly"]=true},["onlyBaseAttacks"]=true,["limit"]={["perDefenderBattle"]=1},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_prosperity:grand_protection",["rule_id"]="tome_of_prosperity:grand_protection:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_divine_armor"},["durationAdd"]=1,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_prosperity:blessed_armors",["rule_id"]="tome_of_prosperity:blessed_armors:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_holy_rain",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_prosperity:staves_of_grace",["rule_id"]="tome_of_prosperity:staves_of_grace:rule:1"},{["kind"]="triggered_effect",["event"]="receive_base_hit",["actions"]={{["action"]="mana",["amount"]=2}},["target"]={["featuresAll"]={"dragon"}},["condition"]={["hostile"]=true,["damagePositive"]=true},["limit"]={["resourceCapRound"]=6},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_prosperity:summon_prosperity_dragon",["rule_id"]="tome_of_prosperity:summon_prosperity_dragon:rule:1"},{["kind"]="hero_stat",["stat"]="rage",["amount"]=6,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_revelry",["rule_id"]="tome_of_revelry:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_balance",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_revelry:bloodfury_weapons",["rule_id"]="tome_of_revelry:bloodfury_weapons:rule:1"},{["kind"]="triggered_effect",["event"]="kill",["condition"]={["attacker"]={["side"]="player"},["victim"]={["side"]="enemy",["excludeSummons"]=true,["excludePawns"]=true},["onlyBaseAttack"]=true,["attackRange"]="melee"},["action"]={["kind"]="hero_resource",["resource"]="rage",["amount"]=5,["capAtHeroMaximum"]=true},["limit"]={["perRound"]=1,["scope"]="player",["resourceBudgetPerBattle"]=20},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_revelry:revels_of_carnage",["rule_id"]="tome_of_revelry:revels_of_carnage:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_adrenalin",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_revelry:revels_of_blood",["rule_id"]="tome_of_revelry:revels_of_blood:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_anger_management",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_revelry:reveler_s_heart",["rule_id"]="tome_of_revelry:reveler_s_heart:rule:1"},{["kind"]="unit_stat",["stat"]="defense",["amount"]=1,["target"]={["races"]={"human"},["armorType"]="heavy"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_sanctuary",["rule_id"]="tome_of_sanctuary:rule:1"},{["kind"]="hero_stat",["stat"]="defense",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_sanctuary",["rule_id"]="tome_of_sanctuary:rule:2"},{["kind"]="formation_aura",["recalculate"]="round_start",["radius"]=1,["sourceTarget"]={["units"]={"paladin"}},["receiverTarget"]={["excludeRaces"]={"undead","demon"},["excludeTags"]={"golem","plant"}},["receiverOriginalOnly"]=true,["excludeSelf"]=true,["minimumSources"]=1,["stacking"]="maximum",["duration"]="until_next_round",["effects"]={{["kind"]="unit_stat",["stat"]="resistance_physical",["amount"]=10}},["implementationStatus"]="proposal",["implementationFamily"]="formation_rules",["owner_id"]="tome_of_sanctuary:consecrated_domain",["rule_id"]="tome_of_sanctuary:consecrated_domain:rule:1"},{["kind"]="combat_restore",["restorePercentInitialHP"]=12,["minimumHP"]=400,["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["target"]={["races"]={"human","elf"}},["rounds"]={3},["selection"]="lowest_initial_hp_ratio",["implementationStatus"]="proposal",["implementationFamily"]="troop_restoration",["owner_id"]="tome_of_sanctuary:anointed_people",["rule_id"]="tome_of_sanctuary:anointed_people:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_divine_armor",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_sanctuary:keeper_s_mark",["rule_id"]="tome_of_sanctuary:keeper_s_mark:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_resurrection",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_sanctuary:salvation",["rule_id"]="tome_of_sanctuary:salvation:rule:1"},{["kind"]="formation_restore",["restorePercentInitialHP"]=4,["minimumHP"]=200,["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["sourceTarget"]={["units"]={"kbtome_spirit_light"}},["receiverTarget"]={["excludeRaces"]={"undead","demon"},["excludeTags"]={"golem","plant"}},["radius"]=1,["roundStartFrom"]=2,["selection"]="random_eligible_one",["limit"]="once_per_player_per_round",["implementationStatus"]="proposal",["implementationFamily"]="formation_rules",["owner_id"]="tome_of_sanctuary:summon_light_spirit",["rule_id"]="tome_of_sanctuary:summon_light_spirit:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=6,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_scrying",["rule_id"]="tome_of_scrying:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_defenseless",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_scrying:mental_mark",["rule_id"]="tome_of_scrying:mental_mark:rule:1"},{["kind"]="triggered_effect",["event"]="base_hit",["condition"]={["attacker"]={["side"]="player",["range"]="ranged"},["receiver"]={["side"]="enemy"},["positiveDamage"]=true,["notRetaliation"]=true},["action"]={["kind"]="named_stat_buff",["id"]="scrying_mark",["recipient"]="receiver",["stat"]="defense",["amount"]=-3,["duration"]="until_next_round",["stacking"]="refresh"},["phase"]="after_damage",["limit"]={["perRound"]=1,["scope"]="player"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_scrying:scry_enemy",["rule_id"]="tome_of_scrying:scry_enemy:rule:1"},{["kind"]="conditional_damage",["amount"]=15,["target"]={["side"]="player",["attackType"]="magic",["range"]="ranged"},["enemyStatus"]="spell_defenseless",["onlyBaseAttacks"]=true,["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_scrying:summon_watcher",["rule_id"]="tome_of_scrying:summon_watcher:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_accuracy",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_scrying:guided_projectiles",["rule_id"]="tome_of_scrying:guided_projectiles:rule:1"},{["kind"]="unit_stat",["stat"]="resistance_magic",["amount"]=3,["target"]={["side"]="player"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_severing",["rule_id"]="tome_of_severing:rule:1"},{["kind"]="hero_stat",["stat"]="intellect",["amount"]=2,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_severing",["rule_id"]="tome_of_severing:rule:2"},{["kind"]="conditional_damage",["amount"]=20,["onlyBaseAttacks"]=true,["attacker"]={["attackType"]="normal"},["defender"]={["attackType"]="magic"},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_severing:astral_severance",["rule_id"]="tome_of_severing:astral_severance:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_exorcism"},["powerPercent"]=25,["component"]="damage",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_severing:final_banishment",["rule_id"]="tome_of_severing:final_banishment:rule:1"},{["kind"]="incoming_damage",["amount"]=-50,["attacker"]={["attackType"]="magic"},["onlyBaseAttacks"]=true,["limit"]={["perDefenderBattle"]=1},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_severing:null_shield",["rule_id"]="tome_of_severing:null_shield:rule:1"},{["kind"]="round_aura",["provider"]={["units"]={"archmage"}},["radius"]=1,["recipient"]={["side"]="player"},["effects"]={{["action"]="stat_modifier",["stat"]="resistance_magic",["amount"]=10,["duration"]="round_end",["stacking"]="refresh"}},["stacking"]="strongest_provider",["implementationStatus"]="proposal",["implementationFamily"]="formation_rules",["owner_id"]="tome_of_severing:conjure_spellward",["rule_id"]="tome_of_severing:conjure_spellward:rule:1"},{["kind"]="proc",["chance"]=6,["status"]="dispel",["target"]={["armorType"]="heavy",["range"]="melee"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_severing:disrupting_blades",["rule_id"]="tome_of_severing:disrupting_blades:rule:1"},{["kind"]="triggered_effect",["event"]="deal_base_hit",["actions"]={{["action"]="stat_modifier",["stat"]="defense",["amount"]=-4,["duration"]="two_rounds",["stacking"]="refresh",["recipient"]="defender"}},["source"]={["armorType"]="fortified"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_severing:severing_golem",["rule_id"]="tome_of_severing:severing_golem:rule:1"},{["kind"]="unit_stat",["stat"]="defense",["amount"]=1,["target"]={["races"]={"undead"},["attackType"]="normal",["armorType"]="medium",["side"]="player"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_shades",["rule_id"]="tome_of_shades:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=2,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_shades",["rule_id"]="tome_of_shades:rule:2"},{["kind"]="triggered_effect",["event"]="base_hit",["condition"]={["attacker"]={["side"]="player",["units"]={"assassin","vampire","vampire2","bat","bat2"}},["receiver"]={["side"]="enemy"},["attackRange"]="melee",["notRetaliation"]=true},["action"]={["kind"]="modify_outgoing_damage",["percent"]=15},["phase"]="before_damage",["limit"]={["perRound"]=1,["scope"]="attacker",["shareAcrossForms"]=true},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_shades:shade",["rule_id"]="tome_of_shades:shade:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_ghost_sword"},["parameter"]="power",["amount"]=15,["operation"]="percent",["component"]="damage",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_shades:shadow_weapons",["rule_id"]="tome_of_shades:shadow_weapons:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_ghost_sword"},["parameter"]="mana_refund",["amount"]=1,["operation"]="add",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_shades:shadow_weapons",["rule_id"]="tome_of_shades:shadow_weapons:rule:2"},{["kind"]="triggered_effect",["event"]="base_hit",["condition"]={["attacker"]={["side"]="player",["units"]={"vampire","vampire2","bat","bat2"}},["receiver"]={["side"]="enemy",["excludeRaces"]={"undead","demon"},["excludeFeatures"]={"mech","pawn","golem"},["excludeSummons"]=true},["attackRange"]="melee",["notRetaliation"]=true,["positiveDamage"]=true},["action"]={["kind"]="combat_restore",["recipient"]="attacker",["restorePercentActualDamage"]=10,["maximumHP"]=100,["capInitialSize"]=true,["excludeDestroyed"]=true},["phase"]="after_damage",["limit"]={["perRound"]=1,["scope"]="attacker",["shareAcrossForms"]=true},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_shades:living_shadows",["rule_id"]="tome_of_shades:living_shadows:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_ghost_sword",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_shades:rending_shadows",["rule_id"]="tome_of_shades:rending_shadows:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=3,["target"]={["races"]={"undead"},["attackType"]="normal",["armorType"]="medium",["side"]="player"},["relativeBase"]=true,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_souls",["rule_id"]="tome_of_souls:rule:1"},{["kind"]="hero_percent",["stat"]="pet_experience",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_souls",["rule_id"]="tome_of_souls:rule:2"},{["kind"]="triggered_effect",["event"]="kill",["condition"]={["attacker"]={["side"]="player",["races"]={"undead"}},["victim"]={["side"]="enemy",["excludeSummons"]=true,["excludePawns"]=true}},["action"]={["kind"]="hero_resource",["resource"]="mana",["amount"]=3,["capAtHeroMaximum"]=true},["limit"]={["perRound"]=1,["scope"]="player",["resourceBudgetPerBattle"]=12},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_souls:soulbinders",["rule_id"]="tome_of_souls:soulbinders:rule:1"},{["kind"]="army_composition",["evaluateAt"]="battle_start",["requires"]={{["races"]={"undead"},["minimumStacks"]=2}},["effects"]={{["kind"]="battle_mana",["amount"]=3,["rounds"]={2,4}}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_souls:soul_overflow",["rule_id"]="tome_of_souls:soul_overflow:rule:1"},{["kind"]="triggered_effect",["event"]="kill",["condition"]={["attacker"]={["side"]="player",["races"]={"undead"},["excludeSummons"]=true},["victim"]={["side"]="enemy",["excludeRaces"]={"undead","demon"},["excludeFeatures"]={"mech","pawn","golem"},["excludeSummons"]=true}},["action"]={["kind"]="combat_restore",["recipient"]="attacker",["restorePercentInitialHP"]=3,["maximumHP"]=150,["capInitialSize"]=true,["excludeDestroyed"]=true},["limit"]={["perRound"]=1,["scope"]="attacker"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_souls:feast_of_souls",["rule_id"]="tome_of_souls:feast_of_souls:rule:1"},{["kind"]="army_composition",["evaluateAt"]="battle_start",["requires"]={{["units"]={"ghost","ghost2"},["minimumStacks"]=1}},["effects"]={{["kind"]="round_effect",["rounds"]={2},["target"]={["side"]="enemy",["excludeRaces"]={"undead","demon"},["excludeFeatures"]={"mech","pawn","golem"},["excludeBosses"]=true,["requiresWorkingMorale"]=true},["action"]={["kind"]="named_stat_buff",["id"]="banshee_lament",["stat"]="morale",["amount"]=-1,["duration"]="until_next_round",["stacking"]="refresh"}}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_souls:summon_banshee",["rule_id"]="tome_of_souls:summon_banshee:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_necromancy",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_souls:bone_horror_reanimation",["rule_id"]="tome_of_souls:bone_horror_reanimation:rule:1"},{["kind"]="unit_stat",["stat"]="attack",["amount"]=1,["target"]={["races"]={"human"},["armorType"]="heavy"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_subjugation",["rule_id"]="tome_of_subjugation:rule:1"},{["kind"]="hero_stat",["stat"]="leadership",["amount"]=200,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_subjugation",["rule_id"]="tome_of_subjugation:rule:2"},{["kind"]="unlock_spell",["spellId"]="spell_hypnosis",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_subjugation:final_ultimatum",["rule_id"]="tome_of_subjugation:final_ultimatum:rule:1"},{["kind"]="conditional_damage",["amount"]=20,["target"]={["races"]={"human"},["armorType"]="heavy"},["onlyBaseAttacks"]=true,["excludeRetaliation"]=true,["receiverFilter"]={["original"]=true,["enemy"]=true,["excludePawns"]=true},["condition"]={["noEarlierPlayerBaseHit"]=true},["consumeTracker"]="on_any_player_base_hit",["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_subjugation:subjugating_raid",["rule_id"]="tome_of_subjugation:subjugating_raid:rule:1"},{["kind"]="triggered_effect",["trigger"]="enemy_stack_destroyed",["target"]={["races"]={"human"},["armorType"]="heavy"},["limit"]="once_per_actor_per_battle",["sourceFilter"]={["original"]=true},["victimFilter"]={["original"]=true,["enemy"]=true,["excludePawns"]=true,["excludeSummons"]=true},["effects"]={{["kind"]="combat_restore",["restorePercentInitialHP"]=10,["minimumHP"]=0,["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["target"]="self"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_subjugation:tyrant_knight",["rule_id"]="tome_of_subjugation:tyrant_knight:rule:1"},{["kind"]="formation_aura",["recalculate"]="round_start",["firstRound"]=2,["radius"]=1,["sourceTarget"]={["races"]={"human"},["armorType"]="heavy"},["receiverTarget"]={["side"]="enemy"},["minimumSources"]=1,["stacking"]="maximum",["duration"]="until_next_round",["effects"]={{["kind"]="unit_stat",["stat"]="morale",["amount"]=-1,["respectMoraleImmunity"]=true}},["implementationStatus"]="proposal",["implementationFamily"]="formation_rules",["owner_id"]="tome_of_subjugation:intimidation_aura",["rule_id"]="tome_of_subjugation:intimidation_aura:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=6,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_summoning",["rule_id"]="tome_of_summoning:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_magic_source",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_summoning:arcane_restoration",["rule_id"]="tome_of_summoning:arcane_restoration:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_phantom"},["parameter"]="power",["amount"]=15,["operation"]="percent",["component"]="summon_health",["capAtSourceSize"]=true,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_summoning:arcane_supercharge",["rule_id"]="tome_of_summoning:arcane_supercharge:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_phantom"},["parameter"]="duration",["amount"]=-1,["operation"]="add",["minimumDuration"]=1,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_summoning:arcane_supercharge",["rule_id"]="tome_of_summoning:arcane_supercharge:rule:2"},{["kind"]="unlock_spell",["spellId"]="spell_phantom",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_summoning:arcane_bond",["rule_id"]="tome_of_summoning:arcane_bond:rule:1"},{["kind"]="hero_stat",["stat"]="leadership",["amount"]=700,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_supremacy",["rule_id"]="tome_of_supremacy:rule:1"},{["kind"]="triggered_effect",["event"]="deal_base_hit",["actions"]={{["action"]="mark",["name"]="supremacy_sentence",["recipient"]="defender",["duration"]="round_end"}},["limit"]={["perDefenderBattle"]=1},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_supremacy:condemn_army",["rule_id"]="tome_of_supremacy:condemn_army:rule:1"},{["kind"]="conditional_damage",["amount"]=15,["onlyBaseAttacks"]=true,["condition"]={["defenderMark"]="supremacy_sentence"},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_supremacy:condemn_army",["rule_id"]="tome_of_supremacy:condemn_army:rule:2"},{["kind"]="composition_bonus",["snapshot"]="battle_start",["condition"]={["hasUnits"]={"paladin"}},["effects"]={{["kind"]="unit_stat",["stat"]="defense",["amount"]=3,["target"]={["races"]={"human"}}}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_supremacy:exemplar",["rule_id"]="tome_of_supremacy:exemplar:rule:1"},{["kind"]="triggered_effect",["event"]="unit_kill",["actions"]={{["action"]="stat_modifier",["stat"]="morale",["amount"]=1,["duration"]="battle_end",["stacking"]="refresh",["recipient"]="killer"}},["source"]={["races"]={"human"},["originalAlly"]=true},["victim"]={["originalEnemy"]=true},["limit"]={["perActorBattle"]=1},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_supremacy:anthem_of_victory",["rule_id"]="tome_of_supremacy:anthem_of_victory:rule:1"},{["kind"]="triggered_effect",["event"]="hero_spell_success",["actions"]={{["action"]="mana",["amount"]=3}},["spellIds"]={"spell_reaction","spell_target","spell_divine_armor"},["limit"]={["perArmyRound"]=1},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_supremacy:supreme_magic",["rule_id"]="tome_of_supremacy:supreme_magic:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=8,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_teleportation",["rule_id"]="tome_of_teleportation:rule:1"},{["kind"]="conditional_damage",["direction"]="incoming",["amount"]=-40,["target"]={["units"]={"assassin","vampire","vampire2","bat","bat2"}},["onlyBaseAttacks"]=true,["requireRetaliation"]=true,["limit"]="once_per_receiver_per_round",["sharedAcrossForms"]=true,["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_teleportation:summon_phase_beast",["rule_id"]="tome_of_teleportation:summon_phase_beast:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_time_return",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_teleportation:mass_recall",["rule_id"]="tome_of_teleportation:mass_recall:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_teleport"},["afterSuccessfulCast"]={["limit"]="once_per_player_per_round",["target"]="spell_target",["effects"]={{["kind"]="unit_stat",["stat"]="defense",["amount"]=4,["duration"]="until_next_round",["stacking"]="refresh"},{["kind"]="unit_stat",["stat"]="resistance_magic",["amount"]=10,["duration"]="until_next_round",["stacking"]="refresh"}}},["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_teleportation:emergency_teleportation",["rule_id"]="tome_of_teleportation:emergency_teleportation:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_teleport"},["refundManaAfterSuccessfulCast"]=3,["limit"]="once_per_player_per_round",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_teleportation:phasing_enchantment",["rule_id"]="tome_of_teleportation:phasing_enchantment:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=3,["basis"]="base",["target"]={["races"]={"dwarf"},["armorType"]="heavy"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_terramancy",["rule_id"]="tome_of_terramancy:rule:1"},{["kind"]="hero_stat",["stat"]="defense",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_terramancy",["rule_id"]="tome_of_terramancy:rule:2"},{["kind"]="unlock_spell",["spellId"]="spell_rockfall",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_terramancy:crushing_earth",["rule_id"]="tome_of_terramancy:crushing_earth:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_quake",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_terramancy:earth_shatter",["rule_id"]="tome_of_terramancy:earth_shatter:rule:1"},{["kind"]="triggered_effect",["trigger"]="base_attack_hit",["target"]={["attackType"]="siege"},["receiverFilter"]={["armorTypes"]={"heavy","fortified"}},["limit"]="once_per_receiver_per_round",["effects"]={{["kind"]="unit_stat",["stat"]="speed",["amount"]=-1,["target"]="receiver",["duration"]="until_next_round",["minimumFinal"]=1,["stacking"]="refresh"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_terramancy:seismic_shock",["rule_id"]="tome_of_terramancy:seismic_shock:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_quake"},["afterSuccessfulCast"]={["limit"]="once_per_player_per_round",["target"]={["side"]="enemy",["armorTypes"]={"heavy","fortified"}},["effects"]={{["kind"]="unit_stat",["stat"]="defense",["amount"]=-3,["duration"]="until_next_round",["stacking"]="refresh"}}},["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_terramancy:tremor_ritual",["rule_id"]="tome_of_terramancy:tremor_ritual:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=40,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_arch_mage",["rule_id"]="tome_of_the_arch_mage:rule:1"},{["kind"]="round_effect",["rounds"]={2},["target"]={["side"]="enemy",["excludeBosses"]=true,["excludePawns"]=true},["effects"]={{["action"]="stat_modifier",["stat"]="initiative",["amount"]=-3,["duration"]="round_end",["stacking"]="refresh",["minimumValue"]=1}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_arch_mage:time_stop",["rule_id"]="tome_of_the_arch_mage:time_stop:rule:1"},{["kind"]="triggered_effect",["event"]="hero_spell_success",["actions"]={{["action"]="mana",["amount"]=6}},["spellIds"]={"spell_teleport","spell_invisibility"},["limit"]={["perArmyRound"]=1},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_arch_mage:astral_travel",["rule_id"]="tome_of_the_arch_mage:astral_travel:rule:1"},{["kind"]="hero_cast_limit",["rounds"]={1,3},["minimumAvailableCasts"]=2,["combine"]="maximum",["nativeVariable"]="book_times",["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_arch_mage:cosmic_overdrive",["rule_id"]="tome_of_the_arch_mage:cosmic_overdrive:rule:1"},{["kind"]="triggered_effect",["event"]="round_start",["actions"]={{["action"]="dispel",["polarity"]="positive",["dispellableOnly"]=true}},["rounds"]={3},["target"]={["side"]="enemy"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_arch_mage:disruption_wave",["rule_id"]="tome_of_the_arch_mage:disruption_wave:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=10,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_archon",["rule_id"]="tome_of_the_archon:rule:1"},{["kind"]="round_aura",["provider"]={["units"]={"paladin"}},["radius"]=1,["recipient"]={["side"]="player"},["effects"]={{["action"]="stat_modifier",["stat"]="resistance_magic",["amount"]=10,["duration"]="round_end",["stacking"]="refresh"}},["stacking"]="strongest_provider",["implementationStatus"]="proposal",["implementationFamily"]="formation_rules",["owner_id"]="tome_of_the_archon:holy_aura",["rule_id"]="tome_of_the_archon:holy_aura:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_angel_avenger",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_the_archon:celestial_guardians",["rule_id"]="tome_of_the_archon:celestial_guardians:rule:1"},{["kind"]="combat_restore",["target"]={["races"]={"human"},["originalAlly"]=true},["restorePercentInitialHP"]=15,["minimumHP"]=700,["rounds"]={3},["selection"]="most_missing_total_hp",["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["implementationStatus"]="proposal",["implementationFamily"]="troop_restoration",["owner_id"]="tome_of_the_archon:ascended_rebirth",["rule_id"]="tome_of_the_archon:ascended_rebirth:rule:1"},{["kind"]="triggered_effect",["event"]="round_start",["actions"]={{["action"]="remove_status",["statuses"]={"effect_poison","spell_plague"}}},["rounds"]={2,4},["target"]={["units"]={"priest","priest2","paladin"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_archon:pure_soul",["rule_id"]="tome_of_the_archon:pure_soul:rule:1"},{["kind"]="triggered_effect",["event"]="unit_kill",["actions"]={{["action"]="mana",["amount"]=4},{["action"]="rage",["amount"]=6}},["source"]={["units"]={"priest","priest2","paladin"}},["victim"]={["originalEnemy"]=true,["races"]={"undead","demon"}},["limit"]={["perArmyRound"]=1},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_archon:summon_astra",["rule_id"]="tome_of_the_archon:summon_astra:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=10,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_astral_mirror",["rule_id"]="tome_of_the_astral_mirror:rule:1"},{["kind"]="conditional_damage",["amount"]=30,["onlyBaseAttacks"]=true,["attacker"]={["spell"]="spell_phantom"},["condition"]={["firstBaseHitForAttacker"]=true},["limit"]={["perActorBattle"]=1},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_astral_mirror:summon_mirror_mimic",["rule_id"]="tome_of_the_astral_mirror:summon_mirror_mimic:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_phantom"},["durationAdd"]=1,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_astral_mirror:astral_revelation",["rule_id"]="tome_of_the_astral_mirror:astral_revelation:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_phantom"},["powerPercent"]=20,["component"]="summon",["capSourceCount"]=true,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_astral_mirror:summon_astral_reflections",["rule_id"]="tome_of_the_astral_mirror:summon_astral_reflections:rule:1"},{["kind"]="incoming_damage",["amount"]=-20,["onlyBaseAttacks"]=true,["condition"]={["nearbyAllySpell"]="spell_phantom",["radius"]=1},["limit"]={["perDefenderRound"]=1},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_astral_mirror:mirror_veil",["rule_id"]="tome_of_the_astral_mirror:mirror_veil:rule:1"},{["kind"]="unit_stat",["stat"]="defense",["amount"]=1,["target"]={["races"]={"human"},["armorType"]="heavy",["side"]="player"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_beacon",["rule_id"]="tome_of_the_beacon:rule:1"},{["kind"]="hero_stat",["stat"]="leadership",["amount"]=100,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_beacon",["rule_id"]="tome_of_the_beacon:rule:2"},{["kind"]="unlock_spell",["spellId"]="spell_target",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_the_beacon:conjure_divine_beacon",["rule_id"]="tome_of_the_beacon:conjure_divine_beacon:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_bless",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_the_beacon:covenant_of_the_faith",["rule_id"]="tome_of_the_beacon:covenant_of_the_faith:rule:1"},{["kind"]="combat_restore",["rounds"]={2},["target"]={["side"]="player",["levelMax"]=2,["excludeRaces"]={"undead","demon"},["excludeFeatures"]={"mech","pawn","golem"}},["selection"]="all",["restorePercentInitialHP"]=3,["minimumHP"]=40,["maximumHP"]=120,["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["implementationStatus"]="proposal",["implementationFamily"]="troop_restoration",["owner_id"]="tome_of_the_beacon:summon_blessed_soul",["rule_id"]="tome_of_the_beacon:summon_blessed_soul:rule:1"},{["kind"]="triggered_effect",["event"]="retaliation",["condition"]={["attacker"]={["side"]="player",["levelMax"]=2},["receiver"]={["side"]="enemy"},["onlyBaseAttack"]=true},["action"]={["kind"]="modify_outgoing_damage",["percent"]=15},["phase"]="before_damage",["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_beacon:mighty_meek",["rule_id"]="tome_of_the_beacon:mighty_meek:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_bless"},["parameter"]="duration",["amount"]=1,["operation"]="add",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_beacon:chaplain",["rule_id"]="tome_of_the_beacon:chaplain:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_bless"},["parameter"]="mana_refund",["amount"]=1,["operation"]="add",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_beacon:chaplain",["rule_id"]="tome_of_the_beacon:chaplain:rule:2"},{["kind"]="hero_stat",["stat"]="rage",["amount"]=60,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_chaos_lord",["rule_id"]="tome_of_the_chaos_lord:rule:1"},{["kind"]="spell_damage_modifier",["spellIds"]={"spell_armageddon"},["target"]={["side"]="player",["races"]={"demon"}},["damageMultiplier"]=0.5,["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_chaos_lord:call_forth_avatar_of_chaos",["rule_id"]="tome_of_the_chaos_lord:call_forth_avatar_of_chaos:rule:1"},{["kind"]="conditional_damage",["amount"]=25,["onlyBaseAttacks"]=true,["attacker"]={["races"]={"demon"}},["condition"]={["defenderStatus"]="effect_burn"},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_chaos_lord:demonic_onslaught",["rule_id"]="tome_of_the_chaos_lord:demonic_onslaught:rule:1"},{["kind"]="triggered_effect",["event"]="enemy_original_death",["actions"]={{["action"]="stat_modifier",["stat"]="morale",["amount"]=-1,["duration"]="battle_end",["stacking"]="refresh",["recipient"]="all_enemies"}},["condition"]={["originalEnemyDeathsAtLeast"]=2},["limit"]={["perBattle"]=1},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_chaos_lord:incite_rebellion",["rule_id"]="tome_of_the_chaos_lord:incite_rebellion:rule:1"},{["kind"]="triggered_effect",["event"]="unit_kill",["actions"]={{["action"]="rage",["amount"]=8}},["source"]={["races"]={"demon"}},["victim"]={["originalEnemy"]=true},["limit"]={["resourceCapRound"]=16},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_chaos_lord:demonic_siphon",["rule_id"]="tome_of_the_chaos_lord:demonic_siphon:rule:1"},{["kind"]="unit_stat",["stat"]="attack",["amount"]=1,["target"]={["races"]={"human"},["attackType"]="magic"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_cleansing_flame",["rule_id"]="tome_of_the_cleansing_flame:rule:1"},{["kind"]="hero_stat",["stat"]="attack",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_cleansing_flame",["rule_id"]="tome_of_the_cleansing_flame:rule:2"},{["kind"]="triggered_effect",["trigger"]="enemy_stack_destroyed",["target"]={["races"]={"human"},["attackType"]="magic"},["sourceFilter"]={["original"]=true},["limit"]="once_per_actor_per_round",["victimFilter"]={["races"]={"undead","demon"},["original"]=true,["enemy"]=true,["excludePawns"]=true,["excludeSummons"]=true},["effects"]={{["kind"]="combat_restore",["restorePercentInitialHP"]=8,["minimumHP"]=250,["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["target"]="self"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_cleansing_flame:pureflame_staves",["rule_id"]="tome_of_the_cleansing_flame:pureflame_staves:rule:1"},{["kind"]="triggered_effect",["trigger"]="base_attack_hit",["target"]={["races"]={"human"},["attackType"]="magic"},["receiverFilter"]={["races"]={"undead","demon"}},["limit"]="once_per_actor_per_round",["chance"]=50,["effects"]={{["kind"]="apply_status",["status"]="burn",["target"]="receiver",["nativeDuration"]=true}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_cleansing_flame:zealous_ignition",["rule_id"]="tome_of_the_cleansing_flame:zealous_ignition:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_fire_rain",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_the_cleansing_flame:consecrating_firestorm",["rule_id"]="tome_of_the_cleansing_flame:consecrating_firestorm:rule:1"},{["kind"]="triggered_effect",["trigger"]="round_start",["target"]={["races"]={"human"},["armorType"]="heavy"},["condition"]={["selfStatus"]="burn"},["effects"]={{["kind"]="unit_stat",["stat"]="defense",["amount"]=4,["target"]="self",["duration"]="until_next_round",["stacking"]="refresh"},{["kind"]="unit_stat",["stat"]="resistance_fire",["amount"]=15,["target"]="self",["duration"]="until_next_round",["stacking"]="refresh"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_cleansing_flame:flame_blessed_champions",["rule_id"]="tome_of_the_cleansing_flame:flame_blessed_champions:rule:1"},{["kind"]="triggered_effect",["trigger"]="base_attack_hit",["target"]={["races"]={"human"},["armorType"]="heavy"},["condition"]={["enemyStatus"]="burn",["checkBeforeHit"]=true},["limit"]="once_per_actor_per_round",["sharedResourceCap"]={["resource"]="mana",["amount"]=6,["period"]="round"},["effects"]={{["kind"]="restore_hero_mana",["amount"]=2}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_cleansing_flame:pyre_templar",["rule_id"]="tome_of_the_cleansing_flame:pyre_templar:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=3,["basis"]="base",["target"]={["units"]={"bear_white","kbtome_spirit_snow"}},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_cold_dark",["rule_id"]="tome_of_the_cold_dark:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_cold_dark",["rule_id"]="tome_of_the_cold_dark:rule:2"},{["kind"]="triggered_effect",["trigger"]="base_attack_hit",["target"]={["units"]={"kbtome_spirit_snow"}},["limit"]="once_per_actor_per_round",["effects"]={{["kind"]="apply_status",["status"]="freeze",["target"]="receiver",["nativeDuration"]=true}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_cold_dark:flash_freeze",["rule_id"]="tome_of_the_cold_dark:flash_freeze:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_orb",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_the_cold_dark:veil_of_darkness",["rule_id"]="tome_of_the_cold_dark:veil_of_darkness:rule:1"},{["kind"]="triggered_effect",["trigger"]="received_base_melee_hit",["target"]={["units"]={"bear_white","kbtome_spirit_snow"}},["limit"]="once_per_actor_per_round",["effects"]={{["kind"]="unit_stat",["stat"]="speed",["amount"]=-1,["target"]="attacker",["minimumFinal"]=1,["duration"]="until_next_round",["stacking"]="refresh"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_cold_dark:summon_snow_spirit",["rule_id"]="tome_of_the_cold_dark:summon_snow_spirit:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_ice_serpent",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_the_cold_dark:marching_winter",["rule_id"]="tome_of_the_cold_dark:marching_winter:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_ice_serpent"},["refundManaAfterSuccessfulCast"]=4,["limit"]="once_per_player_per_round",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_cold_dark:frostling_transformation",["rule_id"]="tome_of_the_cold_dark:frostling_transformation:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=3,["target"]={["races"]={"dwarf"},["armorType"]="heavy",["side"]="player"},["relativeBase"]=true,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_construct",["rule_id"]="tome_of_the_construct:rule:1"},{["kind"]="hero_percent",["stat"]="battle_gold",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_construct",["rule_id"]="tome_of_the_construct:rule:2"},{["kind"]="triggered_effect",["event"]="receive_hit",["condition"]={["victim"]={["side"]="player",["units"]={"droideka","droideka_guard"}},["onlyBaseAttack"]=true,["isRetaliation"]=true},["action"]={["kind"]="modify_incoming_damage",["percent"]=-20},["phase"]="before_damage",["limit"]={["perRound"]=1,["scope"]="victim"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_construct:cascading_command_defend",["rule_id"]="tome_of_the_construct:cascading_command_defend:rule:1"},{["kind"]="triggered_effect",["event"]="base_hit",["condition"]={["attacker"]={["side"]="player",["units"]={"droideka","droideka_guard"}},["receiver"]={["side"]="enemy"},["notRetaliation"]=true,["attackerDistanceFromRoundStartMin"]=2},["action"]={["kind"]="modify_outgoing_damage",["percent"]=15},["phase"]="before_damage",["limit"]={["perRound"]=1,["scope"]="attacker",["consumeOn"]="first_eligible_attack"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_construct:cascading_command_reposition",["rule_id"]="tome_of_the_construct:cascading_command_reposition:rule:1"},{["kind"]="army_composition",["evaluateAt"]="battle_start",["requires"]={{["units"]={"droideka_guard"},["minimumStacks"]=1},{["units"]={"droideka"},["minimumStacks"]=1}},["effects"]={{["kind"]="unit_percent",["stat"]="health",["amount"]=10,["relativeBase"]=true,["target"]={["side"]="player",["units"]={"droideka","droideka_guard"}}}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_the_construct:bronze_golem",["rule_id"]="tome_of_the_construct:bronze_golem:rule:1"},{["kind"]="triggered_effect",["event"]="receive_hit",["condition"]={["victim"]={["side"]="player",["units"]={"droideka","droideka_guard"}},["attacker"]={["side"]="enemy"},["onlyBaseAttack"]=true,["positiveDamage"]=true},["action"]={["kind"]="stacking_named_buff",["id"]="construct_adaptation",["stat"]="defense",["amountPerStack"]=1,["maximumStacks"]=3,["duration"]="until_next_round",["recipient"]="victim"},["phase"]="after_damage",["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_construct:compounding_defense",["rule_id"]="tome_of_the_construct:compounding_defense:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_gizmo",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_the_construct:linked_minds",["rule_id"]="tome_of_the_construct:linked_minds:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_cosmos",["rule_id"]="tome_of_the_cosmos:rule:1"},{["kind"]="hero_stat",["stat"]="rage",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_cosmos",["rule_id"]="tome_of_the_cosmos:rule:2"},{["kind"]="hero_stat",["stat"]="attack",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_cosmos",["rule_id"]="tome_of_the_cosmos:rule:3"},{["kind"]="hero_stat",["stat"]="defense",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_cosmos",["rule_id"]="tome_of_the_cosmos:rule:4"},{["kind"]="hero_stat",["stat"]="intellect",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_cosmos",["rule_id"]="tome_of_the_cosmos:rule:5"},{["kind"]="hero_percent",["stat"]="hero_experience",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_cosmos",["rule_id"]="tome_of_the_cosmos:rule:6"},{["kind"]="hero_percent",["stat"]="pet_experience",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_cosmos",["rule_id"]="tome_of_the_cosmos:rule:7"},{["kind"]="hero_percent",["stat"]="battle_gold",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_cosmos",["rule_id"]="tome_of_the_cosmos:rule:8"},{["kind"]="hero_stat",["stat"]="leadership",["amount"]=200,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_cosmos",["rule_id"]="tome_of_the_cosmos:rule:9"},{["kind"]="composition_bonus",["snapshot"]="battle_start",["condition"]={["distinctRacesAtLeast"]=3},["effects"]={{["kind"]="unit_percent",["stat"]="damage",["amount"]=10,["target"]={["side"]="player"}},{["kind"]="spell_power",["component"]="damage",["amount"]=10,["spellIds"]="all_damaging_hero_spells"}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_the_cosmos:summon_avatar_of_the_cosmos",["rule_id"]="tome_of_the_cosmos:summon_avatar_of_the_cosmos:rule:1"},{["kind"]="composition_bonus",["snapshot"]="battle_start",["condition"]={["distinctAttackTypesAtLeast"]=3},["effects"]={{["kind"]="triggered_effect",["event"]="round_start",["actions"]={{["action"]="mana",["amount"]=4},{["action"]="rage",["amount"]=4}},["rounds"]={2,3,4}}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_the_cosmos:cosmos_awakening",["rule_id"]="tome_of_the_cosmos:cosmos_awakening:rule:1"},{["kind"]="triggered_effect",["event"]="receive_base_hit",["actions"]={{["action"]="adaptive_resistance",["amount"]=15,["damageType"]="attacker_largest_base_damage_component",["duration"]="round_end",["tieOrder"]={"physical","poison","fire","magic","astral"}}},["limit"]={["perDefenderRound"]=1},["phase"]="after_damage",["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_cosmos:prismatic_balance",["rule_id"]="tome_of_the_cosmos:prismatic_balance:rule:1"},{["kind"]="hero_stat",["stat"]="defense",["amount"]=15,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_creator",["rule_id"]="tome_of_the_creator:rule:1"},{["kind"]="unit_stat",["stat"]="speed",["amount"]=1,["target"]={["units"]={"giant","cyclop"}},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_creator:call_the_titan_of_the_earth",["rule_id"]="tome_of_the_creator:call_the_titan_of_the_earth:rule:1"},{["kind"]="conditional_damage",["amount"]=20,["onlyBaseAttacks"]=true,["attacker"]={["units"]={"giant","cyclop"}},["condition"]={["melee"]=true},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_creator:call_the_titan_of_the_earth",["rule_id"]="tome_of_the_creator:call_the_titan_of_the_earth:rule:2"},{["kind"]="spell_modifier",["spellIds"]={"spell_rockfall","spell_quake"},["powerPercent"]=35,["component"]="damage",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_creator:tectonic_shatter",["rule_id"]="tome_of_the_creator:tectonic_shatter:rule:1"},{["kind"]="conditional_damage",["amount"]=25,["onlyBaseAttacks"]=true,["attacker"]={["attackType"]="siege"},["defender"]={["armorType"]="fortified"},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_creator:create_earthshatter_engines",["rule_id"]="tome_of_the_creator:create_earthshatter_engines:rule:1"},{["kind"]="combat_restore",["target"]={["featuresAny"]={"mech","golem"},["originalAlly"]=true},["restorePercentInitialHP"]=12,["minimumHP"]=1000,["rounds"]={3,5},["selection"]="all",["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["implementationStatus"]="proposal",["implementationFamily"]="troop_restoration",["owner_id"]="tome_of_the_creator:shaper_s_touch",["rule_id"]="tome_of_the_creator:shaper_s_touch:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=5,["target"]={["group"]="vampires"},["relativeBase"]=true,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_crimson_reign",["rule_id"]="tome_of_the_crimson_reign:rule:1"},{["kind"]="hero_stat",["stat"]="leadership",["amount"]=350,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_crimson_reign",["rule_id"]="tome_of_the_crimson_reign:rule:2"},{["kind"]="triggered_effect",["event"]="hero_spell_success",["actions"]={{["action"]="mana",["amount"]=4}},["spellIds"]={"spell_sacrifice"},["limit"]={["perArmyRound"]=1},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_crimson_reign:tears_of_the_crimson_sovereign",["rule_id"]="tome_of_the_crimson_reign:tears_of_the_crimson_sovereign:rule:1"},{["kind"]="incoming_damage",["amount"]=-30,["target"]={["group"]="vampires"},["condition"]={["retaliation"]=true},["onlyBaseAttacks"]=true,["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_crimson_reign:mantle_of_the_blood_noble",["rule_id"]="tome_of_the_crimson_reign:mantle_of_the_blood_noble:rule:1"},{["kind"]="combat_restore",["target"]={["group"]="vampires",["originalAlly"]=true},["restorePercentInitialHP"]=12,["minimumHP"]=400,["rounds"]={3,5},["selection"]="all",["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["implementationStatus"]="proposal",["implementationFamily"]="troop_restoration",["owner_id"]="tome_of_the_crimson_reign:gift_of_the_old_blood",["rule_id"]="tome_of_the_crimson_reign:gift_of_the_old_blood:rule:1"},{["kind"]="triggered_effect",["event"]="unit_kill",["actions"]={{["action"]="stat_modifier",["stat"]="attack",["amount"]=3,["duration"]="next_round_end",["stacking"]="refresh",["recipient"]="killer"}},["source"]={["group"]="vampires"},["victim"]={["originalEnemy"]=true,["eligibility"]="living"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_crimson_reign:summon_blood_exarch",["rule_id"]="tome_of_the_crimson_reign:summon_blood_exarch:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=10,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_crucible",["rule_id"]="tome_of_the_crucible:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_fire_ball"},["powerPercent"]=20,["component"]="damage",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_crucible:lava_burst",["rule_id"]="tome_of_the_crucible:lava_burst:rule:1"},{["kind"]="triggered_effect",["event"]="unit_kill",["actions"]={{["action"]="area_status",["status"]="burn",["center"]="victim_cell",["radius"]=1,["chance"]=50,["recipient"]="enemy"}},["victim"]={["originalEnemy"]=true,["statusBeforeDeath"]="effect_burn"},["limit"]={["perArmyRound"]=1},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_crucible:pyroclastic_eruption",["rule_id"]="tome_of_the_crucible:pyroclastic_eruption:rule:1"},{["kind"]="composition_bonus",["snapshot"]="battle_start",["condition"]={["distinctUnitsWithAttackType"]="siege",["atLeast"]=2},["effects"]={{["kind"]="triggered_effect",["event"]="hero_spell_success",["actions"]={{["action"]="mana",["amount"]=5}},["spellIds"]={"spell_rockfall"}}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_the_crucible:meteor_shower",["rule_id"]="tome_of_the_crucible:meteor_shower:rule:1"},{["kind"]="conditional_damage",["amount"]=20,["onlyBaseAttacks"]=true,["attacker"]={["attackType"]="siege"},["condition"]={["defenderStatus"]="effect_burn"},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_crucible:meteor_imbuement",["rule_id"]="tome_of_the_crucible:meteor_imbuement:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=5,["target"]={["races"]={"demon"}},["relativeBase"]=true,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_demon_gate",["rule_id"]="tome_of_the_demon_gate:rule:1"},{["kind"]="hero_stat",["stat"]="rage",["amount"]=6,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_demon_gate",["rule_id"]="tome_of_the_demon_gate:rule:2"},{["kind"]="composition_bonus",["snapshot"]="battle_start",["condition"]={["race"]="demon",["distinctUnitsAtLeast"]=3},["effects"]={{["kind"]="spell_modifier",["spellIds"]={"spell_demonologist"},["powerPercent"]=25,["component"]="summon"}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_the_demon_gate:sacrificial_slaughter",["rule_id"]="tome_of_the_demon_gate:sacrificial_slaughter:rule:1"},{["kind"]="summon_modifier",["spellId"]="spell_demonologist",["target"]={["races"]={"demon"}},["effects"]={{["action"]="stat_modifier",["stat"]="initiative",["amount"]=1,["duration"]="spawn_round_and_next",["stacking"]="refresh"}},["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_demon_gate:demonic_summoning",["rule_id"]="tome_of_the_demon_gate:demonic_summoning:rule:1"},{["kind"]="triggered_effect",["event"]="unit_kill",["actions"]={{["action"]="stat_modifier",["stat"]="attack",["amount"]=2,["duration"]="battle_end",["stacking"]="add_capped",["recipient"]="killer",["cap"]=6}},["source"]={["races"]={"demon"},["originalAlly"]=true},["victim"]={["originalEnemy"]=true},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_demon_gate:fight_for_power",["rule_id"]="tome_of_the_demon_gate:fight_for_power:rule:1"},{["kind"]="conditional_damage",["amount"]=20,["onlyBaseAttacks"]=true,["attacker"]={["units"]={"imp","imp2"}},["condition"]={["otherAllyAdjacentToDefender"]=true},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_demon_gate:gremlin_ambushers",["rule_id"]="tome_of_the_demon_gate:gremlin_ambushers:rule:1"},{["kind"]="composition_bonus",["snapshot"]="battle_start",["condition"]={["hasRace"]="demon",["distinctRacesAtLeast"]=2},["effects"]={{["kind"]="unit_stat",["stat"]="morale",["amount"]=1,["target"]={["races"]={"demon"}}}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_the_demon_gate:demonkin",["rule_id"]="tome_of_the_demon_gate:demonkin:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_inferno_dragon",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_the_demon_gate:summon_balor",["rule_id"]="tome_of_the_demon_gate:summon_balor:rule:1"},{["kind"]="unit_stat",["stat"]="attack",["amount"]=1,["target"]={["races"]={"undead"},["attackType"]="magic",["armorType"]="unarmored",["side"]="player"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_doomherald",["rule_id"]="tome_of_the_doomherald:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=2,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_doomherald",["rule_id"]="tome_of_the_doomherald:rule:2"},{["kind"]="army_composition",["evaluateAt"]="battle_start",["requires"]={{["races"]={"undead"},["minimumStacks"]=2}},["effects"]={{["kind"]="round_effect",["rounds"]={1},["target"]={["side"]="enemy",["excludeRaces"]={"undead","demon"},["excludeFeatures"]={"mech","pawn","golem"},["excludeBosses"]=true,["requiresWorkingMorale"]=true},["action"]={["kind"]="named_stat_buff",["id"]="doomherald_despair",["stat"]="morale",["amount"]=-1,["duration"]="until_next_round",["stacking"]="refresh"}}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_the_doomherald:cause_despair",["rule_id"]="tome_of_the_doomherald:cause_despair:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_scare",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_the_doomherald:prelude_of_doom",["rule_id"]="tome_of_the_doomherald:prelude_of_doom:rule:1"},{["kind"]="conditional_damage",["amount"]=15,["target"]={["side"]="player",["units"]={"ghost","ghost2"}},["enemyMoraleBelow"]=0,["onlyBaseAttacks"]=true,["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_doomherald:summon_corrupt_soul",["rule_id"]="tome_of_the_doomherald:summon_corrupt_soul:rule:1"},{["kind"]="conditional_damage",["amount"]=12,["target"]={["side"]="player"},["enemyStatus"]="spell_scare",["onlyBaseAttacks"]=true,["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_doomherald:cruel_weaponry",["rule_id"]="tome_of_the_doomherald:cruel_weaponry:rule:1"},{["kind"]="triggered_effect",["event"]="base_hit",["condition"]={["attacker"]={["side"]="player",["units"]={"vampire","vampire2","bat","bat2"}},["receiver"]={["side"]="enemy",["moraleBelow"]=0},["positiveDamage"]=true,["notRetaliation"]=true},["action"]={["kind"]="hero_resource",["resource"]="mana",["amount"]=2,["capAtHeroMaximum"]=true},["phase"]="after_damage",["limit"]={["perRound"]=1,["scope"]="player",["resourceBudgetPerBattle"]=8},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_doomherald:joy_siphoners",["rule_id"]="tome_of_the_doomherald:joy_siphoners:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=3,["basis"]="base",["target"]={["races"]={"dwarf"},["attackType"]="siege"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_dreadnought",["rule_id"]="tome_of_the_dreadnought:rule:1"},{["kind"]="hero_stat",["stat"]="attack",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_dreadnought",["rule_id"]="tome_of_the_dreadnought:rule:2"},{["kind"]="unlock_spell",["spellId"]="spell_armor",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_the_dreadnought:warding_metals",["rule_id"]="tome_of_the_dreadnought:warding_metals:rule:1"},{["kind"]="triggered_effect",["trigger"]="base_attack_hit",["target"]={["attackType"]="siege"},["limit"]="once_per_actor_per_round",["effects"]={{["kind"]="unit_stat",["stat"]="defense",["amount"]=-4,["target"]="receiver",["duration"]="until_next_round",["stacking"]="refresh"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_dreadnought:construct_great_bombard",["rule_id"]="tome_of_the_dreadnought:construct_great_bombard:rule:1"},{["kind"]="formation_restore",["restorePercentInitialHP"]=8,["minimumHP"]=300,["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["sourceTarget"]={["units"]={"droideka"}},["receiverTarget"]={["units"]={"droideka_guard"}},["radius"]=1,["rounds"]={2,4},["selection"]="all_eligible_unique",["implementationStatus"]="proposal",["implementationFamily"]="formation_rules",["owner_id"]="tome_of_the_dreadnought:tuning_kits",["rule_id"]="tome_of_the_dreadnought:tuning_kits:rule:1"},{["kind"]="unit_stat",["stat"]="defense",["amount"]=1,["target"]={["races"]={"dwarf"},["armorType"]="heavy",["side"]="player"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_dungeon_depths",["rule_id"]="tome_of_the_dungeon_depths:rule:1"},{["kind"]="hero_stat",["stat"]="defense",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_dungeon_depths",["rule_id"]="tome_of_the_dungeon_depths:rule:2"},{["kind"]="triggered_effect",["event"]="base_hit",["condition"]={["attacker"]={["side"]="player",["races"]={"dwarf"}},["receiver"]={["side"]="enemy"},["attackRange"]="melee",["notRetaliation"]=true},["action"]={["kind"]="modify_outgoing_damage",["percent"]=15},["phase"]="before_damage",["limit"]={["perBattle"]=1,["scope"]="attacker"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_dungeon_depths:raiders_of_the_deep",["rule_id"]="tome_of_the_dungeon_depths:raiders_of_the_deep:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_trap",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_the_dungeon_depths:dungeon_hazard",["rule_id"]="tome_of_the_dungeon_depths:dungeon_hazard:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_trap"},["parameter"]="power",["amount"]=20,["operation"]="percent",["component"]="damage",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_dungeon_depths:underground_discipline",["rule_id"]="tome_of_the_dungeon_depths:underground_discipline:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_trap"},["parameter"]="mana_refund",["amount"]=1,["operation"]="add",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_dungeon_depths:underground_discipline",["rule_id"]="tome_of_the_dungeon_depths:underground_discipline:rule:2"},{["kind"]="spell_modifier",["spellIds"]={"spell_necromancy"},["powerPercent"]=10,["component"]="summon",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_eternal_lord",["rule_id"]="tome_of_the_eternal_lord:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=20,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_eternal_lord",["rule_id"]="tome_of_the_eternal_lord:rule:2"},{["kind"]="triggered_effect",["event"]="round_start",["actions"]={{["action"]="apply_status",["status"]="poison",["strength"]="native"}},["rounds"]={1},["target"]={["side"]="enemy",["eligibility"]="living",["excludeBosses"]=true},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_eternal_lord:withering_mist",["rule_id"]="tome_of_the_eternal_lord:withering_mist:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_necromancy"},["powerPercent"]=30,["component"]="summon",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_eternal_lord:raise_undead_army",["rule_id"]="tome_of_the_eternal_lord:raise_undead_army:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_death_star"},["powerPercent"]=30,["component"]="damage",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_eternal_lord:true_death_magic",["rule_id"]="tome_of_the_eternal_lord:true_death_magic:rule:1"},{["kind"]="combat_restore",["target"]={["races"]={"undead"},["originalAlly"]=true},["restorePercentInitialHP"]=30,["minimumHP"]=2000,["rounds"]={3,5},["selection"]="most_missing_total_hp",["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["implementationStatus"]="proposal",["implementationFamily"]="troop_restoration",["owner_id"]="tome_of_the_eternal_lord:battlefield_reanimation",["rule_id"]="tome_of_the_eternal_lord:battlefield_reanimation:rule:1"},{["kind"]="hero_stat",["stat"]="leadership",["amount"]=4000,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_god_emperor",["rule_id"]="tome_of_the_god_emperor:rule:1"},{["kind"]="triggered_effect",["event"]="unit_kill",["actions"]={{["action"]="stat_modifier",["stat"]="attack",["amount"]=3,["duration"]="round_end",["stacking"]="refresh",["recipient"]={["eligibility"]="living",["originalAlly"]=true}},{["action"]="stat_modifier",["stat"]="defense",["amount"]=3,["duration"]="round_end",["stacking"]="refresh",["recipient"]={["eligibility"]="living",["originalAlly"]=true}}},["source"]={["originalAlly"]=true},["victim"]={["originalEnemy"]=true},["limit"]={["perArmyRound"]=1},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_god_emperor:exalted_champion",["rule_id"]="tome_of_the_god_emperor:exalted_champion:rule:1"},{["kind"]="lethal_guard",["target"]={["originalAlly"]=true,["eligibility"]="living"},["sourceKind"]="base_attack",["leaveTotalHp"]=1,["limit"]={["perActorBattle"]=1},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_god_emperor:divine_protection",["rule_id"]="tome_of_the_god_emperor:divine_protection:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_angel_avenger"},["durationAdd"]=2,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_god_emperor:wrath_of_the_emperor",["rule_id"]="tome_of_the_god_emperor:wrath_of_the_emperor:rule:1"},{["kind"]="combat_restore",["target"]={["eligibility"]="living",["originalAlly"]=true},["restorePercentInitialHP"]=20,["minimumHP"]=1500,["rounds"]={3},["selection"]="all",["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["implementationStatus"]="proposal",["implementationFamily"]="troop_restoration",["owner_id"]="tome_of_the_god_emperor:mass_revive",["rule_id"]="tome_of_the_god_emperor:mass_revive:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=5,["target"]={["eligibility"]="living_with_plants"},["relativeBase"]=true,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_goddess_of_nature",["rule_id"]="tome_of_the_goddess_of_nature:rule:1"},{["kind"]="hero_percent",["stat"]="hero_experience",["amount"]=20,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_goddess_of_nature",["rule_id"]="tome_of_the_goddess_of_nature:rule:2"},{["kind"]="hero_percent",["stat"]="pet_experience",["amount"]=20,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_goddess_of_nature",["rule_id"]="tome_of_the_goddess_of_nature:rule:3"},{["kind"]="triggered_effect",["event"]="round_start",["actions"]={{["action"]="remove_status",["statuses"]={"effect_burn","effect_poison","effect_freeze"}}},["rounds"]={2},["target"]={["eligibility"]="living_with_plants"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_goddess_of_nature:forest_awareness",["rule_id"]="tome_of_the_goddess_of_nature:forest_awareness:rule:1"},{["kind"]="composition_bonus",["snapshot"]="battle_start",["condition"]={["group"]="beasts",["distinctUnitsAtLeast"]=3},["effects"]={{["kind"]="unit_stat",["stat"]="speed",["amount"]=1,["target"]={["group"]="beasts"}}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_the_goddess_of_nature:force_of_nature",["rule_id"]="tome_of_the_goddess_of_nature:force_of_nature:rule:1"},{["kind"]="combat_restore",["target"]={["eligibility"]="living_with_plants",["originalAlly"]=true},["restorePercentInitialHP"]=8,["minimumHP"]=750,["rounds"]={2,4},["selection"]="all",["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["implementationStatus"]="proposal",["implementationFamily"]="troop_restoration",["owner_id"]="tome_of_the_goddess_of_nature:mass_rejuvenation",["rule_id"]="tome_of_the_goddess_of_nature:mass_rejuvenation:rule:1"},{["kind"]="unit_stat",["stat"]="defense",["amount"]=1,["target"]={["races"]={"undead"},["attackType"]="normal"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_great_transformation",["rule_id"]="tome_of_the_great_transformation:rule:1"},{["kind"]="hero_stat",["stat"]="leadership",["amount"]=200,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_great_transformation",["rule_id"]="tome_of_the_great_transformation:rule:2"},{["kind"]="unlock_spell",["spellId"]="spell_plague",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_the_great_transformation:desecrate_structure",["rule_id"]="tome_of_the_great_transformation:desecrate_structure:rule:1"},{["kind"]="triggered_effect",["trigger"]="enemy_stack_destroyed",["target"]={["races"]={"undead"},["attackType"]="magic"},["limit"]="once_per_player_per_round",["victimFilter"]={["original"]=true,["enemy"]=true,["excludePawns"]=true,["excludeSummons"]=true},["effects"]={{["kind"]="restore_hero_mana",["amount"]=5}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_great_transformation:domain_of_death",["rule_id"]="tome_of_the_great_transformation:domain_of_death:rule:1"},{["kind"]="triggered_effect",["trigger"]="received_base_melee_hit",["target"]={["units"]={"zombie","zombie2","spider_undead"}},["limit"]="once_per_actor_per_round",["effects"]={{["kind"]="apply_status",["status"]="poison",["target"]="attacker",["nativeDuration"]=true,["requireLivingTarget"]=true}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_great_transformation:fetid_legion",["rule_id"]="tome_of_the_great_transformation:fetid_legion:rule:1"},{["kind"]="army_composition",["evaluate"]="battle_start",["requireAll"]={{["races"]={"undead"},["minimumStacks"]=1}},["countOnlyOriginal"]=true,["target"]={["races"]={"human","elf"}},["effects"]={{["kind"]="unit_stat",["stat"]="morale",["amount"]=1,["respectMoraleImmunity"]=true}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_the_great_transformation:wightborn",["rule_id"]="tome_of_the_great_transformation:wightborn:rule:1"},{["kind"]="triggered_effect",["trigger"]="enemy_stack_destroyed",["target"]={["races"]={"undead"},["attackType"]="hero"},["sourceFilter"]={["original"]=true},["limit"]="once_per_actor_per_battle",["victimFilter"]={["original"]=true,["enemy"]=true,["excludePawns"]=true,["excludeSummons"]=true},["effects"]={{["kind"]="combat_restore",["restorePercentInitialHP"]=12,["minimumHP"]=500,["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["target"]="self"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_great_transformation:bone_dragon_reanimation",["rule_id"]="tome_of_the_great_transformation:bone_dragon_reanimation:rule:1"},{["kind"]="unit_stat",["stat"]="attack",["amount"]=1,["target"]={["races"]={"human"},["attackType"]="magic",["armorType"]="unarmored",["side"]="player"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_inquisition",["rule_id"]="tome_of_the_inquisition:rule:1"},{["kind"]="hero_stat",["stat"]="intellect",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_inquisition",["rule_id"]="tome_of_the_inquisition:rule:2"},{["kind"]="unlock_spell",["spellId"]="spell_demon_slayer",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_the_inquisition:inquisitor",["rule_id"]="tome_of_the_inquisition:inquisitor:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_defenseless"},["parameter"]="duration",["amount"]=1,["operation"]="add",["maximumDuration"]=4,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_inquisition:mass_condemnation",["rule_id"]="tome_of_the_inquisition:mass_condemnation:rule:1"},{["kind"]="conditional_damage",["amount"]=10,["target"]={["side"]="player"},["enemyStatus"]="spell_slow",["onlyBaseAttacks"]=true,["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_inquisition:burden_of_guilt",["rule_id"]="tome_of_the_inquisition:burden_of_guilt:rule:1"},{["kind"]="triggered_effect",["event"]="base_hit",["condition"]={["attacker"]={["side"]="player",["races"]={"human"},["attackType"]="magic",["range"]="ranged"},["receiver"]={["side"]="enemy"},["positiveDamage"]=true,["notRetaliation"]=true},["action"]={["kind"]="native_status",["status"]="shock",["chance"]=15},["phase"]="after_damage",["limit"]={["perRound"]=1,["scope"]="attacker",["consumeOn"]="first_eligible_attack"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_inquisition:inquisitor_s_mark",["rule_id"]="tome_of_the_inquisition:inquisitor_s_mark:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_exorcism",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_the_inquisition:summon_lightbringer",["rule_id"]="tome_of_the_inquisition:summon_lightbringer:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=10,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_reaper",["rule_id"]="tome_of_the_reaper:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_souldrain",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_the_reaper:soul_siphon_ritual",["rule_id"]="tome_of_the_reaper:soul_siphon_ritual:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_necromancy"},["powerPercent"]=20,["component"]="summon",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_reaper:greater_reanimation",["rule_id"]="tome_of_the_reaper:greater_reanimation:rule:1"},{["kind"]="triggered_effect",["event"]="unit_kill",["actions"]={{["action"]="mana",["amount"]=4}},["victim"]={["originalEnemy"]=true},["limit"]={["resourceCapBattle"]=12},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_reaper:harvest_population",["rule_id"]="tome_of_the_reaper:harvest_population:rule:1"},{["kind"]="conditional_damage",["amount"]=20,["onlyBaseAttacks"]=true,["condition"]={["defenderTotalHpAtMostInitialPercent"]=30},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_reaper:marked_for_death",["rule_id"]="tome_of_the_reaper:marked_for_death:rule:1"},{["kind"]="triggered_effect",["event"]="unit_kill",["actions"]={{["action"]="stat_modifier",["stat"]="defense",["amount"]=4,["duration"]="round_end",["stacking"]="refresh",["recipient"]={["races"]={"undead"}}}},["source"]={["units"]={"necromant","blackknight"}},["victim"]={["originalEnemy"]=true},["limit"]={["perArmyRound"]=1},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_reaper:summon_reaper",["rule_id"]="tome_of_the_reaper:summon_reaper:rule:1"},{["kind"]="unit_stat",["stat"]="resistance_physical",["amount"]=3,["target"]={["races"]={"undead"}},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_revenant",["rule_id"]="tome_of_the_revenant:rule:1"},{["kind"]="hero_stat",["stat"]="defense",["amount"]=2,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_revenant",["rule_id"]="tome_of_the_revenant:rule:2"},{["kind"]="conditional_damage",["amount"]=30,["onlyBaseAttacks"]=true,["attacker"]={["units"]={"blackknight"}},["condition"]={["retaliation"]=true},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_revenant:unholy_champion",["rule_id"]="tome_of_the_revenant:unholy_champion:rule:1"},{["kind"]="composition_bonus",["snapshot"]="battle_start",["condition"]={["hasRace"]="undead"},["effects"]={{["kind"]="unit_stat",["stat"]="morale",["amount"]=1,["target"]={["units"]={"priest","priest2","paladin"}}}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_the_revenant:revenant_whispers",["rule_id"]="tome_of_the_revenant:revenant_whispers:rule:1"},{["kind"]="triggered_effect",["event"]="round_start",["actions"]={{["action"]="stat_modifier",["stat"]="attack",["amount"]=4,["duration"]="round_end",["stacking"]="refresh"}},["target"]={["races"]={"undead"},["originalAlly"]=true},["condition"]={["currentCountAtMostInitialPercent"]=50},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_revenant:undead_resentment",["rule_id"]="tome_of_the_revenant:undead_resentment:rule:1"},{["kind"]="combat_restore",["target"]={["races"]={"undead"},["originalAlly"]=true},["restorePercentInitialHP"]=15,["minimumHP"]=700,["rounds"]={3},["selection"]="most_missing_total_hp",["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["implementationStatus"]="proposal",["implementationFamily"]="troop_restoration",["owner_id"]="tome_of_the_revenant:summon_fallen_angel",["rule_id"]="tome_of_the_revenant:summon_fallen_angel:rule:1"},{["kind"]="status_chance",["status"]="shock",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_stormborne",["rule_id"]="tome_of_the_stormborne:rule:1"},{["kind"]="hero_stat",["stat"]="mana",["amount"]=4,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_the_stormborne",["rule_id"]="tome_of_the_stormborne:rule:2"},{["kind"]="incoming_damage",["amount"]=-25,["target"]={["group"]="sea_raiders"},["condition"]={["retaliation"]=true},["limit"]={["perDefenderRound"]=1},["onlyBaseAttacks"]=true,["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_stormborne:bounty_of_the_sea",["rule_id"]="tome_of_the_stormborne:bounty_of_the_sea:rule:1"},{["kind"]="triggered_effect",["event"]="round_start",["actions"]={{["action"]="remove_status",["statuses"]={"effect_burn"}}},["rounds"]={2,4},["target"]={["side"]="player"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_the_stormborne:downpour",["rule_id"]="tome_of_the_stormborne:downpour:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_lightning"},["powerPercent"]=20,["component"]="damage",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_the_stormborne:lightning_storm",["rule_id"]="tome_of_the_stormborne:lightning_storm:rule:1"},{["kind"]="conditional_damage",["amount"]=20,["onlyBaseAttacks"]=true,["attacker"]={["groupsAny"]={"snakes","lizards"}},["condition"]={["defenderStatus"]="effect_poison"},["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_stormborne:naga_transformation",["rule_id"]="tome_of_the_stormborne:naga_transformation:rule:1"},{["kind"]="critical_rule",["chance"]=100,["condition"]={["defenderStatus"]="effect_shock"},["limit"]={["perActorRound"]=1},["onlyBaseAttacks"]=true,["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_the_stormborne:stormbringer",["rule_id"]="tome_of_the_stormborne:stormbringer:rule:1"},{["kind"]="unit_stat",["stat"]="attack",["amount"]=1,["target"]={["units"]={"assassin","witch_hunter"}},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_torment",["rule_id"]="tome_of_torment:rule:1"},{["kind"]="hero_stat",["stat"]="attack",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_torment",["rule_id"]="tome_of_torment:rule:2"},{["kind"]="triggered_effect",["trigger"]="base_critical_hit",["target"]={["units"]={"assassin","witch_hunter","vampire","vampire2","bat","bat2"}},["limit"]="once_per_actor_per_round",["sharedAcrossForms"]=true,["effects"]={{["kind"]="apply_status",["status"]="poison",["target"]="receiver",["nativeDuration"]=true}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_torment:tormenting_imbuement",["rule_id"]="tome_of_torment:tormenting_imbuement:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_smile_skull",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_torment:agonize",["rule_id"]="tome_of_torment:agonize:rule:1"},{["kind"]="conditional_damage",["direction"]="incoming",["amount"]=-30,["target"]={["units"]={"assassin","witch_hunter","vampire","vampire2","bat","bat2"}},["onlyBaseAttacks"]=true,["requireRetaliation"]=true,["limit"]="once_per_receiver_per_round",["sharedAcrossForms"]=true,["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_torment:painbound",["rule_id"]="tome_of_torment:painbound:rule:1"},{["kind"]="triggered_effect",["trigger"]="base_attack_hit",["target"]={["units"]={"assassin","witch_hunter","vampire","vampire2","bat","bat2"}},["condition"]={["enemyStatus"]="poison",["checkBeforeHit"]=true},["limit"]="once_per_actor_per_round",["sharedAcrossForms"]=true,["sourceFilter"]={["original"]=true},["effects"]={{["kind"]="combat_restore",["restorePercentInitialHP"]=5,["minimumHP"]=150,["capInitialSize"]=true,["excludeSummons"]=true,["excludeDestroyed"]=true,["target"]="self"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_torment:pain_bringer",["rule_id"]="tome_of_torment:pain_bringer:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=3,["basis"]="base",["target"]={["races"]={"dwarf"},["armorType"]="heavy"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_transmutation",["rule_id"]="tome_of_transmutation:rule:1"},{["kind"]="hero_percent",["stat"]="battle_gold",["amount"]=4,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_transmutation",["rule_id"]="tome_of_transmutation:rule:2"},{["kind"]="triggered_effect",["trigger"]="base_attack_hit",["target"]={["races"]={"dwarf"},["attackType"]="pierce"},["limit"]="once_per_actor_per_round",["effects"]={{["kind"]="unit_stat",["stat"]="defense",["amount"]=-4,["target"]="receiver",["duration"]="until_next_round",["stacking"]="refresh"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_transmutation:melt_armor",["rule_id"]="tome_of_transmutation:melt_armor:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_stone_skin"},["refundManaAfterSuccessfulCast"]=3,["limit"]="once_per_player_per_round",["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_transmutation:transmuter",["rule_id"]="tome_of_transmutation:transmuter:rule:1"},{["kind"]="spell_modifier",["spellIds"]={"spell_anger_management"},["manaRestoredPercent"]=20,["preserveRageCost"]=true,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_transmutation:transmute_resources",["rule_id"]="tome_of_transmutation:transmute_resources:rule:1"},{["kind"]="triggered_effect",["trigger"]="round_start",["target"]={["armorType"]="heavy"},["condition"]={["selfStatus"]="burn"},["effects"]={{["kind"]="unit_stat",["stat"]="resistance_fire",["amount"]=12,["target"]="self",["duration"]="until_next_round",["stacking"]="refresh"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_transmutation:adaptive_armor",["rule_id"]="tome_of_transmutation:adaptive_armor:rule:1"},{["kind"]="triggered_effect",["trigger"]="round_start",["target"]={["armorType"]="heavy"},["condition"]={["selfStatus"]="shock"},["effects"]={{["kind"]="unit_stat",["stat"]="resistance_magic",["amount"]=12,["target"]="self",["duration"]="until_next_round",["stacking"]="refresh"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_transmutation:adaptive_armor",["rule_id"]="tome_of_transmutation:adaptive_armor:rule:2"},{["kind"]="conditional_damage",["amount"]=20,["target"]={["armorTypes"]={"heavy","fortified"}},["onlyBaseAttacks"]=true,["requireRetaliation"]=true,["limit"]="once_per_actor_per_round",["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_transmutation:steel_skin",["rule_id"]="tome_of_transmutation:steel_skin:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=3,["basis"]="base",["target"]={["units"]={"bear","bear2","bear_white"}},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_vigor",["rule_id"]="tome_of_vigor:rule:1"},{["kind"]="hero_stat",["stat"]="leadership",["amount"]=200,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_vigor",["rule_id"]="tome_of_vigor:rule:2"},{["kind"]="spell_modifier",["spellIds"]={"spell_animal_call"},["summonBudgetPercent"]=20,["implementationStatus"]="proposal",["implementationFamily"]="spell_rules",["owner_id"]="tome_of_vigor:call_greater_animal",["rule_id"]="tome_of_vigor:call_greater_animal:rule:1"},{["kind"]="army_composition",["evaluate"]="battle_start",["minimumDistinctGroups"]=3,["groups"]={{["units"]={"bear","bear2","bear_white"}},{["units"]={"graywolf","wolf"}},{["units"]={"hyena"}},{["units"]={"snake","snake_green","snake_royal"}},{["units"]={"spider","spider_fire","spider_venom"}},{["units"]={"griffin","griffin2"}}},["countOnlyOriginal"]=true,["target"]={["units"]={"bear","bear2","bear_white","graywolf","wolf","hyena","snake","snake_green","snake_royal","spider","spider_fire","spider_venom","griffin","griffin2"}},["effects"]={{["kind"]="unit_stat",["stat"]="morale",["amount"]=1,["respectMoraleImmunity"]=true}},["implementationStatus"]="proposal",["implementationFamily"]="army_composition",["owner_id"]="tome_of_vigor:totem_of_the_wild",["rule_id"]="tome_of_vigor:totem_of_the_wild:rule:1"},{["kind"]="conditional_damage",["amount"]=15,["target"]={["units"]={"bear","bear2","bear_white","graywolf","wolf","hyena","snake","snake_green","snake_royal","spider","spider_fire","spider_venom","griffin","griffin2"}},["onlyBaseAttacks"]=true,["excludeRetaliation"]=true,["condition"]={["receiverEarlierHitByDifferentActorMatching"]={["units"]={"bear","bear2","bear_white","graywolf","wolf","hyena","snake","snake_green","snake_royal","spider","spider_fire","spider_venom","griffin","griffin2"}},["period"]="round"},["limit"]="once_per_actor_receiver_pair_per_round",["implementationStatus"]="proposal",["implementationFamily"]="damage_rules",["owner_id"]="tome_of_vigor:empowered_beasts",["rule_id"]="tome_of_vigor:empowered_beasts:rule:1"},{["kind"]="triggered_effect",["trigger"]="received_base_hit",["target"]={["units"]={"bear","bear2","bear_white"}},["limit"]="once_per_actor_per_round",["effects"]={{["kind"]="attack_charge",["target"]="self",["damagePercent"]=30,["consumeOn"]="next_retaliation",["expires"]="next_round",["stacking"]="refresh"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_vigor:supergrowth",["rule_id"]="tome_of_vigor:supergrowth:rule:1"},{["kind"]="triggered_effect",["trigger"]="enemy_stack_destroyed",["target"]={["units"]={"bear","bear2","bear_white","graywolf","wolf","hyena","snake","snake_green","snake_royal","spider","spider_fire","spider_venom","griffin","griffin2"}},["sourceFilter"]={["original"]=true},["limit"]="once_per_actor_per_battle",["victimFilter"]={["original"]=true,["enemy"]=true,["excludePawns"]=true,["excludeSummons"]=true},["effects"]={{["kind"]="unit_stat",["stat"]="speed",["amount"]=1,["target"]="self",["expires"]="end_of_next_round",["stacking"]="refresh"}},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_vigor:unleash_beast",["rule_id"]="tome_of_vigor:unleash_beast:rule:1"},{["kind"]="unit_percent",["stat"]="health",["amount"]=3,["target"]={["races"]={"human"},["armorType"]="heavy",["side"]="player"},["relativeBase"]=true,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_virtue",["rule_id"]="tome_of_virtue:rule:1"},{["kind"]="hero_stat",["stat"]="defense",["amount"]=1,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_virtue",["rule_id"]="tome_of_virtue:rule:2"},{["kind"]="unlock_spell",["spellId"]="spell_reaction",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_virtue:heroic_stand",["rule_id"]="tome_of_virtue:heroic_stand:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_pacifism",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_virtue:virtuous_spirit",["rule_id"]="tome_of_virtue:virtuous_spirit:rule:1"},{["kind"]="triggered_effect",["event"]="retaliation",["condition"]={["attacker"]={["side"]="player",["races"]={"human"},["armorType"]="heavy"},["receiver"]={["side"]="enemy"},["onlyBaseAttack"]=true},["action"]={["kind"]="modify_outgoing_damage",["percent"]=15},["phase"]="before_damage",["limit"]={["perRound"]=1,["scope"]="attacker"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_virtue:summon_vigil",["rule_id"]="tome_of_virtue:summon_vigil:rule:1"},{["kind"]="triggered_effect",["event"]="kill",["condition"]={["attacker"]={["side"]="player",["races"]={"human"},["armorType"]="heavy",["excludeSummons"]=true},["victim"]={["side"]="enemy",["races"]={"undead","demon"},["excludeSummons"]=true,["excludePawns"]=true}},["action"]={["kind"]="combat_restore",["recipient"]="attacker",["restorePercentInitialHP"]=8,["maximumHP"]=200,["capInitialSize"]=true,["excludeDestroyed"]=true},["limit"]={["perBattle"]=1,["scope"]="attacker"},["implementationStatus"]="proposal",["implementationFamily"]="event_rules",["owner_id"]="tome_of_virtue:paladin",["rule_id"]="tome_of_virtue:paladin:rule:1"},{["kind"]="unit_stat",["stat"]="attack",["amount"]=1,["target"]={["attackType"]="pierce",["range"]="ranged",["side"]="player"},["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_winds",["rule_id"]="tome_of_winds:rule:1"},{["kind"]="hero_percent",["stat"]="pet_experience",["amount"]=3,["implementationStatus"]="proposal",["implementationFamily"]="unit_modifiers",["owner_id"]="tome_of_winds",["rule_id"]="tome_of_winds:rule:2"},{["kind"]="unlock_spell",["spellId"]="spell_teleport",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_winds:abducting_cyclone",["rule_id"]="tome_of_winds:abducting_cyclone:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_blind",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_winds:dust_storm",["rule_id"]="tome_of_winds:dust_storm:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_haste",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_winds:favorable_winds",["rule_id"]="tome_of_winds:favorable_winds:rule:1"},{["kind"]="unlock_spell",["spellId"]="spell_dragon_arrow",["implementationStatus"]="proposal",["implementationFamily"]="spell_unlocks",["owner_id"]="tome_of_winds:seeker_arrows",["rule_id"]="tome_of_winds:seeker_arrows:rule:1"}},["unitGroups"]={["beasts"]={["featuresAny"]={"beast"},["excludeRaces"]={"undead","demon"},["excludeFeatures"]={"dragon","mech"},["orUnits"]={"spider","spider_fire","spider_venom"}},["plants"]={["featuresAny"]={"plant"}},["ghosts"]={["units"]={"ghost","ghost2"}},["vampires"]={["units"]={"vampire","vampire2","bat","bat2"}},["sea_raiders"]={["units"]={"pirat","pirat2","devilfish"}},["snakes"]={["units"]={"snake","snake_green","snake_royal"}},["lizards"]={["races"]={"lizard"}}},["eligibilityGroups"]={["living"]={["excludeRaces"]={"undead","demon"},["excludeFeatures"]={"mech","golem","plant","pawn"}},["living_with_plants"]={["excludeRaces"]={"undead","demon"},["excludeFeatures"]={"mech","golem","pawn"}}},["spell_registry"]={["spell_accuracy"]="tome_of_scrying:guided_projectiles",["spell_adrenalin"]="tome_of_revelry:revels_of_blood",["spell_angel_avenger"]="tome_of_the_archon:celestial_guardians",["spell_anger_management"]="tome_of_revelry:reveler_s_heart",["spell_animal_call"]="tome_of_beasts:call_wild_animal",["spell_armageddon"]="tome_of_calamity:ritual_of_calamity",["spell_armor"]="tome_of_the_dreadnought:warding_metals",["spell_balance"]="tome_of_revelry:bloodfury_weapons",["spell_berserker"]="tome_of_mayhem:incite_revolution",["spell_bless"]="tome_of_the_beacon:covenant_of_the_faith",["spell_blind"]="tome_of_winds:dust_storm",["spell_crue_fate"]="tome_of_mayhem:curse_of_misfortune",["spell_darkhole"]="tome_of_oblivion:devouring_void",["spell_death_star"]="tome_of_calamity:comet_of_calamity",["spell_defenseless"]="tome_of_scrying:mental_mark",["spell_demon_slayer"]="tome_of_the_inquisition:inquisitor",["spell_demonologist"]="tome_of_corruption:umbral_incursion",["spell_dispell"]="tome_of_dragons:purifying_flame",["spell_divine_armor"]="tome_of_sanctuary:keeper_s_mark",["spell_dragon_arrow"]="tome_of_winds:seeker_arrows",["spell_dragon_slayer"]="tome_of_dragons:dragon_attack",["spell_dragon_wake"]="tome_of_dragons:draconian_transformation",["spell_evilbook"]="tome_of_corruption:gloom_strider",["spell_exorcism"]="tome_of_the_inquisition:summon_lightbringer",["spell_fire_arrow"]="tome_of_pyromancy:ignite",["spell_fire_ball"]="tome_of_artificing:siege_magic",["spell_fire_breath"]="tome_of_chaos_channeling:abyssal_flames",["spell_fire_rain"]="tome_of_the_cleansing_flame:consecrating_firestorm",["spell_fishes"]="tome_of_fertility:restore_the_land",["spell_geyser"]="tome_of_geomancy:geomantic_crystallization",["spell_ghost_sword"]="tome_of_shades:rending_shadows",["spell_gizmo"]="tome_of_the_construct:linked_minds",["spell_haste"]="tome_of_winds:favorable_winds",["spell_healing"]="tome_of_faith:army_heal",["spell_holy_rain"]="tome_of_prosperity:staves_of_grace",["spell_hypnosis"]="tome_of_subjugation:final_ultimatum",["spell_ice_serpent"]="tome_of_the_cold_dark:marching_winter",["spell_icethorn"]="tome_of_cryomancy:ice_coffin",["spell_inferno_dragon"]="tome_of_the_demon_gate:summon_balor",["spell_invisibility"]="tome_of_fey_mists:fey_embrace",["spell_kamikaze"]="tome_of_devastation:construct_devastator_spheres",["spell_lightning"]="tome_of_amplification:chain_lightning",["spell_magic_axe"]="tome_of_artificing:artisan_armaments",["spell_magic_bondage"]="tome_of_prophecies:foresee_downfall",["spell_magic_source"]="tome_of_summoning:arcane_restoration",["spell_necromancy"]="tome_of_souls:bone_horror_reanimation",["spell_orb"]="tome_of_the_cold_dark:veil_of_darkness",["spell_pacifism"]="tome_of_virtue:virtuous_spirit",["spell_pain_mirror"]="tome_of_corruption:treacherous_reflection",["spell_phantom"]="tome_of_summoning:arcane_bond",["spell_phoenix"]="tome_of_devastation:monstrous_rebirth",["spell_plague"]="tome_of_the_great_transformation:desecrate_structure",["spell_pygmy"]="tome_of_fey_mists:feytouched",["spell_quake"]="tome_of_terramancy:earth_shatter",["spell_ram"]="tome_of_oblivion:ritual_of_somnia",["spell_reaction"]="tome_of_virtue:heroic_stand",["spell_resurrection"]="tome_of_sanctuary:salvation",["spell_rockfall"]="tome_of_terramancy:crushing_earth",["spell_sacrifice"]="tome_of_the_blood_rite:rite_of_bloodletting",["spell_scare"]="tome_of_the_doomherald:prelude_of_doom",["spell_shroud"]="tome_of_artificing:construct_bolt_repeaters",["spell_slow"]="tome_of_roots:vine_prison",["spell_smile_skull"]="tome_of_torment:agonize",["spell_souldrain"]="tome_of_the_reaper:soul_siphon_ritual",["spell_splash"]="tome_of_cycles:blades_of_decay",["spell_stone_skin"]="tome_of_rock:stone_skin",["spell_target"]="tome_of_the_beacon:conjure_divine_beacon",["spell_teleport"]="tome_of_winds:abducting_cyclone",["spell_time_return"]="tome_of_teleportation:mass_recall",["spell_totem_adrenalin"]="tome_of_the_horde:blaze_of_the_horde",["spell_trap"]="tome_of_the_dungeon_depths:dungeon_hazard",["spell_weakness"]="tome_of_mayhem:mark_of_misfortune",["spell_zlogn"]="tome_of_cycles:parting_gifts"},["research_costs"]={8,9,10,11,12},["spell_schools"]={["spell_arena_oil_fog"]=2,["spell_arena_unholy_slayer"]=1,["spell_arena_fire"]=3,["spell_arena_teleport"]=2,["spell_arena_metamorf"]=1,["spell_arena_necro"]=3,["spell_arena_necroup"]=3,["spell_inferno_dragon"]=3,["spell_totem_adrenalin"]=3,["spell_balance"]=2,["spell_dispell"]=1,["spell_healing"]=1,["spell_defenseless"]=1,["spell_stone_skin"]=2,["spell_dragon_arrow"]=1,["spell_magic_axe"]=1,["spell_bless"]=1,["spell_adrenalin"]=1,["spell_pacifism"]=1,["spell_dragon_slayer"]=1,["spell_phoenix"]=1,["spell_animal_call"]=1,["spell_anger_management"]=1,["spell_demon_slayer"]=1,["spell_lightning"]=1,["spell_resurrection"]=1,["spell_divine_armor"]=1,["spell_holy_rain"]=1,["spell_angel_avenger"]=1,["spell_accuracy"]=2,["spell_haste"]=2,["spell_slow"]=2,["spell_reaction"]=1,["spell_berserker"]=2,["spell_shroud"]=2,["spell_pain_mirror"]=2,["spell_target"]=2,["spell_magic_source"]=2,["spell_dragon_wake"]=2,["spell_trap"]=2,["spell_invisibility"]=2,["spell_ghost_sword"]=2,["spell_phantom"]=2,["spell_teleport"]=2,["spell_pygmy"]=2,["spell_blind"]=2,["spell_hypnosis"]=2,["spell_geyser"]=2,["spell_exorcism"]=2,["spell_time_return"]=2,["spell_fire_arrow"]=3,["spell_smile_skull"]=3,["spell_scare"]=3,["spell_plague"]=3,["spell_fire_breath"]=3,["spell_magic_bondage"]=2,["spell_ice_serpent"]=3,["spell_fire_ball"]=3,["spell_sacrifice"]=3,["spell_weakness"]=3,["spell_evilbook"]=3,["spell_kamikaze"]=3,["spell_crue_fate"]=3,["spell_ram"]=3,["spell_demonologist"]=3,["spell_fire_rain"]=3,["spell_necromancy"]=3,["spell_zlogn"]=3,["spell_armageddon"]=3,["spell_death_star"]=3,["spell_bomb_explode"]=3,["spell_kbtome_light_spirit"]=1,["spell_kbtome_storm_spirit"]=1,["spell_kbtome_snow_spirit"]=2,["spell_kbtome_copper_golem"]=2,["spell_kbtome_root_servant"]=1,["spell_kbtome_skeleton"]=3,["spell_kbtome_fanatic"]=1,["spell_kbtome_flash"]=1,["spell_kbtome_rock_burst"]=2,["spell_kbtome_tentacle"]=2,["spell_kbtprobe"]=1,["spell_fishes"]=3,["spell_rockfall"]=3,["spell_quake"]=1,["spell_armor"]=2,["spell_splash"]=2,["spell_orb"]=2,["spell_icethorn"]=1,["spell_gizmo"]=1,["spell_souldrain"]=3,["spell_darkhole"]=3},["morale_skill"]="kbtome_inspiring_chant",["affinity_tree"]={["nodes"]={{["id"]="affinity_shadow_rank2",["affinity"]="shadow",["requiredAffinity"]=5,["cost"]=30,["spellLevel"]=2,["rewards"]={{["kind"]="spell_level",["id"]="shadow",["level"]=2}},["save_key"]="kba_0a3398343b6ab5f6fe96"},{["id"]="affinity_shadow_rank3",["affinity"]="shadow",["requiredAffinity"]=8,["cost"]=40,["spellLevel"]=3,["rewards"]={{["kind"]="spell_level",["id"]="shadow",["level"]=3}},["save_key"]="kba_58f3a506d6010d0156b7"},{["id"]="affinity_materium_rank2",["affinity"]="materium",["requiredAffinity"]=5,["cost"]=30,["spellLevel"]=2,["rewards"]={{["kind"]="spell_level",["id"]="materium",["level"]=2}},["save_key"]="kba_0586960442d893dd2ecb"},{["id"]="affinity_materium_rank3",["affinity"]="materium",["requiredAffinity"]=8,["cost"]=40,["spellLevel"]=3,["rewards"]={{["kind"]="spell_level",["id"]="materium",["level"]=3}},["save_key"]="kba_1063c2aa6e2aaefce029"},{["id"]="affinity_nature_rank2",["affinity"]="nature",["requiredAffinity"]=5,["cost"]=30,["spellLevel"]=2,["rewards"]={{["kind"]="spell_level",["id"]="nature",["level"]=2}},["save_key"]="kba_53375d2b6aaec651bdc5"},{["id"]="affinity_nature_rank3",["affinity"]="nature",["requiredAffinity"]=8,["cost"]=40,["spellLevel"]=3,["rewards"]={{["kind"]="spell_level",["id"]="nature",["level"]=3}},["save_key"]="kba_b02806f0294b18ae90cb"},{["id"]="affinity_order_rank2",["affinity"]="order",["requiredAffinity"]=5,["cost"]=30,["spellLevel"]=2,["rewards"]={{["kind"]="spell_level",["id"]="order",["level"]=2}},["save_key"]="kba_b13dcb70136d9b364e96"},{["id"]="affinity_order_rank3",["affinity"]="order",["requiredAffinity"]=8,["cost"]=40,["spellLevel"]=3,["rewards"]={{["kind"]="spell_level",["id"]="order",["level"]=3}},["save_key"]="kba_2660fa4be71ba488f9ad"},{["id"]="affinity_astral_rank2",["affinity"]="astral",["requiredAffinity"]=5,["cost"]=30,["spellLevel"]=2,["rewards"]={{["kind"]="spell_level",["id"]="astral",["level"]=2}},["save_key"]="kba_81ce0396f705ad5e66ea"},{["id"]="affinity_astral_rank3",["affinity"]="astral",["requiredAffinity"]=8,["cost"]=40,["spellLevel"]=3,["rewards"]={{["kind"]="spell_level",["id"]="astral",["level"]=3}},["save_key"]="kba_9f384116af2de427e9b5"},{["id"]="affinity_chaos_rank2",["affinity"]="chaos",["requiredAffinity"]=5,["cost"]=30,["spellLevel"]=2,["rewards"]={{["kind"]="spell_level",["id"]="chaos",["level"]=2}},["save_key"]="kba_2bc298d75fa164c8fa10"},{["id"]="affinity_chaos_rank3",["affinity"]="chaos",["requiredAffinity"]=8,["cost"]=40,["spellLevel"]=3,["rewards"]={{["kind"]="spell_level",["id"]="chaos",["level"]=3}},["save_key"]="kba_487040b6b746c0a11fba"},{["id"]="affinity_shadow_harvest",["affinity"]="shadow",["requiredAffinity"]=10,["cost"]=50,["spellLevel"]=0,["rewards"]={{["kind"]="passive",["id"]="death_mana"}},["save_key"]="kba_a8a5daf06af1f4b4cc7f"},{["id"]="affinity_shadow_souldrain",["affinity"]="shadow",["requiredAffinity"]=6,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_souldrain",["count"]=8}},["save_key"]="kba_76a845a3a612a75a5f11"},{["id"]="affinity_shadow_black_helm",["affinity"]="shadow",["requiredAffinity"]=6,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="item",["id"]="black_helm",["count"]=1}},["save_key"]="kba_1e6b8f78c41a015eb3fa"},{["id"]="affinity_shadow_necromancy",["affinity"]="shadow",["requiredAffinity"]=4,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_necromancy",["count"]=8}},["save_key"]="kba_a7bc930047f987d3a581"},{["id"]="affinity_shadow_skeleton",["affinity"]="shadow",["requiredAffinity"]=2,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_kbtome_skeleton",["count"]=5}},["save_key"]="kba_c049b43136a44ca2b144"},{["id"]="affinity_shadow_skull",["affinity"]="shadow",["requiredAffinity"]=2,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_smile_skull",["count"]=5}},["save_key"]="kba_b1d5f5bd06d1e83ffef7"},{["id"]="affinity_materium_balance",["affinity"]="materium",["requiredAffinity"]=10,["cost"]=50,["spellLevel"]=0,["rewards"]={{["kind"]="passive",["id"]="round_resources"}},["save_key"]="kba_43522550bdfe69b11c35"},{["id"]="affinity_materium_hammer_kingtorn",["affinity"]="materium",["requiredAffinity"]=7,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="item",["id"]="hammer_kingtorn",["count"]=1}},["save_key"]="kba_baca0c251c3f48a03cbf"},{["id"]="affinity_materium_titan",["affinity"]="materium",["requiredAffinity"]=6,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_titan_sword",["count"]=2},{["kind"]="scroll",["id"]="spell_titan_armor",["count"]=2}},["save_key"]="kba_6bd64030bd215cd76671"},{["id"]="affinity_materium_rockfall",["affinity"]="materium",["requiredAffinity"]=4,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_rockfall",["count"]=8}},["save_key"]="kba_65324c2d5ff48c79ea3c"},{["id"]="affinity_materium_stoneskin",["affinity"]="materium",["requiredAffinity"]=2,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_stone_skin",["count"]=5}},["save_key"]="kba_a7a8e9906c9d91bebe1f"},{["id"]="affinity_materium_gizmo",["affinity"]="materium",["requiredAffinity"]=2,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_gizmo",["count"]=5}},["save_key"]="kba_7e0863826a337f44be79"},{["id"]="affinity_nature_virgin_ring",["affinity"]="nature",["requiredAffinity"]=10,["cost"]=50,["spellLevel"]=0,["rewards"]={{["kind"]="item",["id"]="virgin_ring",["count"]=1}},["save_key"]="kba_41a6618a3290e02b0579"},{["id"]="affinity_nature_harmony",["affinity"]="nature",["requiredAffinity"]=7,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="skill",["id"]="kba_nature_morale",["level"]=1}},["save_key"]="kba_127da2c3ea6faa31d88b"},{["id"]="affinity_nature_ancestral",["affinity"]="nature",["requiredAffinity"]=4,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_parent_experience",["count"]=3}},["save_key"]="kba_e889f1dbbd94f6ac6f71"},{["id"]="affinity_nature_servant",["affinity"]="nature",["requiredAffinity"]=2,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_kbtome_root_servant",["count"]=5}},["save_key"]="kba_a56b00550338a1a2913f"},{["id"]="affinity_nature_slow",["affinity"]="nature",["requiredAffinity"]=2,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_slow",["count"]=10}},["save_key"]="kba_6fd8c9b04b9a59046540"},{["id"]="affinity_order_tactics",["affinity"]="order",["requiredAffinity"]=10,["cost"]=50,["spellLevel"]=0,["rewards"]={{["kind"]="skill",["id"]="tactics",["level"]=2}},["save_key"]="kba_450dae148c51d9562a9f"},{["id"]="affinity_order_true_belief_banner",["affinity"]="order",["requiredAffinity"]=9,["cost"]=40,["spellLevel"]=0,["rewards"]={{["kind"]="item",["id"]="true_belief_banner",["count"]=1}},["save_key"]="kba_71f1860273e03c72d1c4"},{["id"]="affinity_order_armor",["affinity"]="order",["requiredAffinity"]=6,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_divine_armor",["count"]=8}},["save_key"]="kba_e47620e3faf9c01eac41"},{["id"]="affinity_order_angel",["affinity"]="order",["requiredAffinity"]=6,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_angel_avenger",["count"]=8}},["save_key"]="kba_b9ec418a1a35c0e0d260"},{["id"]="affinity_order_heroism_banner",["affinity"]="order",["requiredAffinity"]=4,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="item",["id"]="heroism_banner",["count"]=1}},["save_key"]="kba_9b13809aeb8059432ad1"},{["id"]="affinity_order_healing",["affinity"]="order",["requiredAffinity"]=2,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_healing",["count"]=15}},["save_key"]="kba_f702dddbfebbf29781c6"},{["id"]="affinity_order_spirit",["affinity"]="order",["requiredAffinity"]=2,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_kbtome_light_spirit",["count"]=5}},["save_key"]="kba_5b2046fca06cbda542c3"},{["id"]="affinity_astral_second_cast",["affinity"]="astral",["requiredAffinity"]=10,["cost"]=50,["spellLevel"]=0,["rewards"]={{["kind"]="passive",["id"]="second_cast"}},["save_key"]="kba_a5f08f3e6e8935dffaa6"},{["id"]="affinity_astral_picture_magic",["affinity"]="astral",["requiredAffinity"]=6,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="item",["id"]="picture_magic",["count"]=1}},["save_key"]="kba_0aa0066654ba544cedda"},{["id"]="affinity_astral_flow",["affinity"]="astral",["requiredAffinity"]=6,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_magic_stream",["count"]=5}},["save_key"]="kba_046d92e783a854219d65"},{["id"]="affinity_astral_lightning",["affinity"]="astral",["requiredAffinity"]=4,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_lightning",["count"]=5}},["save_key"]="kba_14404a5e68d000543c55"},{["id"]="affinity_astral_teleport",["affinity"]="astral",["requiredAffinity"]=2,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_teleport",["count"]=5}},["save_key"]="kba_381c555a3ff441763ee9"},{["id"]="affinity_astral_spirit",["affinity"]="astral",["requiredAffinity"]=2,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_kbtome_storm_spirit",["count"]=5}},["save_key"]="kba_9ecc4465c35d64e7aced"},{["id"]="affinity_chaos_bloodlust",["affinity"]="chaos",["requiredAffinity"]=10,["cost"]=50,["spellLevel"]=0,["rewards"]={{["kind"]="skill",["id"]="blood_lust",["level"]=3}},["save_key"]="kba_4ef4f0d7c6fdfdbefaae"},{["id"]="affinity_chaos_salamander_banner",["affinity"]="chaos",["requiredAffinity"]=7,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="item",["id"]="salamander_banner",["count"]=1}},["save_key"]="kba_37c58c67c765cef951b9"},{["id"]="affinity_chaos_dragon",["affinity"]="chaos",["requiredAffinity"]=6,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_inferno_dragon",["count"]=5}},["save_key"]="kba_99eec2420d6562d478ab"},{["id"]="affinity_chaos_gaze",["affinity"]="chaos",["requiredAffinity"]=4,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_flame_gaze",["count"]=2}},["save_key"]="kba_770d4e26f7639c1c2c1b"},{["id"]="affinity_chaos_rage",["affinity"]="chaos",["requiredAffinity"]=2,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_mad_rage",["count"]=2}},["save_key"]="kba_2bb56caa1636a3bea70a"},{["id"]="affinity_chaos_armageddon",["affinity"]="chaos",["requiredAffinity"]=2,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_armageddon",["count"]=2}},["save_key"]="kba_6f8b1263bc705b4119d5"},{["id"]="affinity_free_power",["affinity"]="",["requiredAffinity"]=0,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_adrenalin",["count"]=5}},["save_key"]="kba_536b61c7e3d0fe9c5755"},{["id"]="affinity_free_sword",["affinity"]="",["requiredAffinity"]=0,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_ghost_sword",["count"]=5}},["save_key"]="kba_6755350ee31fa01e22c1"},{["id"]="affinity_free_rage",["affinity"]="",["requiredAffinity"]=0,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_anger_management",["count"]=5}},["save_key"]="kba_976ec4ab9f2817fc3678"},{["id"]="affinity_free_wake",["affinity"]="",["requiredAffinity"]=0,["cost"]=20,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_dragon_wake",["count"]=5}},["save_key"]="kba_70265e0e693e1d857585"},{["id"]="affinity_free_ram",["affinity"]="",["requiredAffinity"]=0,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_ram",["count"]=5}},["save_key"]="kba_93368d390168f29c13d8"},{["id"]="affinity_free_phantom",["affinity"]="",["requiredAffinity"]=0,["cost"]=30,["spellLevel"]=0,["rewards"]={{["kind"]="scroll",["id"]="spell_phantom",["count"]=5}},["save_key"]="kba_44c33c6b9b512a63910b"},{["id"]="affinity_free_young_ring",["affinity"]="",["requiredAffinity"]=0,["cost"]=40,["spellLevel"]=0,["rewards"]={{["kind"]="item",["id"]="young_ring",["count"]=1}},["save_key"]="kba_804cbdace0dd55176208"},{["id"]="affinity_free_picture_inspirit",["affinity"]="",["requiredAffinity"]=0,["cost"]=40,["spellLevel"]=0,["rewards"]={{["kind"]="item",["id"]="picture_inspirit",["count"]=1}},["save_key"]="kba_fb819260fd25ae32cbc0"},{["id"]="affinity_free_pictures_book",["affinity"]="",["requiredAffinity"]=0,["cost"]=40,["spellLevel"]=0,["rewards"]={{["kind"]="item",["id"]="pictures_book",["count"]=1}},["save_key"]="kba_2deac20344838615f11b"},{["id"]="affinity_free_dragon_heart",["affinity"]="",["requiredAffinity"]=0,["cost"]=50,["spellLevel"]=0,["rewards"]={{["kind"]="item",["id"]="dragon_heart",["count"]=1}},["save_key"]="kba_d216fbae83cc393c4c97"},{["id"]="affinity_free_rage_predator",["affinity"]="",["requiredAffinity"]=0,["cost"]=50,["spellLevel"]=0,["rewards"]={{["kind"]="item",["id"]="rage_predator",["count"]=1}},["save_key"]="kba_f63a8839d1cddbae957e"}},["spells"]={["spell_lightning"]={"astral"},["spell_magic_axe"]={"materium"},["spell_shroud"]={"materium"},["spell_fire_ball"]={"materium"},["spell_animal_call"]={"nature"},["spell_death_star"]={"chaos","shadow"},["spell_armageddon"]={"chaos","shadow"},["spell_fire_breath"]={"chaos"},["spell_evilbook"]={"shadow","astral"},["spell_pain_mirror"]={"shadow","astral"},["spell_demonologist"]={"shadow","astral"},["spell_icethorn"]={"shadow"},["spell_kbtome_snow_spirit"]={"shadow"},["spell_zlogn"]={"nature"},["spell_splash"]={"nature"},["spell_kamikaze"]={"chaos"},["spell_phoenix"]={"chaos"},["spell_dragon_slayer"]={"nature","chaos"},["spell_dragon_wake"]={"nature","chaos"},["spell_dispell"]={"nature","chaos"},["spell_kbtome_copper_golem"]={"materium"},["spell_kbtome_flash"]={"astral"},["spell_kbtome_storm_spirit"]={"astral"},["spell_healing"]={"order"},["spell_kbtome_light_spirit"]={"order"},["spell_fishes"]={"nature"},["spell_invisibility"]={"nature","astral"},["spell_pygmy"]={"nature","astral"},["spell_geyser"]={"materium","astral"},["spell_crue_fate"]={"chaos"},["spell_weakness"]={"chaos"},["spell_berserker"]={"chaos"},["spell_kbtome_skeleton"]={"shadow"},["spell_darkhole"]={"shadow"},["spell_ram"]={"shadow"},["spell_magic_bondage"]={"order","astral"},["spell_holy_rain"]={"order","nature"},["spell_fire_arrow"]={"chaos"},["spell_balance"]={"chaos"},["spell_adrenalin"]={"chaos"},["spell_anger_management"]={"chaos"},["spell_kbtome_rock_burst"]={"materium"},["spell_stone_skin"]={"materium"},["spell_kbtome_root_servant"]={"nature"},["spell_slow"]={"nature"},["spell_divine_armor"]={"order"},["spell_resurrection"]={"order"},["spell_defenseless"]={"astral"},["spell_accuracy"]={"astral"},["spell_ghost_sword"]={"materium","shadow"},["spell_necromancy"]={"shadow"},["spell_hypnosis"]={"order"},["spell_magic_source"]={"astral"},["spell_phantom"]={"astral"},["spell_time_return"]={"astral"},["spell_rockfall"]={"materium"},["spell_quake"]={"materium"},["spell_angel_avenger"]={"order"},["spell_target"]={"order"},["spell_bless"]={"order"},["spell_sacrifice"]={"chaos","shadow"},["spell_fire_rain"]={"order","chaos"},["spell_orb"]={"shadow"},["spell_ice_serpent"]={"shadow"},["spell_gizmo"]={"materium","order"},["spell_inferno_dragon"]={"chaos"},["spell_scare"]={"shadow"},["spell_armor"]={"materium","chaos"},["spell_trap"]={"materium"},["spell_plague"]={"shadow"},["spell_totem_adrenalin"]={"chaos"},["spell_demon_slayer"]={"order"},["spell_exorcism"]={"order"},["spell_souldrain"]={"shadow"},["spell_kbtome_tentacle"]={"shadow","astral"},["spell_smile_skull"]={"shadow"},["spell_reaction"]={"order"},["spell_pacifism"]={"order"},["spell_teleport"]={"materium"},["spell_blind"]={"materium"},["spell_haste"]={"materium"},["spell_dragon_arrow"]={"materium"},["spell_kbtome_fanatic"]={"order"}}},["gameplay_hash"]="af481196f09cdfd3752193d9aea7e57f149191bd501c182103de7c22bf4d720b"}
kb_tome_definition.by_id = {}
kb_tome_definition.books = {}
for _, node in ipairs(kb_tome_definition.nodes) do
    kb_tome_definition.by_id[node.id] = node
    if not node.book and not node.affinity_tree then table.insert(kb_tome_definition.books, node) end
end
-- Book ownership and research belong to the current game's save.
function kb_tome_learned(id)
    local node = kb_tome_definition.by_id[id]
    return node and Game and Game.GVNum and Game.GVNum(node.save_key) == 1
end

function kb_tome_effects_active()
    local active = {}
    if not Game or not Game.GVNum then return active end
    for _, node in ipairs(kb_tome_definition.nodes) do
        if kb_tome_learned(node.id) then
            for _, effect in ipairs(node.effects) do table.insert(active, effect) end
        end
    end
    return active
end

local function kb_tome_offer()
    local owned, earned, tier_five = 0, 1, false
    local affinity = {}
    for _, book in ipairs(kb_tome_definition.books) do
        if kb_tome_learned(book.id) then
            owned = owned + 1
            if book.tier == 5 then tier_five = true end
            local points = 2
            for _, id in ipairs(book.affinities) do affinity[id] = (affinity[id] or 0) + points end
            local researched = 0
            for _, id in ipairs(book.research) do
                if kb_tome_learned(id) then researched = researched + 1 end
            end
            if researched >= 3 then earned = earned + 1 end
        end
    end
    return earned - owned, owned, affinity, tier_five
end

local function kb_tome_allowed(node)
    if node.book then return kb_tome_learned(node.book) end
    local offers, owned, affinity, tier_five = kb_tome_offer()
    if offers <= 0 or owned < (node.tier - 1) * 2 then return false end
    if node.tier <= 2 then return true end
    if node.tier == 5 and tier_five then return false end
    local threshold = node.tier == 5 and 8 or (node.tier - 1) * 2
    if node.tier < 5 and table.getn(node.affinities) > 1 then threshold = threshold - 1 end
    for _, id in ipairs(node.affinities) do
        if (affinity[id] or 0) >= threshold then return true end
    end
    return false
end

function kb_tome_research_cost(node)
    if not node.book then return 0 end
    local book = kb_tome_definition.by_id[node.book]
    local costs = kb_tome_definition.research_costs
    local value = book and costs and costs[book.tier]
    if type(value) ~= "number" or value < 0 or value ~= math.floor(value) then return nil end
    return value
end

local kb_tome_rune_names = {"rune_might", "rune_mind", "rune_magic"}

local function kb_tome_refund_runes(before)
    if not before then return end
    for index, name in ipairs(kb_tome_rune_names) do
        Logic.hero_lu_item(name, "count", before[index])
    end
end

local function kb_tome_pay_runes(cost)
    if cost == 0 then return "ok", nil end
    if not Logic or not Logic.hero_lu_item then return "error", nil end
    local before, after = {}, {}
    local total = 0
    for index, name in ipairs(kb_tome_rune_names) do
        local value = tonumber((Logic.hero_lu_item(name, "count")))
        if not value or value < 0 or value ~= math.floor(value) then return "error", nil end
        before[index], after[index] = value, value
        total = total + value
    end
    if total < cost then return "locked", nil end
    -- Spend each rune from the currently largest pile; equal piles use the
    -- stable Might, Mind, Magic ordering rather than draining a whole color.
    for step = 1, cost do
        local largest = 1
        for index = 2, 3 do
            if after[index] > after[largest] then largest = index end
        end
        after[largest] = after[largest] - 1
    end
    for index, name in ipairs(kb_tome_rune_names) do
        if after[index] ~= before[index] then
            Logic.hero_lu_item(name, "count", after[index])
            if tonumber((Logic.hero_lu_item(name, "count"))) ~= after[index] then
                kb_tome_refund_runes(before)
                return "error", nil
            end
        end
    end
    return "ok", before
end

local function kb_tome_buy(id)
    if kb_affinity_definition and kb_affinity_definition.by_id[id] then return kb_affinity_buy(id) end
    local node = kb_tome_definition.by_id[id]
    if not node then return "invalid" end
    if kb_tome_learned(id) then return "owned" end
    if not kb_tome_allowed(node) then return "locked" end
    if not kb_tome_preflight(node.effects) then return "error" end
    local cost = kb_tome_research_cost(node)
    if cost == nil then return "error" end
    local payment, before = kb_tome_pay_runes(cost)
    if payment ~= "ok" then return payment end
    Game.GVNum(node.save_key, 1)
    if kb_tome_v2_invalidate then kb_tome_v2_invalidate() end
    local ok, applied = pcall(kb_tome_sync_hero)
    if not ok or applied == false then
        Game.GVNum(node.save_key, 0)
        kb_tome_refund_runes(before)
        if kb_tome_v2_invalidate then kb_tome_v2_invalidate() end
        pcall(kb_tome_sync_hero)
        return "error"
    end
    return "bought"
end
-- Lua 5.0. All effects derive from the current save via kb_tome_effects_active.
local kb_tome_owned_sync_pending = true

function kb_tome_reset_owned_sync()
    kb_tome_owned_sync_pending = true
end

function kb_tome_sync_owned_bonuses()
    if not kb_tome_owned_sync_pending or not Game or not Logic or
        not Game.LocIsArena or not Logic.is_available() or Game.LocIsArena() then return false end
    -- Existing saves already contain the previous additive amounts. The
    -- normal synchronizer applies only desired-minus-applied, once on the map.
    local success, applied = pcall(kb_tome_sync_hero)
    if success and applied ~= false then kb_tome_owned_sync_pending = false; return true end
    return false
end

local kb_tome_hero_items = {
    attack={"attack","count"}, defense={"defense","count"}, intellect={"intellect","count"},
    leadership={"leadership","count"}, mana={"mana","limit"}, rage={"rage","limit"},
}
local kb_tome_unit_stats = {
    attack="attack", defense="defense", hp="health", health="health", initiative="initiative",
    speed="speed", critical="krit", morale="moral", resistance_magic="res_magic",
    resistance_physical="res_physical", resistance_fire="res_fire", resistance_astral="res_astral",
}

local function kb_tome_effect_list()
    if type(kb_tome_effects_active) ~= "function" then return {} end
    return kb_tome_effects_active() or {}
end

local function kb_tome_contains(values, expected)
    for _, value in ipairs(values or {}) do
        if value == expected then return true end
    end
    return false
end

local function kb_tome_matches(actor, target)
    if actor == nil or not Attack.get_caa(actor) or Attack.act_pawn(actor) then return false end
    target = target or {}
    local friendly = Attack.act_belligerent(actor) == 1
    if friendly ~= (target.side ~= "enemy") then return false end
    local name = Attack.act_name(actor)
    if target.units and table.getn(target.units) > 0 and not kb_tome_contains(target.units, name) then return false end
    local race = Attack.act_race(actor)
    if target.races and table.getn(target.races) > 0 and not kb_tome_contains(target.races, race) and
        not kb_tome_contains(target.orUnits, name) then return false end
    if kb_tome_contains(target.excludeRaces, race) then return false end
    if target.range and (Attack.act_is_thrower(actor) and "ranged" or "melee") ~= target.range then return false end
    if target.attackType or target.armorType then
        if type(kb_types_pair) ~= "function" then return false end
        local pair = kb_types_pair(name)
        if not pair or (target.attackType and pair.attack ~= target.attackType) or
            (target.armorType and pair.armor ~= target.armorType) then return false end
    end
    for _, feature in ipairs(target.tags or {}) do
        if not Attack.act_feature(actor, feature) then return false end
    end
    return true
end

function kb_tome_bonus(kind, stat)
    local sum = 0
    for _, effect in ipairs(kb_tome_effect_list()) do
        local effectStat = kind == "status_chance" and effect.status or effect.stat
        if effect.kind == kind and effectStat == stat then sum = sum + (tonumber(effect.amount) or 0) end
    end
    return sum
end

function kb_tome_actor_bonus(actor, kind, stat)
    local sum = 0
    for _, effect in ipairs(kb_tome_effect_list()) do
        if effect.kind == kind and effect.stat == stat and kb_tome_matches(actor,effect.target) then
            sum = sum + (tonumber(effect.amount) or 0)
        end
    end
    return sum
end

local function kb_tome_spell_school(spell)
    local schools = kb_tome_definition and kb_tome_definition.spell_schools
    if not schools and kb_tree_definition then schools = kb_tree_definition.spell_schools end
    local school = schools and tonumber(schools[spell])
    if school and school >= 1 and school <= 3 then return school end
    return nil
end

function kb_tome_preflight(effects)
    if not Game or not Logic or not Logic.is_available() then return false end
    for _, effect in ipairs(effects or {}) do
        if effect.kind == "grant_spell" or effect.kind == "special_spell" then
            if type(effect.spellId) ~= "string" or not kb_tome_spell_school(effect.spellId) then return false end
            local previous = tonumber((Logic.hero_lu_var("kbt_spell_rank:" .. effect.spellId)))
            if not previous or previous < 0 or previous > 3 or (tonumber(effect.amount) or 1) > 3 and
                effect.kind == "grant_spell" then return false end
        elseif effect.kind == "grant_skill" then
            if not effect.skillId or not tonumber((Logic.hero_lu_skill(effect.skillId))) then return false end
        end
    end
    return true
end

function kb_tome_sync_morale()
    local skill = kb_tome_definition and kb_tome_definition.morale_skill
    if not skill then return true end
    if not Game or not Logic or not Logic.is_available() then return false end
    local desired = 0
    for _, effect in ipairs(kb_tome_effect_list()) do
        if effect.nativeSkill == skill then desired = 1 end
    end
    local current = tonumber((Logic.hero_lu_skill(skill)))
    if current == nil then return false end
    if current ~= desired then Logic.hero_lu_skill(skill, desired) end
    return true
end

function kb_tome_sync_hero()
    if not Game or not Logic or not Logic.is_available() then return false end
    if not kb_tome_sync_morale() then return false end
    local effects = kb_tome_effect_list()
    local hero = {}
    local grants, skills = {}, {}
    for _, effect in ipairs(effects) do
        local value = tonumber(effect.amount) or 0
        if effect.kind == "hero_stat" and kb_tome_hero_items[effect.stat] then
            hero[effect.stat] = (hero[effect.stat] or 0) + value
        elseif effect.kind == "grant_spell" or effect.kind == "special_spell" then
            if not effect.spellId then return false end
            local rank = effect.kind == "special_spell" and 1 or math.max(1, value)
            grants[effect.spellId] = math.max(grants[effect.spellId] or 0, rank)
        elseif effect.kind == "grant_skill" then
            if not effect.skillId then return false end
            skills[effect.skillId] = math.max(skills[effect.skillId] or 0, math.max(1, value))
        end
    end
    local changes = {}
    for stat, item in pairs(kb_tome_hero_items) do
        local key = "kb_tome_applied_" .. stat
        local before = tonumber((Game.GVNum(key))) or 0
        local desired = hero[stat] or 0
        if desired ~= before then
            local base = tonumber((Logic.hero_lu_item(item[1], item[2])))
            if not base then return false end
            table.insert(changes, {key=key, item=item, before=base, after=base+desired-before, desired=desired})
        end
    end
    for spell, rank in pairs(grants) do
        local previous = tonumber((Logic.hero_lu_var("kbt_spell_rank:" .. spell)))
        if not previous or previous < 0 or previous > 3 or rank > 3 then return false end
    end
    for skill, _ in pairs(skills) do
        if tonumber((Logic.hero_lu_skill(skill))) == nil then return false end
    end
    for _, change in ipairs(changes) do
        Logic.hero_lu_item(change.item[1], change.item[2], change.after)
        local actual = tonumber((Logic.hero_lu_item(change.item[1], change.item[2])))
        if actual ~= change.after then return false end
        Game.GVNum(change.key, change.desired)
    end
    for spell, rank in pairs(grants) do
        local previous = tonumber((Logic.hero_lu_var("kbt_spell_rank:" .. spell)))
        local grant_key = "kbl_grant_" .. spell
        local applied = tonumber((Game.GVNum(grant_key))) or 0
        previous = math.max(previous, applied)
        if previous < rank then
            local schools = {[1]="order", [2]="dist", [3]="chaos"}
            local school = schools[kb_tome_spell_school(spell)]
            if school then
                local current = tonumber((Logic.hero_lu_skill(school))) or 0
                if current < rank then Logic.hero_lu_skill(school,rank) end
            end
            Logic.hero_add_spell(spell, rank)
            -- The native setter has completed. Its read-only bridge can still
            -- report the previous value within this same engine callback.
            -- Keep a save-scoped receipt instead of rolling back an issued spell.
            Game.GVNum(grant_key, rank)
        end
    end
    for skill, rank in pairs(skills) do
        if tonumber((Logic.hero_lu_skill(skill))) < rank then Logic.hero_lu_skill(skill, rank) end
    end
    return true
end

local function kb_tome_heal(actor, amount)
    local hp = tonumber((Attack.act_hp(actor))) or 0
    local maximum = tonumber((Attack.act_get_par(actor,"health"))) or 0
    if hp > 0 and hp < maximum then Attack.act_hp(actor, math.min(maximum, hp + amount)) end
end

local function kb_tome_round_mending(actor, amount)
    local hp = tonumber((Attack.act_hp(actor))) or 0
    local maximum = tonumber((Attack.act_get_par(actor,"health"))) or 0
    local restored = math.min(amount, maximum - hp)
    if hp <= 0 or restored <= 0 then return end
    local visual = Attack.atom_spawn(actor, 0, "hll_priest_heal_post")
    local delay = visual and Attack.aseq_time(visual, "x") or 0
    Attack.act_cure(actor, restored, delay)
    local label = Attack.act_size(actor) > 1 and "add_blog_sheal_2" or "add_blog_sheal_1"
    Attack.log(label,"hero_name",blog_side_unit(actor,4)..Attack.hero_name(),
        "spell",blog_side_unit(actor,3).."<label=kbtome_mending_name>",
        "special",restored,"target",blog_side_unit(actor,-1))
end

function kb_tome_refresh_unit(actor,round,effects)
    if not Attack.get_caa(actor) or Attack.act_pawn(actor) or (tonumber((Attack.act_size(actor))) or 0)<=0 then return false end
    effects=effects or kb_tome_effect_list()
    local desired = {}
    local hasAttackEffect = false
    for _, effect in ipairs(effects) do
        if kb_tome_matches(actor, effect.target) then
            local native = kb_tome_unit_stats[effect.stat]
            local terrainMatches = effect.terrain == nil or (effect.terrain == "snow" and Game.LocType("winter"))
            if effect.kind == "unit_stat" and not effect.nativeSkill and native and effect.trigger == nil and terrainMatches and
                (not effect.round or effect.round == round) then
                desired[native] = (desired[native] or 0) + (tonumber(effect.amount) or 0)
            end
            if effect.kind == "proc" or (effect.kind == "combat_heal" and effect.trigger == "after_attack") then
                hasAttackEffect = true
            end
        end
    end
    for _, stat in pairs(kb_tome_unit_stats) do
        local key = "kb_tome_" .. stat
        local previous = tonumber((Attack.val_restore(actor, key))) or 0
        local value = desired[stat] or 0
        if previous ~= value then
            if previous ~= 0 then Attack.act_del_modificator(actor, key) end
            if value ~= 0 then
                if string.sub(stat, 1, 4) == "res_" then
                    Attack.act_attach_modificator_res(actor,string.sub(stat,5),key,value,0,0,-100,false,0,false)
                else
                    Attack.act_attach_modificator(actor,stat,key,value,0,0,-100,false,0,false)
                end
            end
            Attack.val_store(actor,key,value)
        end
    end
    if hasAttackEffect and Attack.val_restore(actor,"kb_tome_onhit") ~= 1 then
        Attack.act_posthitmaster(actor,"kb_tome_unit_hit",-100)
        Attack.val_store(actor,"kb_tome_onhit",1)
    end
    return true
end

function kb_tome_battle_round(round)
    local effects = kb_tome_effect_list()
    if table.getn(effects) == 0 then return end
    local wounded = {}
    for actor = 1, Attack.act_count()-1 do
        if kb_tome_refresh_unit(actor,round,effects) then
            if Attack.act_belligerent(actor) == 1 and (tonumber((Attack.act_hp(actor))) or 0) <
                (tonumber((Attack.act_get_par(actor,"health"))) or 0) then
                table.insert(wounded,actor)
            end
        end
    end
    if round and round > 1 and table.getn(wounded) > 0 and Attack.val_restore(wounded[1],"kb_tome_round_heal") ~= round then
        local amount = 0
        for _, effect in ipairs(effects) do
            if effect.kind == "combat_heal" and effect.trigger == "round_start" then amount = amount + (tonumber(effect.amount) or 0) end
        end
        if amount > 0 then
            local target = wounded[Game.CurLocRand(1, table.getn(wounded))]
            if target then kb_tome_round_mending(target, amount) end
            -- Memoize against all currently living allies, not just the first wounded stack.
            for actor = 1, Attack.act_count()-1 do
                if Attack.get_caa(actor) and Attack.act_belligerent(actor) == 1 then Attack.val_store(actor,"kb_tome_round_heal",round) end
            end
        end
    end
    local regen = kb_tome_bonus("hero_stat","mana_regen")
    if round and round > 1 and regen > 0 and tonumber((Game.GVNum("kb_tome_regen_round"))) ~= round then
        local mana = tonumber((Logic.hero_lu_item("mana","count")))
        local maximum = tonumber((Logic.hero_lu_item("mana","limit")))
        if mana and maximum then Logic.hero_lu_item("mana","count",math.min(maximum,mana+regen)) end
        Game.GVNum("kb_tome_regen_round",round)
    elseif round == 1 then
        Game.GVNum("kb_tome_regen_round",0)
    end
end

function kb_tome_unit_turn(actor)
    for _, effect in ipairs(kb_tome_effect_list()) do
        if effect.kind == "combat_heal" and effect.trigger == "turn_start" and kb_tome_matches(actor,effect.target) then
            kb_tome_heal(actor, tonumber(effect.amount) or 0)
        end
    end
end

function kb_tome_is_ranged_hit(actor)
    local meta = kb_tome_unit_meta and kb_tome_unit_meta[Attack.act_name(actor)]
    local attack = Attack.atk_name and Attack.atk_name()
    local range = meta and meta.attack_ranges and meta.attack_ranges[attack]
    if range then return range == "ranged" end
    -- Unknown scripted attacks retain the existing arrow-specific fallback.
    return Attack.act_is_thrower(actor) and Attack.get_custom_param("arrows") == "1"
end

function kb_tome_unit_hit(damage, rage, attacker, receiver, minmax)
    if minmax ~= 0 or damage <= 0 or not Attack.is_base_attack() or not Attack.get_caa(receiver) or
        Attack.act_belligerent(attacker) == Attack.act_belligerent(receiver) then return damage, rage end
    for _, effect in ipairs(kb_tome_effect_list()) do
        if effect.kind == "proc" or (effect.kind == "combat_heal" and effect.trigger == "after_attack") then
            if kb_tome_matches(attacker,effect.target) then
                local ranged = kb_tome_is_ranged_hit(attacker)
                if effect.kind == "combat_heal" then
                    kb_tome_heal(attacker, math.floor(Attack.act_get_par(attacker,"health") * (tonumber(effect.amount) or 0) / 100))
                elseif (not effect.target or not effect.target.range or (effect.target.range == "ranged") == ranged) then
                    local percent = (tonumber(effect.chance) or 0) + kb_tome_bonus("status_chance",effect.status)
                    if percent > 0 and Game.CurLocRand(100) < math.min(100,percent) then
                        if effect.status == "shock" then effect_shock_attack(receiver,0)
                        elseif effect.status == "freeze" then effect_freeze_attack(receiver,0)
                        elseif effect.status == "burn" then effect_burn_attack(receiver,0,nil,nil,attacker)
                        elseif effect.status == "poison" then effect_poison_attack(receiver,0,nil,attacker)
                        elseif effect.status == "plague" then spell_plague_attack(receiver,1,0)
                        elseif effect.status == "dispel" then takeoff_spells(receiver,"bonus") end
                    end
                end
            end
        end
    end
    return damage, rage
end

function kb_tome_flat_damage(attacker, component, units, minimum, maximum)
    if maximum <= 0 or not Attack.is_base_attack() then return minimum, maximum end
    for index = 0, component-1 do
        if AU.maxresdmg(attacker,index) > 0 then return minimum, maximum end
    end
    local amount = 0
    for _, effect in ipairs(kb_tome_effect_list()) do
        if effect.kind == "unit_stat" and effect.stat == "damage" and kb_tome_matches(attacker,effect.target) then
            amount = amount + (tonumber(effect.amount) or 0)
        end
    end
    return minimum + amount * units, maximum + amount * units
end

function kb_tome_retaliation_critical(attacker, hitbacking)
    if not hitbacking then return 0 end
    local amount = 0
    for _, effect in ipairs(kb_tome_effect_list()) do
        if effect.kind == "unit_stat" and effect.stat == "critical" and effect.trigger == "retaliation" and kb_tome_matches(attacker,effect.target) then
            amount = amount + (tonumber(effect.amount) or 0)
        end
    end
    return amount
end

local kb_tome_power_keys = {damage=true,periphery_damage=true,rephits=true,heal=true,health=true,
    power=true,lead=true,leadership=true,leadship=true}
function kb_tome_spell_player_context(id)
    if type(id)~="string" or string.sub(id,1,6)~="spell_" then return false end
    local state=kb_tome_v2_spell_state
    if state and state.context then return not state.context.suppressed and state.context.spell_id==id end
    -- Obj is a native function set, not a capability-test API. Calling it from
    -- actor powers, defend/round callbacks or pet previews can abort the game
    -- before Lua pcall gets a chance to handle anything.
    return Game and Game.LocIsArena and not Game.LocIsArena() or false
end
function kb_tome_spell_parameter(id, key)
    local raw = Logic.obj_par(id,key)
    local status = (key == "burn" or key == "shock") and key or nil
    if (not kb_tome_power_keys[key] and not status) or (type(raw) ~= "number" and type(raw) ~= "string") or
        type(id) ~= "string" or string.sub(id,1,6) ~= "spell_" then return raw end
    if not kb_tome_spell_player_context(id) then return raw end
    if status then
        local bonus = kb_tome_bonus("status_chance",status)
        if bonus == 0 then return raw end
        local adjusted = string.gsub(tostring(raw),"%d+%.?%d*",function(value)
            return tostring(math.min(100,tonumber(value)+bonus))
        end)
        if type(raw) == "number" then return tonumber(adjusted) end
        return adjusted
    end
    if id == "spell_sacrifice" and key == "damage" then return raw end
    local power = 0
    for _, effect in ipairs(kb_tome_effect_list()) do
        if effect.kind == "spell_power" and kb_tome_contains(effect.spellIds,id) then power = power + (tonumber(effect.amount) or 0) end
        if effect.kind == "summon_power" and kb_tome_contains(effect.sources,"spell") and
            (key == "lead" or key == "leadership" or key == "leadship") then
            local final_wrapper=type(kb_tome_v2_spell_summon_power)=="function" and
                (id=="spell_animal_call" or id=="spell_demonologist" or id=="spell_phantom" or id=="spell_necromancy")
            if not final_wrapper then power = power + (tonumber(effect.amount) or 0) end
        end
        if effect.kind == "spell_damage" and (key == "damage" or key == "periphery_damage") and effect.school == "chaos" and
            kb_tree_definition and kb_tree_definition.spell_schools and kb_tree_definition.spell_schools[id] == 3 then
            power = power + (tonumber(effect.amount) or 0)
        end
    end
    local qa_context=kb_tome_v2_spell_state and kb_tome_v2_spell_state.context
    local qa_fire=id=="spell_fire_arrow" and key=="damage" and qa_context and qa_context.spell_id==id and not qa_context.preview and not qa_context.suppressed and kb_tome_qa_record
    if power == 0 then
        if qa_fire then kb_tome_qa_record("legacy_fire",raw,0,raw) end
        return raw
    end
    local transformed = string.gsub(tostring(raw),"%d+%.?%d*",function(value)
        local number = tonumber(value)
        local adjusted = number * math.max(0.1,1 + power / 100)
        if number < 1 then return string.format("%.4f",adjusted) end
        return tostring(math.floor(adjusted + 0.5))
    end)
    if qa_fire then kb_tome_qa_record("legacy_fire",raw,power,transformed) end
    if type(raw) == "number" then return tonumber(transformed) end
    return transformed
end

function kb_tome_status_chance(status, base)
    return math.min(100, base + kb_tome_bonus("status_chance", status))
end
function kb_tome_spell_power(id, summon)
    if summon then
        local total = 0
        for _, effect in ipairs(kb_tome_effects_active()) do
            if effect.kind == "summon_power" then total = total + effect.amount end
        end
        return total
    end
    return 0
end

kb_custom_unit_cards = kb_custom_unit_cards or {}
kb_custom_unit_cards.kbtome_spirit_light={attack=10,defense=8,health=85,initiative=5,movement=4,crit=5,leadership=80,damage_min=12,damage_max=20}
kb_custom_unit_cards.kbtome_spirit_storm={attack=10,defense=8,health=85,initiative=5,movement=4,crit=5,leadership=80,damage_min=12,damage_max=20}
kb_custom_unit_cards.kbtome_spirit_snow={attack=10,defense=8,health=85,initiative=5,movement=4,crit=5,leadership=80,damage_min=12,damage_max=20}
kb_custom_unit_cards.kbtome_copper_golem={attack=12,defense=15,health=115,initiative=2,movement=2,crit=5,leadership=80,damage_min=14,damage_max=24}

kb_tome_unit_types={["alchemist"]={["attack"]="magic",["armor"]="medium"},["archdemon"]={["attack"]="normal",["armor"]="medium"},["archer"]={["attack"]="pierce",["armor"]="light"},["archmage"]={["attack"]="magic",["armor"]="light"},["assassin"]={["attack"]="normal",["armor"]="medium"},["barbarian"]={["attack"]="normal",["armor"]="light"},["barbarian2"]={["attack"]="normal",["armor"]="light"},["bat"]={["attack"]="normal",["armor"]="unarmored"},["bat2"]={["attack"]="normal",["armor"]="unarmored"},["bear"]={["attack"]="normal",["armor"]="medium"},["bear2"]={["attack"]="normal",["armor"]="medium"},["bear_white"]={["attack"]="normal",["armor"]="medium"},["beholder"]={["attack"]="magic",["armor"]="unarmored"},["beholder2"]={["attack"]="magic",["armor"]="unarmored"},["blackdragon"]={["attack"]="hero",["armor"]="hero"},["blackknight"]={["attack"]="normal",["armor"]="heavy"},["bonedragon"]={["attack"]="hero",["armor"]="hero"},["bowman"]={["attack"]="pierce",["armor"]="light"},["brontor"]={["attack"]="normal",["armor"]="fortified"},["cannoner"]={["attack"]="siege",["armor"]="fortified"},["catapult"]={["attack"]="siege",["armor"]="light"},["cerberus"]={["attack"]="normal",["armor"]="medium"},["chosha"]={["attack"]="normal",["armor"]="fortified"},["cyclop"]={["attack"]="siege",["armor"]="fortified"},["demon"]={["attack"]="normal",["armor"]="medium"},["demon2"]={["attack"]="normal",["armor"]="medium"},["demoness"]={["attack"]="normal",["armor"]="unarmored"},["demonologist"]={["attack"]="magic",["armor"]="unarmored"},["devilfish"]={["attack"]="normal",["armor"]="medium"},["digged_brontor"]={["attack"]="normal",["armor"]="fortified"},["dragonfly_fire"]={["attack"]="normal",["armor"]="unarmored"},["dragonfly_lake"]={["attack"]="normal",["armor"]="unarmored"},["droideka"]={["attack"]="pierce",["armor"]="heavy"},["droideka_guard"]={["attack"]="normal",["armor"]="heavy"},["druid"]={["attack"]="magic",["armor"]="unarmored"},["dryad"]={["attack"]="magic",["armor"]="unarmored"},["dwarf"]={["attack"]="normal",["armor"]="heavy"},["elf"]={["attack"]="pierce",["armor"]="light"},["elf2"]={["attack"]="pierce",["armor"]="light"},["ent"]={["attack"]="normal",["armor"]="heavy"},["ent2"]={["attack"]="normal",["armor"]="heavy"},["evilbook1"]={["attack"]="magic",["armor"]="unarmored"},["evilbook2"]={["attack"]="magic",["armor"]="unarmored"},["evilbook3"]={["attack"]="magic",["armor"]="unarmored"},["footman"]={["attack"]="normal",["armor"]="heavy"},["footman2"]={["attack"]="normal",["armor"]="heavy"},["ghost"]={["attack"]="normal",["armor"]="light"},["ghost2"]={["attack"]="normal",["armor"]="light"},["giant"]={["attack"]="hero",["armor"]="hero"},["goblin"]={["attack"]="pierce",["armor"]="light"},["goblin2"]={["attack"]="normal",["armor"]="medium"},["goblin_shaman"]={["attack"]="magic",["armor"]="unarmored"},["gobot"]={["attack"]="normal",["armor"]="medium"},["gobot2"]={["attack"]="normal",["armor"]="medium"},["gorguana"]={["attack"]="pierce",["armor"]="light"},["gorguana2"]={["attack"]="magic",["armor"]="light"},["graywolf"]={["attack"]="normal",["armor"]="medium"},["greendragon"]={["attack"]="hero",["armor"]="hero"},["griffin"]={["attack"]="normal",["armor"]="medium"},["griffin2"]={["attack"]="normal",["armor"]="medium"},["griffin_spirit"]={["attack"]="normal",["armor"]="medium"},["highterrant"]={["attack"]="normal",["armor"]="medium"},["horseman"]={["attack"]="normal",["armor"]="heavy"},["hyena"]={["attack"]="normal",["armor"]="medium"},["imp"]={["attack"]="normal",["armor"]="medium"},["imp2"]={["attack"]="normal",["armor"]="medium"},["infernodragon"]={["attack"]="hero",["armor"]="hero"},["infernodragon_old"]={["attack"]="hero",["armor"]="hero"},["infernodragon_young"]={["attack"]="hero",["armor"]="hero"},["ingeneer"]={["attack"]="siege",["armor"]="medium"},["kingthorn"]={["attack"]="normal",["armor"]="unarmored"},["knight"]={["attack"]="normal",["armor"]="heavy"},["miner"]={["attack"]="normal",["armor"]="light"},["miner2"]={["attack"]="normal",["armor"]="heavy"},["movingsphere"]={["attack"]="normal",["armor"]="unarmored"},["necromant"]={["attack"]="magic",["armor"]="unarmored"},["ogre"]={["attack"]="normal",["armor"]="heavy"},["ogre_chieftain"]={["attack"]="normal",["armor"]="heavy"},["orb"]={["attack"]="normal",["armor"]="unarmored"},["orb_big"]={["attack"]="normal",["armor"]="unarmored"},["orb_small"]={["attack"]="normal",["armor"]="unarmored"},["orc"]={["attack"]="normal",["armor"]="medium"},["orc2"]={["attack"]="normal",["armor"]="medium"},["orc_hunter"]={["attack"]="normal",["armor"]="medium"},["paladin"]={["attack"]="normal",["armor"]="heavy"},["peasant"]={["attack"]="pierce",["armor"]="unarmored"},["phoenix"]={["attack"]="magic",["armor"]="hero"},["phoenix_old"]={["attack"]="magic",["armor"]="hero"},["phoenix_young"]={["attack"]="magic",["armor"]="hero"},["pirat"]={["attack"]="normal",["armor"]="light"},["pirat2"]={["attack"]="normal",["armor"]="light"},["pirat_ghost"]={["attack"]="normal",["armor"]="light"},["priest"]={["attack"]="magic",["armor"]="unarmored"},["priest2"]={["attack"]="magic",["armor"]="unarmored"},["ram"]={["attack"]="hero",["armor"]="hero"},["reddragon"]={["attack"]="hero",["armor"]="hero"},["robber"]={["attack"]="normal",["armor"]="medium"},["robber2"]={["attack"]="normal",["armor"]="medium"},["runemage"]={["attack"]="magic",["armor"]="light"},["satyr"]={["attack"]="magic",["armor"]="unarmored"},["shaman"]={["attack"]="magic",["armor"]="unarmored"},["shaman_blood"]={["attack"]="magic",["armor"]="unarmored"},["skeleton"]={["attack"]="normal",["armor"]="medium"},["snake"]={["attack"]="normal",["armor"]="light"},["snake_green"]={["attack"]="normal",["armor"]="light"},["snake_royal"]={["attack"]="normal",["armor"]="light"},["spider"]={["attack"]="normal",["armor"]="unarmored"},["spider_fire"]={["attack"]="normal",["armor"]="unarmored"},["spider_undead"]={["attack"]="normal",["armor"]="unarmored"},["spider_venom"]={["attack"]="normal",["armor"]="unarmored"},["sprite"]={["attack"]="magic",["armor"]="unarmored"},["sprite_lake"]={["attack"]="magic",["armor"]="unarmored"},["thorn"]={["attack"]="pierce",["armor"]="unarmored"},["thorn_warrior"]={["attack"]="normal",["armor"]="unarmored"},["tirex"]={["attack"]="normal",["armor"]="heavy"},["troll"]={["attack"]="normal",["armor"]="heavy"},["unicorn"]={["attack"]="pierce",["armor"]="medium"},["unicorn2"]={["attack"]="pierce",["armor"]="medium"},["vampire"]={["attack"]="pierce",["armor"]="light"},["vampire2"]={["attack"]="pierce",["armor"]="light"},["werewolf"]={["attack"]="normal",["armor"]="medium"},["witch_hunter"]={["attack"]="normal",["armor"]="medium"},["wolf"]={["attack"]="normal",["armor"]="medium"},["zombie"]={["attack"]="normal",["armor"]="medium"},["zombie2"]={["attack"]="normal",["armor"]="medium"},["wc3_archer"]={["attack"]="pierce",["armor"]="light"},["nc_abomination"]={["attack"]="normal",["armor"]="heavy"},["nc_ancienthydra"]={["attack"]="normal",["armor"]="heavy"},["nc_banditlord"]={["attack"]="normal",["armor"]="medium"},["nc_banditspearthrower"]={["attack"]="pierce",["armor"]="light"},["nc_bansheeghost"]={["attack"]="magic",["armor"]="unarmored"},["nc_beastmaster"]={["attack"]="hero",["armor"]="hero"},["nc_chaosorcrange"]={["attack"]="pierce",["armor"]="medium"},["nc_chaospeon"]={["attack"]="normal",["armor"]="light"},["nc_chaoswarlock"]={["attack"]="magic",["armor"]="heavy"},["nc_chaoswarlord"]={["attack"]="normal",["armor"]="medium"},["nc_chaplain"]={["attack"]="magic",["armor"]="medium"},["nc_demonessblue"]={["attack"]="normal",["armor"]="light"},["nc_detheroc"]={["attack"]="normal",["armor"]="hero"},["nc_dragonspawnsorcerer"]={["attack"]="magic",["armor"]="medium"},["nc_druidoftheclaw"]={["attack"]="normal",["armor"]="medium"},["nc_faeriedragon"]={["attack"]="magic",["armor"]="light"},["nc_fleshgolem"]={["attack"]="normal",["armor"]="medium"},["nc_giantskeletonwarrior"]={["attack"]="normal",["armor"]="heavy"},["nc_granitegolem"]={["attack"]="magic",["armor"]="fortified"},["nc_gryphonrider"]={["attack"]="normal",["armor"]="medium"},["nc_gyrocopter"]={["attack"]="pierce",["armor"]="light"},["nc_headhunter"]={["attack"]="pierce",["armor"]="light"},["nc_heretic"]={["attack"]="magic",["armor"]="light"},["nc_herobloodelf"]={["attack"]="magic",["armor"]="light"},["nc_herodemonhunter"]={["attack"]="normal",["armor"]="medium"},["nc_herofemaledeathknight"]={["attack"]="normal",["armor"]="heavy"},["nc_herokeeperofthegrove"]={["attack"]="magic",["armor"]="medium"},["nc_herolich"]={["attack"]="magic",["armor"]="unarmored"},["nc_heromountainking"]={["attack"]="hero",["armor"]="hero"},["nc_herowarden"]={["attack"]="normal",["armor"]="heavy"},["nc_huntress"]={["attack"]="normal",["armor"]="medium"},["nc_infernal"]={["attack"]="normal",["armor"]="fortified"},["nc_kotobeast"]={["attack"]="normal",["armor"]="heavy"},["nc_ladyvashj"]={["attack"]="hero",["armor"]="hero"},["nc_militia"]={["attack"]="normal",["armor"]="medium"},["nc_mortarteam"]={["attack"]="siege",["armor"]="light"},["nc_mossgolem"]={["attack"]="normal",["armor"]="heavy"},["nc_mountaingiant"]={["attack"]="normal",["armor"]="fortified"},["nc_nagasiren"]={["attack"]="magic",["armor"]="light"},["nc_nerubian"]={["attack"]="pierce",["armor"]="medium"},["nc_neutralballista"]={["attack"]="siege",["armor"]="fortified"},["nc_rifleman"]={["attack"]="pierce",["armor"]="light"},["nc_seagiant"]={["attack"]="normal",["armor"]="heavy"},["nc_spiritwalker"]={["attack"]="magic",["armor"]="unarmored"},["nc_warlock"]={["attack"]="magic",["armor"]="unarmored"},["nc_wolfrider"]={["attack"]="normal",["armor"]="light"},["nc_druidoftheclaw_bear"]={["attack"]="normal",["armor"]="heavy"},["nc_herodemonhunter_demon"]={["attack"]="normal",["armor"]="medium"}}
-- KB_COPPER_ARMOR_BEGIN
kb_tome_unit_types.kbtome_copper_golem={attack="normal",armor="fortified"}
if kb_combat_types and kb_combat_types.units then kb_combat_types.units.kbtome_copper_golem=kb_tome_unit_types.kbtome_copper_golem end
-- KB_COPPER_ARMOR_END
if not kb_types_pair then
    function kb_types_pair(unit)
        return kb_tome_unit_types[unit] or {attack="normal",armor="medium"}
    end
end

kb_tome_unit_meta={["alchemist"]={["race"]="dwarf",["features"]={"shot","humanoid"},["range"]="ranged",["level"]=4,["stats"]={["health"]=170.0,["attack"]=25.0,["defense"]=35.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged",["throw2"]="ranged",["throw3"]="ranged"}},["archdemon"]={["race"]="demon",["features"]={"fire_immunitet","demon"},["range"]="melee",["level"]=5,["stats"]={["health"]=766.0,["attack"]=66.0,["defense"]=66.0,["initiative"]=8.0,["speed"]=9.0,["krit"]=15.0},["attack_ranges"]={["moveattack"]="melee"}},["archer"]={["race"]="undead",["features"]={"shot","undead","bone","archer"},["range"]="ranged",["level"]=1,["stats"]={["health"]=10.0,["attack"]=3.0,["defense"]=2.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=10.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee",["dragon"]="ranged",["throw"]="ranged",["poison"]="ranged",["tranc"]="ranged"}},["archmage"]={["race"]="human",["features"]={"mage","mind_immunitet","humanoid"},["range"]="ranged",["level"]=4,["stats"]={["health"]=140.0,["attack"]=20.0,["defense"]=24.0,["initiative"]=6.0,["speed"]=2.0,["krit"]=7.0},["attack_ranges"]={["moveattack"]="melee",["lightning"]="ranged"}},["assassin"]={["race"]="neutral",["features"]={"humanoid","autodebuff"},["range"]="melee",["level"]=4,["stats"]={["health"]=100.0,["attack"]=36.0,["defense"]=20.0,["initiative"]=6.0,["speed"]=3.0,["krit"]=25.0},["attack_ranges"]={["moveattack"]="melee",["assassination"]="melee"}},["barbarian"]={["race"]="neutral",["features"]={"freeze_immunitet","humanoid","revengeful"},["range"]="melee",["level"]=2,["stats"]={["health"]=30.0,["attack"]=10.0,["defense"]=8.0,["initiative"]=5.0,["speed"]=3.0,["krit"]=14.0},["attack_ranges"]={["moveattack"]="melee"}},["barbarian2"]={["race"]="neutral",["features"]={"freeze_immunitet","humanoid","mind_immunitet","revengeful"},["range"]="melee",["level"]=2,["stats"]={["health"]=30.0,["attack"]=20.0,["defense"]=4.0,["initiative"]=6.0,["speed"]=3.0,["krit"]=28.0},["attack_ranges"]={["moveattack"]="melee"}},["bat"]={["race"]="undead",["features"]={"undead"},["range"]="melee",["level"]=3,["stats"]={["health"]=50.0,["attack"]=20.0,["defense"]=15.0,["initiative"]=6.0,["speed"]=4.0,["krit"]=10.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["bat2"]={["race"]="undead",["features"]={"undead"},["range"]="melee",["level"]=4,["stats"]={["health"]=100.0,["attack"]=25.0,["defense"]=20.0,["initiative"]=7.0,["speed"]=5.0,["krit"]=12.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["bear"]={["race"]="neutral",["features"]={"beast"},["range"]="melee",["level"]=3,["stats"]={["health"]=60.0,["attack"]=14.0,["defense"]=16.0,["initiative"]=2.0,["speed"]=2.0,["krit"]=17.0},["attack_ranges"]={["moveattack"]="melee"}},["bear2"]={["race"]="neutral",["features"]={"beast"},["range"]="melee",["level"]=3,["stats"]={["health"]=70.0,["attack"]=18.0,["defense"]=20.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=25.0},["attack_ranges"]={["moveattack"]="melee"}},["bear_white"]={["race"]="neutral",["features"]={"beast","freeze_immunitet"},["range"]="melee",["level"]=4,["stats"]={["health"]=130.0,["attack"]=22.0,["defense"]=26.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=30.0},["attack_ranges"]={["moveattack"]="melee"}},["beholder"]={["race"]="neutral",["features"]={"shot","mind_immunitet","nonecro","mage","night_vision"},["range"]="ranged",["level"]=3,["stats"]={["health"]=80.0,["attack"]=20.0,["defense"]=24.0,["initiative"]=5.0,["speed"]=3.0,["krit"]=17.0},["attack_ranges"]={["moveattack"]="melee"}},["beholder2"]={["race"]="neutral",["features"]={"shot","mind_immunitet","nonecro","mage","night_vision"},["range"]="ranged",["level"]=4,["stats"]={["health"]=100.0,["attack"]=22.0,["defense"]=28.0,["initiative"]=4.0,["speed"]=3.0,["krit"]=13.0},["attack_ranges"]={["moveattack"]="melee"}},["blackdragon"]={["race"]="neutral",["features"]={"dragon","mind_immunitet","magic_immunitet","fire_immunitet"},["range"]="melee",["level"]=5,["stats"]={["health"]=1000.0,["attack"]=70.0,["defense"]=70.0,["initiative"]=6.0,["speed"]=8.0,["krit"]=17.0},["attack_ranges"]={["moveattack"]="melee"}},["blackknight"]={["race"]="undead",["features"]={"armor","undead"},["range"]="melee",["level"]=4,["stats"]={["health"]=160.0,["attack"]=28.0,["defense"]=28.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=15.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["blood_rune"]={["race"]="demon",["features"]={"pawn"},["range"]="melee",["level"]=4,["stats"]={["health"]=30.0,["defense"]=10.0,["initiative"]=4.0},["attack_ranges"]={}},["bonedragon"]={["race"]="undead",["features"]={"bone","undead","dragon"},["range"]="melee",["level"]=5,["stats"]={["health"]=790.0,["attack"]=53.0,["defense"]=53.0,["initiative"]=6.0,["speed"]=7.0,["krit"]=10.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["bowman"]={["race"]="human",["features"]={"shot","humanoid","archer"},["range"]="ranged",["level"]=2,["stats"]={["health"]=34.0,["attack"]=16.0,["defense"]=10.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged",["throw2"]="ranged",["throw3"]="ranged",["dragon"]="ranged"}},["brontor"]={["race"]="lizard",["features"]={"mind_immunitet"},["range"]="melee",["level"]=4,["stats"]={["health"]=180.0,["attack"]=30.0,["defense"]=40.0,["initiative"]=3.0,["speed"]=1.0,["krit"]=16.0},["attack_ranges"]={["moveattack"]="melee"}},["cannoner"]={["race"]="dwarf",["features"]={"shot","humanoid"},["range"]="ranged",["level"]=4,["stats"]={["health"]=140.0,["attack"]=30.0,["defense"]=22.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw"]="ranged",["siegegun"]="ranged",["megathrow"]="ranged"}},["catapult"]={["race"]="orc",["features"]={"shot","humanoid"},["range"]="ranged",["level"]=3,["stats"]={["health"]=80.0,["attack"]=23.0,["defense"]=15.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw"]="ranged",["siegegun"]="ranged",["firethrow"]="ranged",["detonation"]="ranged"}},["cerberus"]={["race"]="demon",["features"]={"demon"},["range"]="melee",["level"]=3,["stats"]={["health"]=90.0,["attack"]=18.0,["defense"]=18.0,["initiative"]=5.0,["speed"]=4.0,["krit"]=15.0},["attack_ranges"]={["moveattack"]="melee"}},["chosha"]={["race"]="lizard",["features"]={"mind_immunitet"},["range"]="melee",["level"]=4,["stats"]={["health"]=190.0,["attack"]=28.0,["defense"]=32.0,["initiative"]=4.0,["speed"]=1.0,["krit"]=15.0},["attack_ranges"]={["moveattack"]="melee"}},["cyclop"]={["race"]="neutral",["features"]={"shot","golem","poison_immunitet"},["range"]="ranged",["level"]=5,["stats"]={["health"]=650.0,["attack"]=50.0,["defense"]=67.0,["initiative"]=1.0,["speed"]=3.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["stun"]="melee",["throw"]="ranged"}},["demon"]={["race"]="demon",["features"]={"demon","humanoid"},["range"]="melee",["level"]=4,["stats"]={["health"]=240.0,["attack"]=30.0,["defense"]=30.0,["initiative"]=4.0,["speed"]=3.0,["krit"]=14.0},["attack_ranges"]={["moveattack"]="melee",["domination"]="melee"}},["demon2"]={["race"]="demon",["features"]={"demon","humanoid"},["range"]="melee",["level"]=4,["stats"]={["health"]=280.0,["attack"]=40.0,["defense"]=30.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=16.0},["attack_ranges"]={["moveattack"]="melee",["domination"]="melee",["execution"]="melee"}},["demoness"]={["race"]="demon",["features"]={"demon","beauty"},["range"]="melee",["level"]=4,["stats"]={["health"]=100.0,["attack"]=26.0,["defense"]=24.0,["initiative"]=6.0,["speed"]=2.0,["krit"]=15.0},["attack_ranges"]={["moveattack"]="melee"}},["demonologist"]={["race"]="neutral",["features"]={"humanoid","mage","mind_immunitet"},["range"]="ranged",["level"]=4,["stats"]={["health"]=160.0,["attack"]=30.0,["defense"]=25.0,["initiative"]=6.0,["speed"]=2.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged",["throw2"]="ranged"}},["devilfish"]={["race"]="neutral",["features"]={"nonecro","night_vision"},["range"]="melee",["level"]=1,["stats"]={["health"]=10.0,["attack"]=6.0,["defense"]=4.0,["initiative"]=7.0,["speed"]=3.0,["krit"]=30.0,["moral"]=2.0},["attack_ranges"]={["moveattack"]="melee"}},["digged_brontor"]={["race"]="lizard",["features"]={"mind_immunitet"},["range"]="ranged",["level"]=4,["stats"]={["health"]=180.0,["attack"]=20.0,["defense"]=50.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=12.0},["attack_ranges"]={}},["dragonfly_fire"]={["race"]="neutral",["features"]={"beast","nonecro"},["range"]="melee",["level"]=1,["stats"]={["health"]=8.0,["attack"]=4.0,["defense"]=1.0,["initiative"]=5.0,["speed"]=3.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["dragonfly_lake"]={["race"]="neutral",["features"]={"beast","nonecro"},["range"]="melee",["level"]=1,["stats"]={["health"]=7.0,["attack"]=3.0,["defense"]=1.0,["initiative"]=6.0,["speed"]=4.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["droideka"]={["race"]="dwarf",["features"]={"mech","eyeless","mind_immunitet","nonecro","golem"},["range"]="ranged",["level"]=3,["stats"]={["health"]=64.0,["attack"]=10.0,["defense"]=25.0,["initiative"]=4.0,["speed"]=5.0,["krit"]=5.0},["attack_ranges"]={["moveattack"]="melee",["throw"]="ranged"}},["droideka_guard"]={["race"]="dwarf",["features"]={"mech","eyeless","mind_immunitet","nonecro","golem"},["range"]="ranged",["level"]=4,["stats"]={["health"]=100.0,["attack"]=25.0,["defense"]=25.0,["initiative"]=6.0,["speed"]=3.0,["krit"]=15.0},["attack_ranges"]={["moveattack"]="melee"}},["druid"]={["race"]="elf",["features"]={"humanoid","mage"},["range"]="ranged",["level"]=3,["stats"]={["health"]=100.0,["attack"]=16.0,["defense"]=22.0,["initiative"]=2.0,["speed"]=2.0,["krit"]=5.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged"}},["dryad"]={["race"]="elf",["features"]={"beauty"},["range"]="melee",["level"]=2,["stats"]={["health"]=25.0,["attack"]=4.0,["defense"]=12.0,["initiative"]=4.0,["speed"]=3.0,["krit"]=3.0},["attack_ranges"]={["moveattack"]="melee"}},["dwarf"]={["race"]="dwarf",["features"]={"humanoid","revengeful"},["range"]="melee",["level"]=3,["stats"]={["health"]=80.0,["attack"]=20.0,["defense"]=16.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=14.0},["attack_ranges"]={["moveattack"]="melee"}},["elf"]={["race"]="elf",["features"]={"shot","humanoid","archer"},["range"]="ranged",["level"]=3,["stats"]={["health"]=60.0,["attack"]=21.0,["defense"]=15.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw"]="ranged",["double_shot"]="ranged",["dragon"]="ranged"}},["elf2"]={["race"]="elf",["features"]={"shot","humanoid","archer"},["range"]="ranged",["level"]=4,["stats"]={["health"]=110.0,["attack"]=27.0,["defense"]=18.0,["initiative"]=6.0,["speed"]=2.0,["krit"]=14.0},["attack_ranges"]={["moveattack"]="melee",["throw"]="ranged",["beast_killer"]="ranged",["dragon"]="ranged"}},["ent"]={["race"]="elf",["features"]={"plant","mind_immunitet"},["range"]="ranged",["level"]=4,["stats"]={["health"]=260.0,["attack"]=30.0,["defense"]=36.0,["initiative"]=2.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged"}},["ent2"]={["race"]="elf",["features"]={"plant","mind_immunitet"},["range"]="ranged",["level"]=5,["stats"]={["health"]=1400.0,["attack"]=50.0,["defense"]=60.0,["initiative"]=1.0,["speed"]=1.0,["krit"]=14.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged"}},["evilbook1"]={["race"]="neutral",["features"]={"magic_immunitet","mind_immunitet","eyeless","golem"},["range"]="melee",["level"]=3,["stats"]={["health"]=200.0,["attack"]=20.0,["defense"]=15.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee"}},["evilbook2"]={["race"]="neutral",["features"]={"magic_immunitet","mind_immunitet","eyeless","golem"},["range"]="melee",["level"]=4,["stats"]={["health"]=400.0,["attack"]=30.0,["defense"]=25.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=20.0},["attack_ranges"]={["moveattack"]="melee"}},["evilbook3"]={["race"]="neutral",["features"]={"magic_immunitet","mind_immunitet","eyeless","golem"},["range"]="melee",["level"]=5,["stats"]={["health"]=600.0,["attack"]=40.0,["defense"]=35.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=25.0},["attack_ranges"]={["moveattack"]="melee"}},["footman"]={["race"]="human",["features"]={"armor","humanoid","care"},["range"]="melee",["level"]=2,["stats"]={["health"]=35.0,["attack"]=10.0,["defense"]=16.0,["initiative"]=3.0,["speed"]=3.0,["krit"]=8.0},["attack_ranges"]={["moveattack"]="melee",["moveattack2"]="melee"}},["footman2"]={["race"]="human",["features"]={"armor","humanoid","care"},["range"]="melee",["level"]=3,["stats"]={["health"]=50.0,["attack"]=15.0,["defense"]=17.0,["initiative"]=4.0,["speed"]=3.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee",["moveattack2"]="melee"}},["ghost"]={["race"]="undead",["features"]={"undead"},["range"]="melee",["level"]=3,["stats"]={["health"]=40.0,["attack"]=18.0,["defense"]=13.0,["initiative"]=4.0,["speed"]=4.0,["krit"]=12.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["ghost2"]={["race"]="undead",["features"]={"undead"},["range"]="melee",["level"]=3,["stats"]={["health"]=60.0,["attack"]=21.0,["defense"]=17.0,["initiative"]=6.0,["speed"]=4.0,["krit"]=16.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["giant"]={["race"]="dwarf",["features"]={"humanoid"},["range"]="melee",["level"]=5,["stats"]={["health"]=900.0,["attack"]=54.0,["defense"]=60.0,["initiative"]=5.0,["speed"]=1.0,["krit"]=18.0},["attack_ranges"]={["moveattack"]="melee"}},["goblin"]={["race"]="orc",["features"]={"shot","humanoid"},["range"]="ranged",["level"]=2,["stats"]={["health"]=26.0,["attack"]=16.0,["defense"]=10.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw"]="ranged",["goblin_fury"]="ranged"}},["goblin2"]={["race"]="orc",["features"]={"humanoid"},["range"]="melee",["level"]=2,["stats"]={["health"]=40.0,["attack"]=14.0,["defense"]=14.0,["initiative"]=4.0,["speed"]=3.0,["krit"]=20.0},["attack_ranges"]={["moveattack"]="melee",["fastattack"]="melee"}},["gobot"]={["race"]="lizard",["features"]={"eyeless","mind_immunitet","nonecro"},["range"]="ranged",["level"]=1,["stats"]={["health"]=6.0,["attack"]=7.0,["defense"]=1.0,["initiative"]=7.0,["speed"]=3.0,["krit"]=16.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged"}},["gobot2"]={["race"]="lizard",["features"]={"mind_immunitet","nonecro","eyeless"},["range"]="ranged",["level"]=2,["stats"]={["health"]=8.0,["attack"]=11.0,["defense"]=4.0,["initiative"]=6.0,["speed"]=3.0,["krit"]=18.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged"}},["gorguana"]={["race"]="lizard",["features"]={"posthitslave","features_bone_skin"},["range"]="melee",["level"]=3,["stats"]={["health"]=70.0,["attack"]=20.0,["defense"]=16.0,["initiative"]=7.0,["speed"]=3.0,["krit"]=17.0},["attack_ranges"]={["moveattack"]="melee",["bloody_madness"]="melee"}},["gorguana2"]={["race"]="lizard",["features"]={"mage"},["range"]="ranged",["level"]=3,["stats"]={["health"]=80.0,["attack"]=20.0,["defense"]=24.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged"}},["graywolf"]={["race"]="neutral",["features"]={"beast","night_vision"},["range"]="melee",["level"]=2,["stats"]={["health"]=24.0,["attack"]=10.0,["defense"]=6.0,["initiative"]=5.0,["speed"]=3.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee"}},["greendragon"]={["race"]="neutral",["features"]={"dragon","mind_immunitet"},["range"]="melee",["level"]=5,["stats"]={["health"]=800.0,["attack"]=53.0,["defense"]=60.0,["initiative"]=5.0,["speed"]=6.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["gianthate"]="melee"}},["griffin"]={["race"]="neutral",["features"]={"beast"},["range"]="melee",["level"]=3,["stats"]={["health"]=90.0,["attack"]=20.0,["defense"]=20.0,["initiative"]=5.0,["speed"]=5.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["griffin2"]={["race"]="neutral",["features"]={"beast"},["range"]="melee",["level"]=4,["stats"]={["health"]=220.0,["attack"]=35.0,["defense"]=30.0,["initiative"]=6.0,["speed"]=6.0,["krit"]=15.0},["attack_ranges"]={["moveattack"]="melee",["dragonslayer"]="melee"}},["griffin_spirit"]={["race"]="neutral",["features"]={"autodebuff"},["range"]="melee",["level"]=3,["stats"]={["health"]=33.0,["attack"]=20.0,["defense"]=15.0,["initiative"]=6.0,["speed"]=5.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee"}},["highterrant"]={["race"]="lizard",["features"]={"resistances"},["range"]="melee",["level"]=4,["stats"]={["health"]=110.0,["attack"]=31.0,["defense"]=29.0,["initiative"]=6.0,["speed"]=6.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["horseman"]={["race"]="human",["features"]={"armor","humanoid"},["range"]="melee",["level"]=4,["stats"]={["health"]=150.0,["attack"]=29.0,["defense"]=25.0,["initiative"]=7.0,["speed"]=5.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["hyena"]={["race"]="neutral",["features"]={"beast","night_vision"},["range"]="melee",["level"]=2,["stats"]={["health"]=18.0,["attack"]=12.0,["defense"]=14.0,["initiative"]=6.0,["speed"]=3.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee"}},["imp"]={["race"]="demon",["features"]={"demon","humanoid"},["range"]="ranged",["level"]=2,["stats"]={["health"]=32.0,["attack"]=16.0,["defense"]=12.0,["initiative"]=5.0,["speed"]=4.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee",["fire_shot"]="ranged"}},["imp2"]={["race"]="demon",["features"]={"demon","humanoid"},["range"]="ranged",["level"]=2,["stats"]={["health"]=52.0,["attack"]=16.0,["defense"]=16.0,["initiative"]=6.0,["speed"]=3.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee",["fire_shot"]="ranged"}},["kingthorn"]={["race"]="neutral",["features"]={"shot","plant","eyeless","mind_immunitet"},["range"]="ranged",["level"]=4,["stats"]={["health"]=360.0,["attack"]=30.0,["defense"]=30.0,["initiative"]=2.0,["speed"]=1.0,["krit"]=20.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged"}},["knight"]={["race"]="human",["features"]={"armor","humanoid"},["range"]="melee",["level"]=4,["stats"]={["health"]=160.0,["attack"]=27.0,["defense"]=27.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee",["dragonslayer"]="melee",["krugom"]="melee"}},["miner"]={["race"]="dwarf",["features"]={"humanoid","night_vision"},["range"]="melee",["level"]=2,["stats"]={["health"]=22.0,["attack"]=8.0,["defense"]=8.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=8.0},["attack_ranges"]={["moveattack"]="melee"}},["miner2"]={["race"]="dwarf",["features"]={"humanoid","night_vision"},["range"]="melee",["level"]=4,["stats"]={["health"]=120.0,["attack"]=22.0,["defense"]=28.0,["initiative"]=7.0,["speed"]=2.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["necromant"]={["race"]="undead",["features"]={"undead","mage"},["range"]="ranged",["level"]=4,["stats"]={["health"]=140.0,["attack"]=30.0,["defense"]=30.0,["initiative"]=7.0,["speed"]=2.0,["krit"]=10.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged"}},["ogre"]={["race"]="orc",["features"]={"humanoid"},["range"]="ranged",["level"]=5,["stats"]={["health"]=680.0,["attack"]=37.0,["defense"]=47.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=15.0},["attack_ranges"]={["moveattack"]="melee"}},["orb"]={["race"]="neutral",["features"]={"freeze_immunitet","mind_immunitet","golem","orb","magic_immunitet"},["range"]="melee",["level"]=4,["stats"]={["health"]=800.0,["attack"]=40.0,["defense"]=40.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=20.0},["attack_ranges"]={}},["orc"]={["race"]="orc",["features"]={"humanoid"},["range"]="melee",["level"]=3,["stats"]={["health"]=70.0,["attack"]=15.0,["defense"]=15.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["orc2"]={["race"]="orc",["features"]={"humanoid"},["range"]="melee",["level"]=4,["stats"]={["health"]=130.0,["attack"]=26.0,["defense"]=26.0,["initiative"]=6.0,["speed"]=3.0,["krit"]=14.0},["attack_ranges"]={["moveattack"]="melee",["triple_attack"]="melee"}},["paladin"]={["race"]="human",["features"]={"armor","humanoid","holy"},["range"]="melee",["level"]=4,["stats"]={["health"]=200.0,["attack"]=30.0,["defense"]=36.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee"}},["peasant"]={["race"]="human",["features"]={"humanoid"},["range"]="melee",["level"]=1,["stats"]={["health"]=6.0,["attack"]=1.0,["defense"]=1.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["plantkiller"]="melee"}},["phoenix"]={["race"]="neutral",["features"]={"fire_immunitet","nonecro","freeze_immunitet","magic_immunitet"},["range"]="melee",["level"]=4,["stats"]={["health"]=400.0,["attack"]=40.0,["defense"]=30.0,["initiative"]=6.0,["speed"]=6.0,["krit"]=30.0},["attack_ranges"]={["moveattack"]="melee"}},["phoenix_old"]={["race"]="neutral",["features"]={"fire_immunitet","nonecro","freeze_immunitet","magic_immunitet"},["range"]="melee",["level"]=5,["stats"]={["health"]=800.0,["attack"]=60.0,["defense"]=50.0,["initiative"]=7.0,["speed"]=7.0,["krit"]=40.0},["attack_ranges"]={["moveattack"]="melee"}},["phoenix_young"]={["race"]="neutral",["features"]={"fire_immunitet","nonecro","freeze_immunitet","magic_immunitet"},["range"]="melee",["level"]=3,["stats"]={["health"]=200.0,["attack"]=15.0,["defense"]=10.0,["initiative"]=5.0,["speed"]=5.0,["krit"]=20.0},["attack_ranges"]={["moveattack"]="melee"}},["pirat"]={["race"]="neutral",["features"]={"humanoid","agility"},["range"]="melee",["level"]=2,["stats"]={["health"]=25.0,["attack"]=8.0,["defense"]=4.0,["initiative"]=5.0,["speed"]=3.0,["krit"]=14.0,["moral"]=2.0},["attack_ranges"]={["moveattack"]="melee"}},["pirat2"]={["race"]="neutral",["features"]={"humanoid","agility"},["range"]="melee",["level"]=3,["stats"]={["health"]=40.0,["attack"]=18.0,["defense"]=10.0,["initiative"]=7.0,["speed"]=2.0,["krit"]=18.0,["moral"]=2.0},["attack_ranges"]={["moveattack"]="melee",["triple_attack"]="melee"}},["priest"]={["race"]="human",["features"]={"holy","humanoid","mage"},["range"]="ranged",["level"]=2,["stats"]={["health"]=32.0,["attack"]=10.0,["defense"]=10.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=5.0},["attack_ranges"]={["moveattack"]="melee",["shot"]="ranged"}},["priest2"]={["race"]="human",["features"]={"holy","humanoid","mage"},["range"]="ranged",["level"]=3,["stats"]={["health"]=70.0,["attack"]=16.0,["defense"]=16.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["shot"]="ranged"}},["reddragon"]={["race"]="neutral",["features"]={"dragon","fire_immunitet","mind_immunitet"},["range"]="melee",["level"]=5,["stats"]={["health"]=870.0,["attack"]=63.0,["defense"]=63.0,["initiative"]=6.0,["speed"]=7.0,["krit"]=20.0},["attack_ranges"]={["moveattack"]="melee"}},["robber"]={["race"]="human",["features"]={"humanoid"},["range"]="melee",["level"]=1,["stats"]={["health"]=20.0,["attack"]=10.0,["defense"]=6.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee"}},["robber2"]={["race"]="human",["features"]={"humanoid"},["range"]="melee",["level"]=2,["stats"]={["health"]=30.0,["attack"]=12.0,["defense"]=8.0,["initiative"]=6.0,["speed"]=2.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["shaman"]={["race"]="orc",["features"]={"mage"},["range"]="melee",["level"]=4,["stats"]={["health"]=180.0,["attack"]=24.0,["defense"]=32.0,["initiative"]=5.0,["speed"]=3.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee"}},["shroud"]={["race"]="all",["features"]={"pawn","boss","magic_immunitet"},["range"]="melee",["level"]=1,["stats"]={["health"]=5.0,["attack"]=3.0,["initiative"]=2.0,["speed"]=2.0},["attack_ranges"]={}},["skeleton"]={["race"]="undead",["features"]={"bone","undead"},["range"]="melee",["level"]=1,["stats"]={["health"]=14.0,["attack"]=3.0,["defense"]=2.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=10.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["snake"]={["race"]="neutral",["features"]={"beast","nonecro"},["range"]="melee",["level"]=2,["stats"]={["health"]=30.0,["attack"]=14.0,["defense"]=8.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=15.0},["attack_ranges"]={["moveattack"]="melee"}},["snake_green"]={["race"]="neutral",["features"]={"poison_immunitet","beast","nonecro"},["range"]="melee",["level"]=2,["stats"]={["health"]=28.0,["attack"]=12.0,["defense"]=8.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["snake_royal"]={["race"]="neutral",["features"]={"beast","nonecro","poison_immunitet"},["range"]="melee",["level"]=3,["stats"]={["health"]=64.0,["attack"]=18.0,["defense"]=18.0,["initiative"]=6.0,["speed"]=3.0,["krit"]=25.0},["attack_ranges"]={["moveattack"]="melee"}},["spider"]={["race"]="neutral",["features"]={},["range"]="melee",["level"]=1,["stats"]={["health"]=14.0,["attack"]=4.0,["defense"]=4.0,["initiative"]=2.0,["speed"]=3.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["spider_fire"]={["race"]="neutral",["features"]={"mind_immunitet"},["range"]="melee",["level"]=2,["stats"]={["health"]=30.0,["attack"]=12.0,["defense"]=12.0,["initiative"]=6.0,["speed"]=3.0,["krit"]=20.0},["attack_ranges"]={["moveattack"]="melee"}},["spider_undead"]={["race"]="undead",["features"]={"undead"},["range"]="melee",["level"]=1,["stats"]={["health"]=13.0,["attack"]=4.0,["defense"]=2.0,["initiative"]=6.0,["speed"]=3.0,["krit"]=10.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["spider_venom"]={["race"]="neutral",["features"]={"poison_immunitet"},["range"]="melee",["level"]=1,["stats"]={["health"]=12.0,["attack"]=5.0,["defense"]=1.0,["initiative"]=4.0,["speed"]=3.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["sprite"]={["race"]="elf",["features"]={},["range"]="melee",["level"]=1,["stats"]={["health"]=9.0,["attack"]=4.0,["defense"]=2.0,["initiative"]=5.0,["speed"]=4.0,["krit"]=8.0},["attack_ranges"]={["moveattack"]="melee"}},["sprite_lake"]={["race"]="elf",["features"]={},["range"]="melee",["level"]=1,["stats"]={["health"]=8.0,["attack"]=3.0,["defense"]=3.0,["initiative"]=7.0,["speed"]=5.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["thorn"]={["race"]="neutral",["features"]={"shot","eyeless","plant","mind_immunitet"},["range"]="ranged",["level"]=1,["stats"]={["health"]=6.0,["attack"]=4.0,["defense"]=1.0,["initiative"]=2.0,["speed"]=3.0,["krit"]=5.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged"}},["thorn_warrior"]={["race"]="neutral",["features"]={"eyeless","plant","mind_immunitet"},["range"]="melee",["level"]=1,["stats"]={["health"]=9.0,["attack"]=4.0,["defense"]=3.0,["initiative"]=6.0,["speed"]=3.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["tirex"]={["race"]="lizard",["features"]={"posthitmaster","features_fear"},["range"]="melee",["level"]=5,["stats"]={["health"]=1000.0,["attack"]=65.0,["defense"]=55.0,["initiative"]=6.0,["speed"]=4.0,["krit"]=13.0},["attack_ranges"]={["moveattack"]="melee"}},["totem_death"]={["race"]="all",["features"]={"pawn"},["range"]="melee",["level"]=4,["stats"]={["health"]=5.0,["attack"]=7.0,["defense"]=5.0,["initiative"]=3.0},["attack_ranges"]={}},["totem_life"]={["race"]="features",["features"]={"pawn","barrier"},["range"]="melee",["level"]=4,["stats"]={["health"]=5.0,["defense"]=10.0,["initiative"]=20.0},["attack_ranges"]={}},["troll"]={["race"]="neutral",["features"]={"humanoid"},["range"]="melee",["level"]=5,["stats"]={["health"]=780.0,["attack"]=50.0,["defense"]=55.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=9.0},["attack_ranges"]={["moveattack"]="melee",["calming"]="melee"}},["unicorn"]={["race"]="elf",["features"]={"beast"},["range"]="melee",["level"]=4,["stats"]={["health"]=120.0,["attack"]=23.0,["defense"]=20.0,["initiative"]=7.0,["speed"]=5.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["demonhell"]="melee"}},["unicorn2"]={["race"]="elf",["features"]={"beast"},["range"]="melee",["level"]=4,["stats"]={["health"]=140.0,["attack"]=27.0,["defense"]=24.0,["initiative"]=5.0,["speed"]=4.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee",["demonhell"]="melee"}},["vampire"]={["race"]="undead",["features"]={"undead"},["range"]="melee",["level"]=3,["stats"]={["health"]=70.0,["attack"]=20.0,["defense"]=20.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=15.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["vampire2"]={["race"]="undead",["features"]={"undead"},["range"]="melee",["level"]=4,["stats"]={["health"]=140.0,["attack"]=25.0,["defense"]=25.0,["initiative"]=6.0,["speed"]=2.0,["krit"]=17.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["werewolf"]={["race"]="elf",["features"]={"humanoid","night_vision"},["range"]="melee",["level"]=3,["stats"]={["health"]=55.0,["attack"]=16.0,["defense"]=16.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=18.0},["attack_ranges"]={["moveattack"]="melee"}},["wolf"]={["race"]="elf",["features"]={"beast","night_vision"},["range"]="melee",["level"]=3,["stats"]={["health"]=55.0,["attack"]=16.0,["defense"]=10.0,["initiative"]=5.0,["speed"]=4.0,["krit"]=14.0},["attack_ranges"]={["moveattack"]="melee"}},["zombie"]={["race"]="undead",["features"]={"undead"},["range"]="melee",["level"]=2,["stats"]={["health"]=36.0,["attack"]=9.0,["defense"]=13.0,["initiative"]=2.0,["speed"]=2.0,["krit"]=10.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["zombie2"]={["race"]="undead",["features"]={"undead"},["range"]="melee",["level"]=2,["stats"]={["health"]=48.0,["attack"]=13.0,["defense"]=15.0,["initiative"]=1.0,["speed"]=2.0,["krit"]=12.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["goblin_shaman"]={["race"]="orc",["features"]={"shot","humanoid","mage"},["range"]="ranged",["level"]=3,["stats"]={["health"]=60.0,["attack"]=20.0,["defense"]=15.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw"]="ranged"}},["infernodragon"]={["race"]="demon",["features"]={"bone","demon","dragon","fire_immunitet","mind_immunitet","freeze_immunitet","magic_immunitet"},["range"]="melee",["level"]=4,["stats"]={["health"]=700.0,["attack"]=43.0,["defense"]=43.0,["initiative"]=6.0,["speed"]=7.0,["krit"]=25.0},["attack_ranges"]={["moveattack"]="melee"}},["infernodragon_old"]={["race"]="demon",["features"]={"bone","demon","dragon","fire_immunitet","mind_immunitet","freeze_immunitet","magic_immunitet"},["range"]="melee",["level"]=5,["stats"]={["health"]=1200.0,["attack"]=53.0,["defense"]=53.0,["initiative"]=6.0,["speed"]=7.0,["krit"]=30.0},["attack_ranges"]={["moveattack"]="melee",["inferno"]="melee"}},["infernodragon_young"]={["race"]="demon",["features"]={"bone","demon","dragon","fire_immunitet","mind_immunitet","freeze_immunitet","magic_immunitet"},["range"]="melee",["level"]=3,["stats"]={["health"]=350.0,["attack"]=33.0,["defense"]=33.0,["initiative"]=6.0,["speed"]=7.0,["krit"]=20.0},["attack_ranges"]={["moveattack"]="melee"}},["ingeneer"]={["race"]="dwarf",["features"]={"shot","humanoid"},["range"]="ranged",["level"]=4,["stats"]={["health"]=180.0,["attack"]=25.0,["defense"]=32.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=8.0},["attack_ranges"]={["moveattack"]="melee",["flashbang"]="ranged"}},["nc_abomination"]={["race"]="undead",["features"]={"undead"},["range"]="melee",["level"]=4,["stats"]={["health"]=500.0,["attack"]=25.0,["defense"]=22.0,["initiative"]=2.0,["speed"]=2.0,["krit"]=12.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_ancienthydra"]={["race"]="lizard",["features"]={"beast"},["range"]="melee",["level"]=5,["stats"]={["health"]=1400.0,["attack"]=65.0,["defense"]=60.0,["initiative"]=4.0,["speed"]=3.0,["krit"]=15.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_banditlord"]={["race"]="human",["features"]={"armor","humanoid"},["range"]="melee",["level"]=3,["stats"]={["health"]=85.0,["attack"]=21.0,["defense"]=17.0,["initiative"]=5.0,["speed"]=4.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_banditspearthrower"]={["race"]="human",["features"]={"shot","humanoid"},["range"]="ranged",["level"]=2,["stats"]={["health"]=25.0,["attack"]=12.0,["defense"]=8.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw"]="ranged"}},["nc_bansheeghost"]={["race"]="undead",["features"]={"undead","mage"},["range"]="ranged",["level"]=3,["stats"]={["health"]=65.0,["attack"]=20.0,["defense"]=15.0,["initiative"]=5.0,["speed"]=3.0,["krit"]=10.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged"}},["nc_beastmaster"]={["race"]="neutral",["features"]={"humanoid"},["range"]="melee",["level"]=5,["stats"]={["health"]=1600.0,["attack"]=80.0,["defense"]=75.0,["initiative"]=5.0,["speed"]=3.0,["krit"]=5.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_chaosorcrange"]={["race"]="demon",["features"]={"shot","humanoid"},["range"]="ranged",["level"]=3,["stats"]={["health"]=70.0,["attack"]=21.0,["defense"]=17.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw"]="ranged",["goblin_fury"]="ranged"}},["nc_chaospeon"]={["race"]="demon",["features"]={"humanoid"},["range"]="melee",["level"]=1,["stats"]={["health"]=9.0,["attack"]=3.0,["defense"]=3.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["plantkiller"]="melee"}},["nc_chaoswarlock"]={["race"]="demon",["features"]={"humanoid","mage"},["range"]="ranged",["level"]=4,["stats"]={["health"]=160.0,["attack"]=25.0,["defense"]=29.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=5.0},["attack_ranges"]={["moveattack"]="melee",["shot"]="ranged"}},["nc_chaoswarlord"]={["race"]="demon",["features"]={"armor","humanoid"},["range"]="melee",["level"]=4,["stats"]={["health"]=165.0,["attack"]=32.0,["defense"]=24.0,["initiative"]=5.0,["speed"]=4.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_chaplain"]={["race"]="human",["features"]={"holy","humanoid","mage"},["range"]="ranged",["level"]=3,["stats"]={["health"]=65.0,["attack"]=15.0,["defense"]=17.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=5.0},["attack_ranges"]={["moveattack"]="melee",["shot"]="ranged"}},["nc_demonessblue"]={["race"]="demon",["features"]={"demon"},["range"]="melee",["level"]=4,["stats"]={["health"]=125.0,["attack"]=30.0,["defense"]=23.0,["initiative"]=6.0,["speed"]=3.0,["krit"]=25.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_detheroc"]={["race"]="undead",["features"]={"undead"},["range"]="melee",["level"]=5,["stats"]={["health"]=1200.0,["attack"]=58.0,["defense"]=48.0,["initiative"]=5.0,["speed"]=3.0,["krit"]=15.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_dragonspawnsorcerer"]={["race"]="lizard",["features"]={"mage","mind_immunitet","humanoid"},["range"]="ranged",["level"]=4,["stats"]={["health"]=180.0,["attack"]=23.0,["defense"]=27.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=7.0},["attack_ranges"]={["moveattack"]="melee",["lightning"]="ranged"}},["nc_druidoftheclaw"]={["race"]="elf",["features"]={"humanoid","mage"},["range"]="melee",["level"]=4,["stats"]={["health"]=150.0,["attack"]=23.0,["defense"]=25.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=5.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_druidoftheclaw_bear"]={["race"]="elf",["features"]={"beast"},["range"]="melee",["level"]=4,["stats"]={["health"]=202.0,["attack"]=25.0,["defense"]=31.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=5.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_faeriedragon"]={["race"]="elf",["features"]={"humanoid","mage"},["range"]="ranged",["level"]=3,["stats"]={["health"]=65.0,["attack"]=17.0,["defense"]=15.0,["initiative"]=6.0,["speed"]=4.0,["krit"]=5.0},["attack_ranges"]={["moveattack"]="melee",["shot"]="ranged"}},["nc_fleshgolem"]={["race"]="neutral",["features"]={"humanoid"},["range"]="melee",["level"]=5,["stats"]={["health"]=950.0,["attack"]=52.0,["defense"]=43.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=9.0},["attack_ranges"]={["moveattack"]="melee",["calming"]="melee"}},["nc_giantskeletonwarrior"]={["race"]="undead",["features"]={"armor","undead"},["range"]="melee",["level"]=3,["stats"]={["health"]=100.0,["attack"]=20.0,["defense"]=24.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=15.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_granitegolem"]={["race"]="neutral",["features"]={"golem","poison_immunitet"},["range"]="ranged",["level"]=5,["stats"]={["health"]=850.0,["attack"]=48.0,["defense"]=58.0,["initiative"]=2.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["stun"]="melee",["fire_shot"]="ranged"}},["nc_gryphonrider"]={["race"]="dwarf",["features"]={"beast"},["range"]="melee",["level"]=3,["stats"]={["health"]=105.0,["attack"]=23.0,["defense"]=22.0,["initiative"]=5.0,["speed"]=5.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_gyrocopter"]={["race"]="dwarf",["features"]={"mech","eyeless","mind_immunitet","nonecro","golem"},["range"]="ranged",["level"]=3,["stats"]={["health"]=75.0,["attack"]=21.0,["defense"]=18.0,["initiative"]=5.0,["speed"]=4.0,["krit"]=15.0},["attack_ranges"]={["moveattack"]="melee",["throw"]="ranged"}},["nc_headhunter"]={["race"]="orc",["features"]={"shot","humanoid"},["range"]="ranged",["level"]=3,["stats"]={["health"]=60.0,["attack"]=20.0,["defense"]=14.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw"]="ranged",["goblin_fury"]="ranged"}},["nc_heretic"]={["race"]="undead",["features"]={"undead","humanoid","mage"},["range"]="melee",["level"]=2,["stats"]={["health"]=42.0,["attack"]=10.0,["defense"]=10.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=10.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_herobloodelf"]={["race"]="elf",["features"]={"shot","humanoid","mage"},["range"]="ranged",["level"]=4,["stats"]={["health"]=135.0,["attack"]=24.0,["defense"]=20.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=7.0},["attack_ranges"]={["moveattack"]="melee",["shot"]="ranged",["fire_shot"]="ranged"}},["nc_herodemonhunter"]={["race"]="elf",["features"]={"humanoid","autodebuff"},["range"]="melee",["level"]=4,["stats"]={["health"]=130.0,["attack"]=32.0,["defense"]=23.0,["initiative"]=6.0,["speed"]=3.0,["krit"]=25.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_herodemonhunter_demon"]={["race"]="elf",["features"]={"humanoid"},["range"]="melee",["level"]=4,["stats"]={["health"]=130.0,["attack"]=32.0,["defense"]=23.0,["initiative"]=6.0,["speed"]=3.0,["krit"]=25.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_herofemaledeathknight"]={["race"]="undead",["features"]={"armor","undead"},["range"]="melee",["level"]=4,["stats"]={["health"]=180.0,["attack"]=29.0,["defense"]=25.0,["initiative"]=5.0,["speed"]=4.0,["krit"]=15.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_herokeeperofthegrove"]={["race"]="elf",["features"]={"humanoid","mage"},["range"]="melee",["level"]=4,["stats"]={["health"]=170.0,["attack"]=20.0,["defense"]=26.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=5.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_herolich"]={["race"]="undead",["features"]={"shot","undead","mage"},["range"]="ranged",["level"]=4,["stats"]={["health"]=160.0,["attack"]=28.0,["defense"]=24.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=10.0,["moral"]=1.0},["attack_ranges"]={["moveattack"]="melee",["shot"]="ranged"}},["nc_heromountainking"]={["race"]="dwarf",["features"]={"humanoid","armor"},["range"]="melee",["level"]=5,["stats"]={["health"]=1000.0,["attack"]=62.0,["defense"]=65.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_herowarden"]={["race"]="elf",["features"]={"humanoid","armor","care"},["range"]="melee",["level"]=4,["stats"]={["health"]=140.0,["attack"]=29.0,["defense"]=27.0,["initiative"]=5.0,["speed"]=3.0,["krit"]=25.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_huntress"]={["race"]="elf",["features"]={"armor","humanoid"},["range"]="melee",["level"]=3,["stats"]={["health"]=85.0,["attack"]=20.0,["defense"]=17.0,["initiative"]=6.0,["speed"]=4.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_infernal"]={["race"]="demon",["features"]={"golem","demon"},["range"]="melee",["level"]=5,["stats"]={["health"]=5000.0,["attack"]=15.0,["defense"]=100.0,["initiative"]=1.0,["speed"]=1.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_kotobeast"]={["race"]="orc",["features"]={"humanoid"},["range"]="melee",["level"]=4,["stats"]={["health"]=260.0,["attack"]=24.0,["defense"]=25.0,["initiative"]=2.0,["speed"]=2.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_ladyvashj"]={["race"]="neutral",["features"]={"shot","humanoid","archer"},["range"]="ranged",["level"]=5,["stats"]={["health"]=600.0,["attack"]=45.0,["defense"]=42.0,["initiative"]=6.0,["speed"]=3.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw"]="ranged",["double_shot"]="ranged"}},["nc_militia"]={["race"]="human",["features"]={"armor","humanoid","care"},["range"]="melee",["level"]=2,["stats"]={["health"]=28.0,["attack"]=7.0,["defense"]=12.0,["initiative"]=3.0,["speed"]=3.0,["krit"]=8.0},["attack_ranges"]={["moveattack"]="melee",["moveattack2"]="melee"}},["nc_mortarteam"]={["race"]="dwarf",["features"]={"shot","humanoid"},["range"]="ranged",["level"]=4,["stats"]={["health"]=150.0,["attack"]=27.0,["defense"]=19.0,["initiative"]=2.0,["speed"]=1.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw"]="ranged",["siegegun"]="ranged",["megathrow"]="ranged"}},["nc_mossgolem"]={["race"]="neutral",["features"]={"shot","plant","eyeless","mind_immunitet"},["range"]="ranged",["level"]=5,["stats"]={["health"]=950.0,["attack"]=43.0,["defense"]=52.0,["initiative"]=2.0,["speed"]=2.0,["krit"]=20.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged"}},["nc_mountaingiant"]={["race"]="elf",["features"]={"humanoid"},["range"]="melee",["level"]=5,["stats"]={["health"]=1100.0,["attack"]=45.0,["defense"]=60.0,["initiative"]=2.0,["speed"]=2.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_nagasiren"]={["race"]="neutral",["features"]={"humanoid","mage"},["range"]="ranged",["level"]=3,["stats"]={["health"]=85.0,["attack"]=18.0,["defense"]=17.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=5.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged"}},["nc_nerubian"]={["race"]="neutral",["features"]={"shot","humanoid"},["range"]="ranged",["level"]=3,["stats"]={["health"]=90.0,["attack"]=19.0,["defense"]=20.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw"]="ranged"}},["nc_neutralballista"]={["race"]="human",["features"]={"shot","mech"},["range"]="ranged",["level"]=3,["stats"]={["health"]=110.0,["attack"]=21.0,["defense"]=23.0,["initiative"]=2.0,["speed"]=1.0,["krit"]=15.0},["attack_ranges"]={["moveattack"]="melee",["shot"]="ranged"}},["nc_rifleman"]={["race"]="dwarf",["features"]={"shot","humanoid","archer"},["range"]="ranged",["level"]=2,["stats"]={["health"]=35.0,["attack"]=14.0,["defense"]=12.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["shot"]="ranged",["dragon"]="ranged"}},["nc_seagiant"]={["race"]="neutral",["features"]={"resistances"},["range"]="melee",["level"]=5,["stats"]={["health"]=1000.0,["attack"]=48.0,["defense"]=50.0,["initiative"]=2.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee"}},["nc_spiritwalker"]={["race"]="orc",["features"]={"humanoid","mage"},["range"]="ranged",["level"]=3,["stats"]={["health"]=75.0,["attack"]=14.0,["defense"]=15.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=5.0},["attack_ranges"]={["moveattack"]="melee",["shot"]="ranged"}},["nc_warlock"]={["race"]="demon",["features"]={"demon","shot","humanoid","mage"},["range"]="ranged",["level"]=5,["stats"]={["health"]=300.0,["attack"]=22.0,["defense"]=18.0,["initiative"]=3.0,["speed"]=2.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee",["shot"]="ranged"}},["nc_wolfrider"]={["race"]="orc",["features"]={"humanoid"},["range"]="melee",["level"]=3,["stats"]={["health"]=75.0,["attack"]=21.0,["defense"]=15.0,["initiative"]=6.0,["speed"]=5.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["ogre_chieftain"]={["race"]="orc",["features"]={"humanoid"},["range"]="melee",["level"]=5,["stats"]={["health"]=850.0,["attack"]=40.0,["defense"]=35.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=15.0},["attack_ranges"]={["moveattack"]="melee"}},["orb_big"]={["race"]="neutral",["features"]={"freeze_immunitet","mind_immunitet","golem","orb","magic_immunitet"},["range"]="melee",["level"]=5,["stats"]={["health"]=1200.0,["attack"]=40.0,["defense"]=40.0,["initiative"]=4.0,["speed"]=2.0,["krit"]=20.0},["attack_ranges"]={}},["orb_small"]={["race"]="neutral",["features"]={"freeze_immunitet","mind_immunitet","golem","orb","magic_immunitet"},["range"]="melee",["level"]=3,["stats"]={["health"]=400.0,["attack"]=30.0,["defense"]=30.0,["initiative"]=2.0,["speed"]=2.0,["krit"]=20.0},["attack_ranges"]={}},["orc_hunter"]={["race"]="orc",["features"]={"humanoid"},["range"]="melee",["level"]=4,["stats"]={["health"]=150.0,["attack"]=20.0,["defense"]=28.0,["initiative"]=5.0,["speed"]=3.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee"}},["pirat_ghost"]={["race"]="undead",["features"]={"mind_immunitet","undead"},["range"]="melee",["level"]=3,["stats"]={["health"]=30.0,["attack"]=12.0,["defense"]=15.0,["initiative"]=4.0,["speed"]=3.0,["krit"]=15.0,["moral"]=2.0},["attack_ranges"]={["moveattack"]="melee",["chance"]="melee"}},["runemage"]={["race"]="human",["features"]={"mage","mind_immunitet","humanoid"},["range"]="ranged",["level"]=5,["stats"]={["health"]=450.0,["attack"]=35.0,["defense"]=44.0,["initiative"]=5.0,["speed"]=3.0,["krit"]=12.0},["attack_ranges"]={["moveattack"]="melee",["shot"]="ranged"}},["satyr"]={["race"]="elf",["features"]={"humanoid","shot"},["range"]="ranged",["level"]=2,["stats"]={["health"]=23.0,["attack"]=16.0,["defense"]=15.0,["initiative"]=5.0,["speed"]=4.0,["krit"]=15.0},["attack_ranges"]={["moveattack"]="melee",["throw1"]="ranged"}},["shaman_blood"]={["race"]="orc",["features"]={"mage"},["range"]="melee",["level"]=4,["stats"]={["health"]=160.0,["attack"]=20.0,["defense"]=32.0,["initiative"]=5.0,["speed"]=3.0,["krit"]=20.0},["attack_ranges"]={["moveattack"]="melee"}},["totem_adrenaline_1"]={["race"]="all",["features"]={"pawn"},["range"]="melee",["level"]=4,["stats"]={["health"]=100.0,["defense"]=5.0,["initiative"]=3.0},["attack_ranges"]={}},["totem_adrenaline_2"]={["race"]="all",["features"]={"pawn"},["range"]="melee",["level"]=4,["stats"]={["health"]=300.0,["defense"]=5.0,["initiative"]=5.0},["attack_ranges"]={}},["totem_adrenaline_3"]={["race"]="all",["features"]={"pawn"},["range"]="melee",["level"]=4,["stats"]={["health"]=500.0,["defense"]=5.0,["initiative"]=7.0},["attack_ranges"]={}},["wc3_archer"]={["race"]="elf",["features"]={"shot","humanoid","archer"},["range"]="ranged",["level"]=3,["stats"]={["health"]=60.0,["attack"]=21.0,["defense"]=15.0,["initiative"]=5.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee",["throw"]="ranged",["double_shot"]="ranged",["dragon"]="ranged"}},["witch_hunter"]={["race"]="neutral",["features"]={"humanoid"},["range"]="melee",["level"]=3,["stats"]={["health"]=110.0,["attack"]=20.0,["defense"]=14.0,["initiative"]=5.0,["speed"]=3.0,["krit"]=15.0},["attack_ranges"]={["moveattack"]="melee"}},["kbtome_copper_golem"]={["race"]="neutral",["features"]={"golem","poison_immunitet","nonecro"},["range"]="melee",["level"]=2,["stats"]={["health"]=115.0,["attack"]=12.0,["defense"]=15.0,["initiative"]=2.0,["speed"]=2.0,["krit"]=5.0},["attack_ranges"]={["moveattack"]="melee"}},["kbtome_spirit_light"]={["race"]="neutral",["features"]={"nonecro"},["range"]="melee",["level"]=2,["stats"]={["health"]=100.0,["attack"]=7.0,["defense"]=5.0,["initiative"]=2.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee"}},["kbtome_spirit_snow"]={["race"]="neutral",["features"]={"nonecro"},["range"]="melee",["level"]=2,["stats"]={["health"]=100.0,["attack"]=7.0,["defense"]=5.0,["initiative"]=2.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee"}},["kbtome_spirit_storm"]={["race"]="neutral",["features"]={"nonecro"},["range"]="melee",["level"]=2,["stats"]={["health"]=100.0,["attack"]=7.0,["defense"]=5.0,["initiative"]=2.0,["speed"]=2.0,["krit"]=10.0},["attack_ranges"]={["moveattack"]="melee"}}}
-- Map cards project saved book bonuses. Battle values already contain actor modifiers.
function kb_tome_card_amount(unit, stat, base)
    local aliases = {movement="speed", crit="critical", health="hp"}
    local wanted = aliases[stat] or stat
    local meta = (kb_tome_unit_meta or {})[unit] or {}
    local total = 0
    for _, effect in ipairs(kb_tome_effects_active()) do
        local target = effect.target or {}
        local match = target.side ~= "enemy" and not effect.round and not effect.trigger and not effect.terrain
        local function includes(list, value)
            for _, entry in ipairs(list or {}) do if entry == value then return true end end
            return false
        end
        if target.units and not includes(target.units,unit) then match=false end
        if target.races and not includes(target.races,meta.race) and not includes(target.orUnits,unit) then match=false end
        if includes(target.excludeRaces,meta.race) then match=false end
        if target.range and target.range ~= meta.range then match=false end
        local pair = kb_types_pair and kb_types_pair(unit) or {}
        if target.attackType and target.attackType ~= pair.attack then match=false end
        if target.armorType and target.armorType ~= pair.armor then match=false end
        for _, feature in ipairs(target.tags or {}) do
            if not includes(meta.features,feature) then match=false end
        end
        if match and effect.kind == "unit_stat" and (effect.stat == wanted or stat=="health" and effect.stat=="health") then
            total = total + effect.amount
        end
    end
    if kb_tome_v2_unit_bonus then
        total = total + kb_tome_v2_unit_bonus(unit,wanted,tonumber(base) or 0)
    end
    return total
end

function kb_tome_card_bonus(unit, stat, base)
    if stat == "damage" then return 0 end
    return kb_tome_card_amount(unit, stat, base)
end

-- Higher tome rules. Lua 5.0; native calls occur only inside callbacks.
local k2_stats = {hp="health",health="health",attack="attack",defense="defense",speed="speed",
    initiative="initiative",critical="krit",morale="moral",resistance_physical="res_physical",
    resistance_magic="res_magic",resistance_fire="res_fire",resistance_poison="res_poison",resistance_astral="res_astral"}
local function k2_contains(values,value)
    for _,entry in ipairs(values or {}) do if entry==value then return true end end
    return false
end
local function k2_number(value) return tonumber(value) or 0 end
local function k2_copy(value)
    local result={}
    for key,item in pairs(value or {}) do result[key]=item end
    return result
end
local function k2_get(actor,key)
    -- Normalize native zero-result getters to exactly one Lua value.
    local value=Attack.val_restore(actor,"kbt2:"..key)
    return value
end
local function k2_put(actor,key,value) Attack.val_store(actor,"kbt2:"..key,value) end
function kb_tome_v2_modifier_id(key)
    local first,second=5381,7
    for index=1,string.len(key) do
        local code=string.byte(key,index)
        first=math.mod(first*33+code,2147483647)
        second=math.mod(second*131+code,2147483647)
    end
    return string.format("k2m%08x%04x",first,math.mod(second,65536))
end
local function k2_native_stat(actor,stat)
    if string.sub(stat,1,4)=="res_" then return (Attack.act_get_res(actor,string.sub(stat,5))) end
    return (Attack.act_get_par(actor,stat))
end
local function k2_anchor()
    for actor=1,Attack.act_count()-1 do
        if Attack.get_caa(actor) and Attack.act_belligerent(actor)==1 and not Attack.act_pawn(actor) then return actor end
    end
    return nil
end
local function k2_army_get(key)
    local value=nil
    for actor=1,Attack.act_count()-1 do
        if Attack.get_caa(actor) and Attack.act_belligerent(actor)==1 then
            local candidate=tonumber(k2_get(actor,key))
            if candidate~=nil and (value==nil or candidate>value) then value=candidate end
        end
    end
    return value
end
local function k2_army_put(key,value)
    -- Mirror army state so losing its first stack cannot renew player limits.
    for actor=1,Attack.act_count()-1 do
        if Attack.get_caa(actor) and Attack.act_belligerent(actor)==1 then k2_put(actor,key,value) end
    end
end
function kb_tome_v2_current_round()
    local actor=k2_anchor()
    return actor and k2_number(k2_get(actor,"round")) or 0
end
function kb_tome_v2_invalidate() end
function kb_tome_v2_reset() kb_tome_v2_invalidate() end
-- Re-read save flags: different native script contexts do not share Lua locals.
function kb_tome_v2_rules()
    local active={}
    for _,rule in ipairs(kb_tome_definition and kb_tome_definition.rules or {}) do
        if kb_tome_learned(rule.owner_id) then table.insert(active,rule) end
    end
    return active
end
function kb_tome_v2_original(actor)
    return k2_get(actor,"original")==1 and not Attack.act_temporary(actor) and
        k2_number(Attack.val_restore(actor,"clone"))~=1
end
local function k2_original(actor) return kb_tome_v2_original(actor) end
local function k2_status(actor,name,context)
    if not actor or not name then return false end
    if string.sub(name,1,7)~="effect_" and string.sub(name,1,6)~="spell_" then name="effect_"..name end
    if context and context.before and context.before[actor] and context.before[actor][name]~=nil then
        return context.before[actor][name]
    end
    return Attack.act_is_spell(actor,name) and true or false
end
local function k2_group(name,unit,actor,context)
    local definition=kb_tome_definition or {}
    local group=(definition.unitGroups or {})[name] or (definition.eligibilityGroups or {})[name]
    if not group then error("Missing tome selector group: "..tostring(name)) end
    if group.units then return k2_contains(group.units,unit) end
    if table.getn(group)>0 then return k2_contains(group,unit) end
    if actor==nil then return kb_tome_v2_meta_match(unit,group) end
    local selector=k2_copy(group);selector.side="any"
    return kb_tome_v2_match(actor,selector,context)
end
local function k2_morale_works(actor)
    local race=Attack.act_race(actor)
    return race~="undead" and not Attack.act_feature(actor,"undead") and not Attack.act_feature(actor,"mech") and
        not Attack.act_feature(actor,"golem") and not Attack.act_feature(actor,"nomoral") and not Attack.act_pawn(actor)
end
function kb_tome_v2_match(actor,selector,context)
    selector=selector or {};context=context or {}
    if actor==nil or (not Attack.get_caa(actor) and context.dead_actor~=actor) then return false end
    local side=selector.side or (selector.enemy and "enemy") or (selector.originalEnemy and "enemy") or "player"
    if side~="any" and (Attack.act_belligerent(actor)==1)~=(side~="enemy") then return false end
    if Attack.act_pawn(actor) and not selector.includePawns then return false end
    if selector.excludeDestroyed and Attack.act_size(actor)<=0 then return false end
    local original=k2_original(actor)
    if (selector.original or selector.originalAlly or selector.originalEnemy) and not original then return false end
    if selector.summoned~=nil and selector.summoned==original then return false end
    if selector.excludeSummons and not original then return false end
    if selector.excludeBosses and (Attack.act_feature(actor,"boss") or Attack.act_name(actor)=="boss") then return false end
    local unit=Attack.act_name(actor)
    local race=Attack.act_race(actor)
    if selector.units and not k2_contains(selector.units,unit) then return false end
    if selector.races and not k2_contains(selector.races,race) and not k2_contains(selector.orUnits,unit) then return false end
    if k2_contains(selector.excludeRaces,race) then return false end
    if selector.range and (Attack.act_is_thrower(actor) and "ranged" or "melee")~=selector.range then return false end
    if selector.levelMax and Attack.act_level(actor)>selector.levelMax then return false end
    if selector.moraleBelow and (not k2_morale_works(actor) or Attack.act_get_par(actor,"moral")>=selector.moraleBelow) then return false end
    if selector.requiresWorkingMorale and not k2_morale_works(actor) then return false end
    local pair=kb_types_pair and kb_types_pair(unit) or {}
    if selector.attackType and pair.attack~=selector.attackType then return false end
    if selector.armorType and pair.armor~=selector.armorType then return false end
    if selector.armorTypes and not k2_contains(selector.armorTypes,pair.armor) then return false end
    for _,feature in ipairs(selector.tags or selector.featuresAll or {}) do
        if not Attack.act_feature(actor,feature) then return false end
    end
    if selector.featuresAny then
        local found=false
        for _,feature in ipairs(selector.featuresAny) do if Attack.act_feature(actor,feature) then found=true end end
        if not found and not k2_contains(selector.orUnits,unit) then return false end
    end
    for _,feature in ipairs(selector.excludeTags or selector.excludeFeatures or {}) do
        if Attack.act_feature(actor,feature) then return false end
    end
    if selector.group and not k2_group(selector.group,unit,actor,context) then return false end
    if selector.groupsAny then
        local found=false
        for _,group in ipairs(selector.groupsAny) do if k2_group(group,unit,actor,context) then found=true end end
        if not found then return false end
    end
    if selector.eligibility then
        local living=race~="undead" and race~="demon" and not Attack.act_feature(actor,"undead") and
            not Attack.act_feature(actor,"mech") and not Attack.act_feature(actor,"golem")
        if not living or (selector.eligibility=="living" and Attack.act_feature(actor,"plant")) then return false end
    end
    if selector.spell and not k2_status(actor,selector.spell,context) then return false end
    if selector.status and not k2_status(actor,selector.status,context) then return false end
    if selector.statusBeforeDeath and not k2_status(actor,selector.statusBeforeDeath,context) then return false end
    return true
end
local function k2_round_allowed(rule,round)
    if rule.firstRound and round<rule.firstRound then return false end
    if rule.roundStartFrom and round<rule.roundStartFrom then return false end
    return not rule.rounds or rule.rounds=="each" or k2_contains(rule.rounds,round)
end
local function k2_limit_parts(rule,context)
    local limit=rule.limit or {};local actor=context.actor or context.attacker;local scope="actor";local period="battle";local maximum=1
    if type(limit)=="string" then
        if string.find(limit,"round") then period="round" end
        if string.find(limit,"player") then scope="player"
        elseif string.find(limit,"pair") then scope="pair"
        elseif string.find(limit,"receiver") then scope="receiver" end
        if string.find(limit,"twice") then maximum=2 end
    elseif type(limit)=="table" then
        if limit.perArmyRound then scope="player";period="round";maximum=limit.perArmyRound
        elseif limit.perActorRound then period="round";maximum=limit.perActorRound
        elseif limit.perDefenderRound then scope="receiver";period="round";maximum=limit.perDefenderRound
        elseif limit.perDefenderBattle then scope="receiver";maximum=limit.perDefenderBattle
        elseif limit.perActorBattle then maximum=limit.perActorBattle
        elseif limit.perRound then period="round";maximum=limit.perRound
        elseif limit.perBattle then maximum=limit.perBattle
        else return nil,nil,nil end
        scope=limit.scope or scope
    else error("Invalid limit on "..rule.rule_id) end
    if scope=="player" or scope=="army" then actor=k2_anchor()
    elseif scope=="receiver" or scope=="victim" or scope=="defender" then actor=context.receiver or context.victim
    elseif scope=="attacker" then actor=context.attacker end
    if not actor then return nil,nil,nil end
    local key="limit:"..rule.rule_id..":"..period
    if scope=="pair" then key=key..":"..tostring(k2_get(context.receiver,"identity") or Attack.cell_id(Attack.get_cell(context.receiver))) end
    if period=="round" then key=key..":"..tostring(context.round or kb_tome_v2_current_round()) end
    return actor,key,maximum,(scope=="player" or scope=="army")
end
function kb_tome_v2_limit(rule,context,consume)
    if not rule.limit then return true end
    local actor,key,maximum,army=k2_limit_parts(rule,context)
    if not actor then return true end
    local used=k2_number(army and k2_army_get(key) or k2_get(actor,key))
    if used>=maximum then return false end
    if consume and not context.preview then if army then k2_army_put(key,used+1) else k2_put(actor,key,used+1) end end
    return true
end
local function k2_near(actor,selector,radius,exclude,context)
    local found={}
    for other=1,Attack.act_count()-1 do
        if (not exclude or other~=actor) and kb_tome_v2_match(other,selector,context) and Attack.act_size(other)>0 and
            Attack.cell_dist(actor,other)<=radius then table.insert(found,other) end
    end
    return found
end
local function k2_condition(rule,context)
    local c=rule.condition or {};local a=context.attacker;local d=context.receiver;local actor=context.actor or a
    local incoming=rule.direction=="incoming" or rule.kind=="incoming_damage"
    local subject=incoming and d or actor
    if rule.target and type(rule.target)=="table" and not kb_tome_v2_match(subject,rule.target,context) then return false end
    local function role_match(who,selector)
        local target=k2_copy(selector)
        if not target.side and not target.originalAlly and not target.originalEnemy and not target.enemy then target.side="any" end
        return kb_tome_v2_match(who,target,context)
    end
    if rule.attacker and not role_match(a,rule.attacker) then return false end
    if rule.defender and not role_match(d,rule.defender) then return false end
    if rule.source and context.event~="round_start" and not kb_tome_v2_match(a,rule.source,context) then return false end
    if rule.sourceFilter and not kb_tome_v2_match(a,rule.sourceFilter,context) then return false end
    if rule.receiverFilter and not role_match(d,rule.receiverFilter) then return false end
    if rule.victimFilter and not role_match(d,rule.victimFilter) then return false end
    if rule.victim and not role_match(d,rule.victim) then return false end
    if c.attacker and not kb_tome_v2_match(a,c.attacker,context) then return false end
    if c.receiver and not kb_tome_v2_match(d,c.receiver,context) then return false end
    if c.victim and not kb_tome_v2_match(d,c.victim,context) then return false end
    if (rule.onlyBaseAttacks or c.onlyBaseAttack) and context.base_attack==false then return false end
    if (rule.excludeRetaliation or c.notRetaliation) and context.retaliation then return false end
    if (rule.requireRetaliation or c.retaliation or c.isRetaliation) and not context.retaliation then return false end
    if rule.requireCritical and not context.critical then return false end
    if (c.positiveDamage or c.damagePositive) and (context.actual_damage or context.damage or 0)<=0 then return false end
    if c.hostile and (not a or not d or Attack.act_belligerent(a)==Attack.act_belligerent(d)) then return false end
    if rule.range and context.range~=rule.range then return false end
    if c.attackRange and context.range~=c.attackRange then return false end
    if c.melee and context.range~="melee" then return false end
    if c.ranged and context.range~="ranged" then return false end
    if (c.defenderStatus or c.defenderSpell or c.enemyStatus or rule.enemyStatus) and
        not k2_status(d,c.defenderStatus or c.defenderSpell or c.enemyStatus or rule.enemyStatus,context) then return false end
    if c.attackerStatus and not k2_status(a,c.attackerStatus,context) then return false end
    if (c.selfStatus or rule.selfSpell) and not k2_status(subject,c.selfStatus or rule.selfSpell,context) then return false end
    if rule.enemyStatusesAny then
        local found=false
        for _,status in ipairs(rule.enemyStatusesAny) do if k2_status(d,status,context) then found=true end end
        if not found then return false end
    end
    if (rule.enemyMoraleBelow or c.victimMoraleBelow) and (not k2_morale_works(d) or
        Attack.act_get_par(d,"moral")>=(rule.enemyMoraleBelow or c.victimMoraleBelow)) then return false end
    if c.defenderMark and k2_number(k2_get(d,"mark:"..c.defenderMark))<(context.round or kb_tome_v2_current_round()) then return false end
    if c.firstBaseHitForAttacker and k2_number(k2_get(a,"basehits"))>0 then return false end
    if c.firstHeroTypeHitToDefender and k2_number(k2_get(d,"hero_hits"))>0 then return false end
    if c.noEarlierPlayerBaseHit and k2_number(k2_get(d,"player_hits"))>0 then return false end
    if c.defenderTotalHpAtMostInitialPercent then
        local initial=k2_number(k2_get(d,"initial_hp"))
        if initial<=0 or Attack.act_totalhp(d)>initial*c.defenderTotalHpAtMostInitialPercent/100 then return false end
    end
    if c.currentCountAtMostInitialPercent and Attack.act_size(actor)>Attack.act_initsize(actor)*c.currentCountAtMostInitialPercent/100 then return false end
    if c.actualHpRestoredPositive and (context.actual_hp_restored or context.actualHpRestored or 0)<=0 then return false end
    if c.sameCellAsPreviousRoundStart and k2_number(k2_get(actor,"start_cell"))~=Attack.cell_id(Attack.get_cell(actor)) then return false end
    if c.attackerDistanceFromRoundStartMin then
        local cell=k2_get(a,"start_cell")
        if not cell or Attack.cell_dist(Attack.cell_id(cell),a)<c.attackerDistanceFromRoundStartMin then return false end
    end
    if c.nearbyAllySpell then
        if table.getn(k2_near(d,{side="player",spell=c.nearbyAllySpell},c.radius or 1,true,context))==0 then return false end
    end
    if c.otherAllyAdjacentToDefender then
        local found=false
        for _,other in ipairs(k2_near(d,{side="player"},1,false,context)) do if other~=a then found=true end end
        if not found then return false end
    end
    if c.receiverEarlierHitByDifferentActorMatching then
        local found=false;local round=context.round or kb_tome_v2_current_round()
        for other=1,Attack.act_count()-1 do
            if other~=a and kb_tome_v2_match(other,c.receiverEarlierHitByDifferentActorMatching,context) and
                k2_number(k2_get(d,"hitby:"..tostring(k2_get(other,"identity") or other)))==round then found=true end
        end
        if not found then return false end
    end
    if c.originalEnemyDeathsAtLeast then
        local anchor=k2_anchor()
        if not anchor or k2_number(k2_army_get("enemy_deaths"))<c.originalEnemyDeathsAtLeast then return false end
    end
    if rule.hitCounter then
        local hits=k2_number(k2_get(a,"counter:"..rule.rule_id))+1
        if not context.preview then k2_put(a,"counter:"..rule.rule_id,hits) end
        if math.mod(hits,rule.hitCounter.every)~=0 then return false end
    end
    return true
end
local function k2_duration(action,round)
    local duration=action.duration or action.expires or "until_next_round"
    if duration=="battle_end" then return 100000 end
    if duration=="two_rounds" or duration=="next_round_end" or duration=="end_of_next_round" or duration=="spawn_round_and_next" then return round+2 end
    return round+1
end
local function k2_modify(action,actor,context,rule)
    if not actor or Attack.act_size(actor)<=0 then return 0 end
    local stat=k2_stats[action.stat]
    if not stat then error("Unsupported tome stat: "..tostring(action.stat)) end
    if (action.respectMoraleImmunity or action.stat=="morale") and not k2_morale_works(actor) then return 0 end
    local key="mod:"..rule.rule_id..":"..(action.id or action.stat)
    local old=k2_number(k2_get(actor,key..":amount"));local value=action.amount or action.amountPerStack or 0
    if action.kind=="unit_percent" then
        local name=Attack.act_name(actor)
        local meta=(kb_tome_unit_meta or {})[name] or {}
        local base=tonumber((meta.stats or {})[stat])
        if not base then base=tonumber((Attack.atom_getpar(name,stat))) end
        if not base then
            local key_base="base:"..stat
            base=tonumber(k2_get(actor,key_base))
            if not base then
                base=(tonumber((k2_native_stat(actor,stat))) or 0)-old
                k2_put(actor,key_base,base)
            end
        end
        value=math.floor(base*value/100)
    end
    if action.stacking=="add_then_refresh" or action.kind=="stacking_debuff" or action.kind=="stacking_named_buff" then
        local stacks=math.min(k2_number(k2_get(actor,key..":stacks"))+1,action.maxStacks or action.maximumStacks or 100)
        k2_put(actor,key..":stacks",stacks);value=value*stacks
    elseif action.stacking=="add_capped" then
        value=math.min(action.cap,old+value)
    elseif action.stacking=="maximum" or action.stacking=="strongest_provider" then
        if math.abs(old)>math.abs(value) then value=old end
    end
    local minimum=action.minimumFinal or action.minimumValue
    if minimum then value=math.max(value,minimum-(k2_native_stat(actor,stat)-old)) end
    local round=context.round or kb_tome_v2_current_round()
    if k2_get(actor,key..":amount")~=nil and old==value then
        k2_put(actor,key..":expiry",k2_duration(action,round))
        return value
    end
    local modifier=kb_tome_v2_modifier_id(key)
    Attack.act_del_modificator(actor,modifier)
    if string.sub(stat,1,4)=="res_" then
        Attack.act_attach_modificator_res(actor,string.sub(stat,5),modifier,value,0,0,-100,false,0,false)
    else Attack.act_attach_modificator(actor,stat,modifier,value,0,0,-100,false,0,false) end
    k2_put(actor,key..":amount",value);k2_put(actor,key..":expiry",k2_duration(action,round))
    return value
end
local function k2_resource(action,context,rule)
    local resource=action.resource or action.action
    if resource=="restore_hero_mana" then resource="mana" elseif resource=="restore_hero_rage" then resource="rage" end
    local amount=action.amount or 0
    if action.amountPerMatchingEnemy then
        local count=0
        for actor=1,Attack.act_count()-1 do
            local selector=k2_copy(rule.countEnemies);selector.side="enemy"
            if kb_tome_v2_match(actor,selector,context) and Attack.act_size(actor)>0 then count=count+1 end
        end
        amount=math.min(action.cap or 100000,count*action.amountPerMatchingEnemy)
    end
    local anchor=k2_anchor();if not anchor then return 0 end
    local caps={};local limit=type(rule.limit)=="table" and rule.limit or {}
    if limit.resourceCapRound then table.insert(caps,{limit.resourceCapRound,"resource_round:"..tostring(context.round or kb_tome_v2_current_round())}) end
    if limit.resourceCapBattle or limit.resourceBudgetPerBattle then table.insert(caps,{limit.resourceCapBattle or limit.resourceBudgetPerBattle,"resource_battle"}) end
    if rule.sharedResourceCap then table.insert(caps,{rule.sharedResourceCap.amount,"shared:"..rule.sharedResourceCap.resource..":"..tostring(context.round or kb_tome_v2_current_round()),true}) end
    for _,cap in ipairs(caps) do local key=(cap[3] and "" or rule.rule_id..":")..cap[2];amount=math.min(amount,cap[1]-k2_number(k2_army_get(key))) end
    local current=k2_number(Logic.hero_lu_item(resource,"count"));local maximum=k2_number(Logic.hero_lu_item(resource,"limit"))
    amount=math.max(0,math.min(amount,maximum-current))
    if amount>0 then
        Logic.hero_lu_item(resource,"count",current+amount)
        for _,cap in ipairs(caps) do local key=(cap[3] and "" or rule.rule_id..":")..cap[2];k2_army_put(key,k2_number(k2_army_get(key))+amount) end
    end
    return amount
end
local function k2_restore(action,actor,context)
    if not actor or Attack.act_size(actor)<=0 or not k2_original(actor) then return 0 end
    local maximum=k2_number(k2_get(actor,"initial_hp"))
    local current=Attack.act_totalhp(actor)
    local amount=maximum*(action.restorePercentInitialHP or 0)/100
    if action.restorePercentActualDamage then amount=(context.actual_damage or 0)*action.restorePercentActualDamage/100 end
    amount=math.max(amount,action.minimumHP or 0)
    amount=math.min(amount,action.maximumHP or 100000000,maximum-current)
    amount=math.floor(math.max(0,amount))
    if amount>0 then Attack.cell_resurrect(actor,amount) end
    return amount
end
local function k2_native_status(status,actor,context)
    if status=="shock" then effect_shock_attack(actor,0)
    elseif status=="freeze" then effect_freeze_attack(actor,0)
    elseif status=="burn" then effect_burn_attack(actor,0,nil,nil,context.attacker)
    elseif status=="poison" then effect_poison_attack(actor,0,nil,context.attacker)
    elseif status=="dispel" then takeoff_spells(actor,"bonus")
    else error("Unsupported tome status: "..tostring(status)) end
end
function kb_tome_v2_action(action,actor,context,rule)
    context=context or {};rule=rule or {rule_id="external"}
    local kind=action.action or action.kind
    if context.preview then
        if kind=="modify_outgoing_damage" or kind=="modify_incoming_damage" then context.damage=context.damage*(1+(action.percent or 0)/100) end
        return 0
    end
    if kind=="hero_resource" or kind=="mana" or kind=="rage" or kind=="restore_hero_mana" or kind=="restore_hero_rage" then
        local resource=k2_copy(action);resource.action=kind
        return k2_resource(resource,context,rule)
    end
    local recipient=action.recipient or action.target
    if type(recipient)=="table" or recipient=="all_enemies" then
        local selector=type(recipient)=="table" and recipient or {side="enemy"}
        local total=0;local nested=k2_copy(action);nested.recipient=nil;nested.target=nil
        for other=1,Attack.act_count()-1 do if kb_tome_v2_match(other,selector,context) then total=total+kb_tome_v2_action(nested,other,context,rule) end end
        return total
    end
    if recipient=="attacker" or recipient=="killer" then actor=context.attacker or context.killer
    elseif recipient=="receiver" or recipient=="defender" or recipient=="victim" then actor=context.receiver
    elseif recipient=="healed_actor" then actor=context.healed_actor or context.receiver
    elseif recipient=="self" then actor=context.actor or actor end
    if action.starts=="next_round" then
        if actor then k2_put(actor,"pending:"..rule.rule_id..":"..action.stat,context.round or kb_tome_v2_current_round()) end
        return 0
    end
    if kind=="stat_modifier" or kind=="named_stat_buff" or kind=="unit_stat" or kind=="unit_percent" or kind=="stacking_debuff" or kind=="stacking_named_buff" then
        return k2_modify(action,actor,context,rule)
    elseif kind=="combat_restore" or kind=="formation_restore" then return k2_restore(action,actor,context)
    elseif kind=="apply_status" or kind=="native_status" then
        if not actor then return 0 end
        if action.requireLivingTarget and not kb_tome_v2_match(actor,{side="any",eligibility="living"},context) then return 0 end
        if not action.chance or Game.CurLocRand(100)<action.chance then k2_native_status(action.status,actor,context);return 1 end
        return 0
    elseif kind=="area_status" then
        local total=0
        for _,other in ipairs(k2_near(context.receiver,{side=action.side or "enemy"},action.radius or 1,false,context)) do
            if not action.chance or Game.CurLocRand(100)<action.chance then k2_native_status(action.status,other,context);total=total+1 end
        end
        return total
    elseif kind=="remove_status" then
        if actor then for _,status in ipairs(action.statuses) do if k2_status(actor,status) then Attack.act_del_spell(actor,status) end end end
        return 1
    elseif kind=="dispel" then if actor then takeoff_spells(actor,action.polarity=="positive" and "bonus" or "penalty") end;return 1
    elseif kind=="mark" then if actor then k2_put(actor,"mark:"..action.name,context.round or kb_tome_v2_current_round()) end;return 1
    elseif kind=="attack_charge" then if actor then k2_put(actor,"charge:"..rule.rule_id,action.damagePercent);k2_put(actor,"charge_round:"..rule.rule_id,context.round or kb_tome_v2_current_round()) end;return 1
    elseif kind=="adaptive_resistance" then
        local best=-1;local chosen="physical"
        -- Native logic.txt order differs from the authored deterministic tie order.
        local component={physical=0,poison=1,magic=2,fire=3,astral=4}
        for _,name in ipairs(action.tieOrder) do
            local damage=AU.maxresdmg(context.attacker,component[name])
            if damage>best then best=damage;chosen=name end
        end
        local modifier=k2_copy(action);modifier.stat="resistance_"..chosen
        return k2_modify(modifier,actor,context,rule)
    elseif kind=="apply_native_spell" then
        if type(kb_tome_v2_native_spell)~="function" then error("Missing native spell action adapter") end
        return kb_tome_v2_native_spell(action,actor,context)
    elseif kind=="modify_outgoing_damage" or kind=="modify_incoming_damage" then
        context.damage=context.damage*(1+(action.percent or 0)/100);return action.percent or 0
    end
    error("Unsupported tome action: "..tostring(kind))
end
local function k2_actions(rule,actor,context)
    local actions=rule.actions or rule.effects or (rule.action and {rule.action}) or {}
    for _,action in ipairs(actions) do
        local effective=action
        if not action.target and not action.recipient and (action.action=="named_stat_buff" or action.kind=="named_stat_buff" or action.action=="native_status" or action.kind=="native_status") and context.event=="base_hit" then
            effective=k2_copy(action);effective.recipient="receiver"
        end
        kb_tome_v2_action(effective,actor,context,rule)
    end
end
local function k2_event_matches(rule,event,context)
    local trigger=rule.event or rule.trigger
    if trigger==event then return true end
    if event=="unit_kill" then return trigger=="kill" or trigger=="enemy_stack_destroyed" end
    if event=="base_hit" then
        if trigger=="base_attack_hit" or trigger=="deal_base_hit" then return true end
        if trigger=="base_critical_hit" then return context.critical end
        if trigger=="retaliation" then return context.retaliation end
    end
    if event=="receive_base_hit" then
        if trigger=="receive_hit" or trigger=="received_base_hit" then return true end
        if trigger=="received_base_melee_hit" then return context.range=="melee" end
        if trigger=="received_base_ranged_hit" then return context.range=="ranged" end
    end
    return false
end
local function k2_fire(rule,event,context)
    if not k2_event_matches(rule,event,context) then return end
    if event=="base_hit" and (not context.attacker or Attack.act_belligerent(context.attacker)~=1) then return end
    if event=="receive_base_hit" and (not context.receiver or Attack.act_belligerent(context.receiver)~=1) then return end
    if event=="hero_heal_applied" and (not (context.healed_actor or context.receiver) or Attack.act_belligerent(context.healed_actor or context.receiver)~=1) then return end
    if not k2_round_allowed(rule,context.round or kb_tome_v2_current_round()) then return end
    if rule.phase and rule.phase~=(context.phase or "after_damage") then return end
    if rule.spellIds and not k2_contains(rule.spellIds,context.spell_id) then return end
    local local_context=k2_copy(context);local_context.event=event
    if event=="receive_base_hit" then local_context.actor=context.receiver
    elseif event=="hero_heal_applied" then local_context.actor=context.healed_actor or context.receiver end
    if not k2_condition(rule,local_context) or not kb_tome_v2_limit(rule,local_context,false) then return end
    if not context.preview then
        kb_tome_v2_limit(rule,local_context,true)
        if rule.chance and Game.CurLocRand(100)>=rule.chance then return end
    end
    k2_actions(rule,local_context.actor or context.attacker,local_context)
    context.damage=local_context.damage or context.damage
end
function kb_tome_v2_event(event,context)
    if type(context)~="table" then error("Tome event requires a context") end
    if context.preview then return end
    context.round=context.round or kb_tome_v2_current_round()
    if event=="unit_spawn" then
        local spawned=context.spawned_actor or context.actor or context.receiver
        if spawned then
            k2_put(spawned,"original",0)
            kb_tome_v2_refresh_unit(spawned,context)
        end
    end
    for _,rule in ipairs(kb_tome_v2_rules()) do
        if rule.kind=="triggered_effect" then k2_fire(rule,event,context)
        elseif (rule.kind=="army_composition" or rule.kind=="composition_bonus") and kb_tome_v2_composition(rule) then
            for index,child in ipairs(rule.effects or {}) do
                if child.kind=="triggered_effect" then local nested=k2_copy(child);nested.rule_id=rule.rule_id..":"..index;nested.owner_id=rule.owner_id;k2_fire(nested,event,context) end
            end
        end
    end
end
local function k2_snapshot()
    for actor=1,Attack.act_count()-1 do
        if Attack.get_caa(actor) and not Attack.act_pawn(actor) and k2_get(actor,"original")==nil then
            local original=not Attack.act_temporary(actor) and k2_number(Attack.val_restore(actor,"clone"))~=1
            k2_put(actor,"original",original and 1 or 0)
            k2_put(actor,"identity",actor)
            k2_put(actor,"initial_hp",Attack.act_initsize(actor)*Attack.act_get_par(actor,"health"))
        end
    end
end
function kb_tome_v2_composition(rule)
    local anchor=k2_anchor();if not anchor then return false end
    local key="composition:"..rule.rule_id
    local saved=k2_army_get(key)
    if saved~=nil then return saved==1 end
    local condition=rule.condition or {};local allies={};local races={};local types={};local units={}
    local allLiving=true
    for actor=1,Attack.act_count()-1 do
        if kb_tome_v2_match(actor,{originalAlly=true}) then
            table.insert(allies,actor);races[Attack.act_race(actor)]=true
            types[(kb_types_pair(Attack.act_name(actor)) or {}).attack or "unknown"]=true
            if not condition.race or Attack.act_race(actor)==condition.race then
                if not condition.group or kb_tome_v2_match(actor,{group=condition.group}) then units[Attack.act_name(actor)]=true end
            end
            if not kb_tome_v2_match(actor,{eligibility="living"}) then allLiving=false end
        end
    end
    local function countkeys(values) local count=0;for _ in pairs(values) do count=count+1 end;return count end
    local result=true
    for _,requires in ipairs(rule.requires or rule.requireAll or {}) do
        local count=0
        for _,actor in ipairs(allies) do if kb_tome_v2_match(actor,requires) then count=count+1 end end
        if count<(requires.minimumStacks or 1) then result=false end
    end
    if rule.minimumDistinctGroups then
        local groups=0
        for _,group in ipairs(rule.groups) do
            local found=false;for _,actor in ipairs(allies) do if kb_tome_v2_match(actor,group) then found=true end end
            if found then groups=groups+1 end
        end
        if groups<rule.minimumDistinctGroups then result=false end
    end
    if condition.allOriginalAllies and not allLiving then result=false end
    if condition.hasRace and not races[condition.hasRace] then result=false end
    if condition.hasUnits then for _,unit in ipairs(condition.hasUnits) do if not units[unit] then result=false end end end
    if condition.distinctRacesAtLeast and countkeys(races)<condition.distinctRacesAtLeast then result=false end
    if condition.distinctAttackTypesAtLeast and countkeys(types)<condition.distinctAttackTypesAtLeast then result=false end
    if condition.distinctUnitsAtLeast and countkeys(units)<condition.distinctUnitsAtLeast then result=false end
    if condition.distinctUnitsWithAttackType then
        local matching={}
        for _,actor in ipairs(allies) do local unit=Attack.act_name(actor);if (kb_types_pair(unit) or {}).attack==condition.distinctUnitsWithAttackType then matching[unit]=true end end
        if countkeys(matching)<condition.atLeast then result=false end
    end
    k2_army_put(key,result and 1 or 0)
    return result
end
local function k2_round_rule(rule,round)
    if not k2_round_allowed(rule,round) then return end
    local context={round=round,event="round_start",phase="after_damage"}
    local kind=rule.kind
    if kind=="army_composition" or kind=="composition_bonus" then
        if kb_tome_v2_composition(rule) then
            for index,child in ipairs(rule.effects or {}) do
                local nested=k2_copy(child);nested.rule_id=rule.rule_id..":"..index;nested.owner_id=rule.owner_id
                nested.target=child.target or rule.target
                k2_round_rule(nested,round)
            end
        end
        return
    end
    if kind=="hero_cast_limit" then
        local current=k2_number(Logic.hero_lu_var("book_times"))
        if current~=-1 and current<rule.minimumAvailableCasts then Logic.hero_lu_var("book_times",rule.minimumAvailableCasts) end
        return
    end
    if kind=="battle_mana" then kb_tome_v2_action({action="mana",amount=rule.amount},nil,context,rule);return end
    if kind=="formation_aura" or kind=="round_aura" or kind=="formation_restore" then
        local sources=rule.sourceTarget or rule.provider
        local recipients=rule.receiverTarget or rule.recipient or {}
        local candidates={}
        for actor=1,Attack.act_count()-1 do
            if kb_tome_v2_match(actor,recipients,context) and Attack.act_size(actor)>0 and
                (not rule.receiverOriginalOnly or k2_original(actor)) and
                (kind~="formation_restore" or (k2_original(actor) and Attack.act_totalhp(actor)<k2_number(k2_get(actor,"initial_hp")))) and
                table.getn(k2_near(actor,sources,rule.radius or 1,rule.excludeSelf,context))>=(rule.minimumSources or 1) then
                table.insert(candidates,actor)
            end
        end
        if kind=="formation_restore" and rule.selection=="random_eligible_one" and table.getn(candidates)>0 then
            candidates={candidates[Game.CurLocRand(1,table.getn(candidates))]}
        end
        for _,actor in ipairs(candidates) do
            context.actor=actor
            if kind=="formation_restore" then kb_tome_v2_action(rule,actor,context,rule)
            else k2_actions(rule,actor,context) end
        end
        return
    end
    if kind=="combat_restore" then
        local candidates={};local chosen=nil;local score=nil
        for actor=1,Attack.act_count()-1 do
            if kb_tome_v2_match(actor,rule.target,context) and k2_original(actor) and Attack.act_size(actor)>0 then
                local initial=k2_number(k2_get(actor,"initial_hp"));local hp=Attack.act_totalhp(actor)
                if hp<initial then
                    table.insert(candidates,actor)
                    local current=rule.selection=="lowest_initial_hp_ratio" and hp/initial or -(initial-hp)
                    if not score or current<score then chosen=actor;score=current end
                end
            end
        end
        if rule.selection~="all" then candidates=chosen and {chosen} or {} end
        for _,actor in ipairs(candidates) do kb_tome_v2_action(rule,actor,context,rule) end
        return
    end
    if kind=="unit_stat" or kind=="unit_percent" or kind=="round_effect" or kind=="triggered_effect" then
        local anchor=k2_anchor()
        if kind=="triggered_effect" and (rule.event or rule.trigger)~="round_start" then
            -- Delayed battle buffs are still applied when their original trigger is no longer active.
            for _,action in ipairs(rule.actions or {}) do if action.starts=="next_round" then
                for actor=1,Attack.act_count()-1 do if Attack.get_caa(actor) then
                    local key="pending:"..rule.rule_id..":"..action.stat
                    local start=k2_number(k2_get(actor,key))
                    if start>0 and round>start then local delayed=k2_copy(action);delayed.starts=nil;delayed.recipient=nil;context.actor=actor;kb_tome_v2_action(delayed,actor,context,rule);k2_put(actor,key,0) end
                end end
            end end
            return
        end
        if kind=="triggered_effect" and not rule.target then
            context.actor=anchor
            if k2_condition(rule,context) and kb_tome_v2_limit(rule,context,true) then k2_actions(rule,anchor,context) end
            return
        end
        for actor=1,Attack.act_count()-1 do
            if kb_tome_v2_match(actor,rule.target,context) and Attack.act_size(actor)>0 then
                context.actor=actor
                local matches=k2_condition(rule,context)
                if kind=="round_effect" and rule.source then matches=matches and table.getn(k2_near(actor,rule.source,rule.cellDistance or 1,rule.target and rule.target.excludeSource,context))>0 end
                if matches then
                    if kind=="unit_stat" or kind=="unit_percent" then
                        if rule.stat~="damage" then local action=k2_copy(rule);action.duration="battle_end";kb_tome_v2_action(action,actor,context,rule) end
                    elseif kb_tome_v2_limit(rule,context,true) then k2_actions(rule,actor,context) end
                end
            end
        end
    end
end
function kb_tome_v2_refresh_unit(actor,context)
    context=context or {round=kb_tome_v2_current_round()}
    local function apply(rule)
        if (rule.kind=="army_composition" or rule.kind=="composition_bonus") and kb_tome_v2_composition(rule) then
            for index,child in ipairs(rule.effects or {}) do
                local nested=k2_copy(child)
                nested.rule_id=rule.rule_id..":"..index
                nested.owner_id=rule.owner_id
                nested.target=child.target or rule.target
                apply(nested)
            end
        elseif (rule.kind=="unit_stat" or rule.kind=="unit_percent") and rule.stat~="damage" and
            not rule.trigger and k2_round_allowed(rule,context.round) and kb_tome_v2_match(actor,rule.target,context) then
            local action=k2_copy(rule)
            action.duration="battle_end"
            kb_tome_v2_action(action,actor,context,rule)
        end
    end
    for _,rule in ipairs(kb_tome_v2_rules()) do apply(rule) end
end

local function k2_expire(rule,actor,round)
    if rule.kind=="army_composition" or rule.kind=="composition_bonus" then
        for index,child in ipairs(rule.effects or {}) do local nested=k2_copy(child);nested.rule_id=rule.rule_id..":"..index;k2_expire(nested,actor,round) end
        return
    end
    local actions=rule.actions or rule.effects or (rule.action and {rule.action}) or
        (rule.afterSuccessfulCast and rule.afterSuccessfulCast.effects) or {rule}
    for index,action in ipairs(actions) do
        if action.kind=="round_effect" or action.kind=="triggered_effect" or action.kind=="unit_stat" or action.kind=="unit_percent" then
            if not action.stat then local nested=k2_copy(action);nested.rule_id=rule.rule_id..":"..index;k2_expire(nested,actor,round) end
        end
        if action.stat then
            local key="mod:"..rule.rule_id..":"..(action.id or action.stat)
            local expiry=k2_number(k2_get(actor,key..":expiry"))
            if expiry>0 and expiry<=round then
                Attack.act_del_modificator(actor,kb_tome_v2_modifier_id(key))
                k2_put(actor,key..":amount",0);k2_put(actor,key..":stacks",0);k2_put(actor,key..":expiry",0)
            end
        end
    end
end
function kb_tome_v2_round(round)
    if not round or round<1 then return end
    k2_snapshot()
    local anchor=k2_anchor();if not anchor then return end
    if k2_number(k2_get(anchor,"round_done"))>=round then return end
    local rules=kb_tome_v2_rules()
    for actor=1,Attack.act_count()-1 do
        if Attack.get_caa(actor) then
            k2_put(actor,"round",round)
            for _,rule in ipairs(rules) do k2_expire(rule,actor,round) end
        end
    end
    -- Composition snapshots must precede round effects and troop restoration.
    for _,rule in ipairs(rules) do if rule.kind=="army_composition" or rule.kind=="composition_bonus" then kb_tome_v2_composition(rule) end end
    -- Apply permanent troop health before recording the restoration ceiling.
    local function static(rule)
        if rule.kind=="unit_stat" or rule.kind=="unit_percent" then k2_round_rule(rule,round)
        elseif (rule.kind=="army_composition" or rule.kind=="composition_bonus") and kb_tome_v2_composition(rule) then
            for index,child in ipairs(rule.effects or {}) do
                local nested=k2_copy(child);nested.rule_id=rule.rule_id..":"..index;nested.target=child.target or rule.target;static(nested)
            end
        end
    end
    for _,rule in ipairs(rules) do static(rule) end
    for actor=1,Attack.act_count()-1 do if Attack.get_caa(actor) and k2_get(actor,"ceiling_done")~=1 then
        k2_put(actor,"initial_hp",Attack.act_initsize(actor)*Attack.act_get_par(actor,"health"));k2_put(actor,"ceiling_done",1)
    end end
    for _,rule in ipairs(rules) do k2_round_rule(rule,round) end
    for actor=1,Attack.act_count()-1 do
        if Attack.get_caa(actor) then
            local cell=Attack.cell_id(Attack.get_cell(actor))
            k2_put(actor,"prior_cell",k2_get(actor,"start_cell") or -1);k2_put(actor,"start_cell",cell)
            k2_put(actor,"round_done",round)
        end
    end
end
local function k2_damage_rules()
    local rules={}
    local function add(rule)
        table.insert(rules,rule)
        if (rule.kind=="army_composition" or rule.kind=="composition_bonus") and kb_tome_v2_composition(rule) then
            for index,child in ipairs(rule.effects or {}) do
                local nested=k2_copy(child);nested.rule_id=rule.rule_id..":"..index;nested.owner_id=rule.owner_id;nested.target=child.target or rule.target;add(nested)
            end
        end
    end
    for _,rule in ipairs(kb_tome_v2_rules()) do add(rule) end
    return rules
end
local function k2_damage_context(attacker,receiver,damage,critical,retaliation,minmax)
    local ranged
    if kb_tome_is_ranged_hit then ranged=kb_tome_is_ranged_hit(attacker)
    else
        -- Standalone legacy fixtures can load the core without effects.lua.
        ranged=Attack.act_is_thrower(attacker) and Attack.get_custom_param("arrows")=="1"
    end
    return {attacker=attacker,receiver=receiver,actor=attacker,damage=damage,actual_damage=math.min(damage,Attack.act_totalhp(receiver)),
        critical=critical,retaliation=retaliation,preview=minmax~=0,base_attack=true,round=kb_tome_v2_current_round(),
        range=ranged and "ranged" or "melee"}
end
function kb_tome_v2_critical(attacker,receiver,base_critical,retaliation,minmax)
    if minmax~=0 or not Attack.is_base_attack() or not Attack.get_caa(attacker) or
        Attack.act_belligerent(attacker)~=1 or Attack.act_belligerent(receiver)==1 then return base_critical end
    return kb_tome_v2_critical_context(k2_damage_context(attacker,receiver,1,base_critical,retaliation,minmax),base_critical)
end
function kb_tome_v2_critical_context(context,base_critical)
    for _,rule in ipairs(kb_tome_v2_rules()) do
        if rule.kind=="critical_rule" and k2_condition(rule,context) and kb_tome_v2_limit(rule,context,false) then
            -- Consume with the committed hit, after native dodge checks.
            if (rule.chance or 0)>=100 or Game.CurLocRand(100)<rule.chance then return true end
        end
    end
    return base_critical
end
function kb_tome_v2_damage(attacker,receiver,damage,critical,retaliation,minmax)
    if not Attack.is_base_attack() or not Attack.get_caa(attacker) or Attack.act_pawn(attacker) then
        if minmax==0 and receiver and Attack.get_caa(receiver) then
            k2_put(receiver,"last_base",0);k2_put(receiver,"last_actual",math.min(damage,Attack.act_totalhp(receiver)))
            for _,status in ipairs({"effect_burn","effect_poison","effect_shock","effect_freeze"}) do k2_put(receiver,"death_status:"..status,k2_status(receiver,status) and 1 or 0) end
        end
        if type(kb_tome_v2_spell_damage)=="function" then return kb_tome_v2_spell_damage(receiver,damage,minmax) end
        return damage
    end
    if damage<=0 or not Attack.get_caa(receiver) or Attack.act_belligerent(attacker)==Attack.act_belligerent(receiver) then return damage end
    return kb_tome_v2_damage_context(k2_damage_context(attacker,receiver,damage,critical,retaliation,minmax))
end
function kb_tome_v2_damage_context(context)
    local attacker,receiver=context.attacker,context.receiver
    local critical,retaliation=context.critical,context.retaliation
    local rules=k2_damage_rules();local outgoing=Attack.act_belligerent(attacker)==1
    for _,rule in ipairs(rules) do
        local incoming=rule.direction=="incoming" or rule.kind=="incoming_damage"
        if rule.kind=="unit_percent" and rule.stat=="damage" and outgoing and kb_tome_v2_match(attacker,rule.target,context) then
            context.damage=context.damage*(1+rule.amount/100)
        elseif (rule.kind=="conditional_damage" or rule.kind=="incoming_damage") and outgoing~=incoming and
            k2_condition(rule,context) and kb_tome_v2_limit(rule,context,false) then
            local before=context.damage
            context.damage=context.damage*(1+rule.amount/100)
            if not context.preview and kb_tome_qa_record then kb_tome_qa_record(incoming and "incoming_rule" or "outgoing_rule",before,rule.amount,context.damage) end
            if not context.preview then kb_tome_v2_limit(rule,context,true) end
        elseif rule.kind=="critical_rule" and critical and outgoing and k2_condition(rule,context) and not context.preview then
            kb_tome_v2_limit(rule,context,true)
        elseif rule.kind=="triggered_effect" then
            local before=k2_copy(context);before.phase="before_damage"
            if rule.phase=="before_damage" then
                k2_fire(rule,"base_hit",before);k2_fire(rule,"receive_base_hit",before)
                context.damage=before.damage
            end
        end
        if outgoing and retaliation and k2_number(k2_get(attacker,"charge_round:"..rule.rule_id))==context.round then
            local charge=k2_number(k2_get(attacker,"charge:"..rule.rule_id))
            context.damage=context.damage*(1+charge/100)
            if not context.preview then k2_put(attacker,"charge:"..rule.rule_id,0) end
        end
    end
    for _,rule in ipairs(rules) do
        if rule.kind=="lethal_guard" and not outgoing and kb_tome_v2_match(receiver,rule.target,context) and context.damage>=Attack.act_totalhp(receiver) then
            context.actor=receiver
            if kb_tome_v2_limit(rule,context,false) then
                context.damage=math.max(0,Attack.act_totalhp(receiver)-(rule.leaveTotalHp or 1))
                if not context.preview then kb_tome_v2_limit(rule,context,true) end
            end
            context.actor=attacker
        end
    end
    if not context.preview then
        context.actual_damage=math.min(context.damage,Attack.act_totalhp(receiver))
        context.phase="after_damage"
        -- Capture statuses before any tome proc; all checkBeforeHit rules see this immutable view.
        context.before={};context.before[receiver]={};context.before[attacker]={}
        for _,status in ipairs({"effect_burn","effect_poison","effect_shock","effect_freeze","spell_weakness","spell_crue_fate","spell_defenseless","spell_scare","spell_slow"}) do
            context.before[receiver][status]=k2_status(receiver,status)
            context.before[attacker][status]=k2_status(attacker,status)
            k2_put(receiver,"death_status:"..status,context.before[receiver][status] and 1 or 0)
        end
        k2_put(receiver,"last_base",1);k2_put(receiver,"last_range",context.range);k2_put(receiver,"last_actual",context.actual_damage)
        kb_tome_v2_event("base_hit",context);kb_tome_v2_event("receive_base_hit",context)
        if outgoing then
            k2_put(attacker,"basehits",k2_number(k2_get(attacker,"basehits"))+1)
            k2_put(receiver,"player_hits",k2_number(k2_get(receiver,"player_hits"))+1)
            k2_put(receiver,"hitby:"..tostring(k2_get(attacker,"identity") or attacker),context.round)
            if (kb_types_pair(Attack.act_name(attacker)) or {}).attack=="hero" then k2_put(receiver,"hero_hits",k2_number(k2_get(receiver,"hero_hits"))+1) end
        end
        for _,rule in ipairs(rules) do if rule.kind=="proc" and outgoing and kb_tome_v2_match(attacker,rule.target,context) and Game.CurLocRand(100)<rule.chance then k2_native_status(rule.status,receiver,context) end end
    end
    return math.max(0,context.damage)
end
function kb_tome_v2_knockout(attacker,victim)
    if not victim or Attack.act_belligerent(victim)==1 or not k2_original(victim) or
        k2_get(victim,"death_done")==1 then return end
    k2_put(victim,"death_done",1)
    local anchor=k2_anchor();if not anchor then return end
    k2_army_put("enemy_deaths",k2_number(k2_army_get("enemy_deaths"))+1)
    local context={attacker=attacker,killer=attacker,receiver=victim,victim=victim,actor=attacker,
        base_attack=k2_get(victim,"last_base")==1,range=k2_get(victim,"last_range"),actual_damage=k2_number(k2_get(victim,"last_actual")),
        round=kb_tome_v2_current_round(),before={},dead_actor=victim}
    context.before[victim]={}
    for _,status in ipairs({"effect_burn","effect_poison","effect_shock","effect_freeze"}) do context.before[victim][status]=k2_get(victim,"death_status:"..status)==1 end
    if attacker and Attack.get_caa(attacker) and Attack.act_belligerent(attacker)==1 then kb_tome_v2_event("unit_kill",context) end
    kb_tome_v2_event("enemy_original_death",context)
end
function kb_tome_v2_meta_match(unit,selector)
    selector=selector or {}
    local meta=(kb_tome_unit_meta or {})[unit] or {};local pair=kb_types_pair and kb_types_pair(unit) or {}
    if selector.side=="enemy" then return false end
    if selector.units and not k2_contains(selector.units,unit) then return false end
    if selector.races and not k2_contains(selector.races,meta.race) and not k2_contains(selector.orUnits,unit) then return false end
    if k2_contains(selector.excludeRaces,meta.race) then return false end
    if selector.range and selector.range~=meta.range then return false end
    if selector.attackType and selector.attackType~=pair.attack then return false end
    if selector.armorType and selector.armorType~=pair.armor then return false end
    if selector.armorTypes and not k2_contains(selector.armorTypes,pair.armor) then return false end
    if selector.group and not k2_group(selector.group,unit,nil,{}) then return false end
    if selector.groupsAny then
        local found=false;for _,group in ipairs(selector.groupsAny) do if k2_group(group,unit,nil,{}) then found=true end end
        if not found then return false end
    end
    if selector.eligibility then
        local eligibility=(kb_tome_definition.eligibilityGroups or {})[selector.eligibility]
        if eligibility then return kb_tome_v2_meta_match(unit,eligibility) end
        if meta.race=="undead" or meta.race=="demon" or k2_contains(meta.features,"mech") or k2_contains(meta.features,"golem") or
            (selector.eligibility=="living" and k2_contains(meta.features,"plant")) then return false end
    end
    for _,feature in ipairs(selector.tags or selector.featuresAll or {}) do if not k2_contains(meta.features,feature) then return false end end
    for _,feature in ipairs(selector.excludeTags or selector.excludeFeatures or {}) do if k2_contains(meta.features,feature) then return false end end
    if selector.featuresAny then
        local found=false
        for _,feature in ipairs(selector.featuresAny) do if k2_contains(meta.features,feature) then found=true end end
        if not found and not k2_contains(selector.orUnits,unit) then return false end
    end
    return true
end
function kb_tome_v2_unit_bonus(unit,stat,base)
    local total=0
    local aliases={movement="speed",crit="critical",hp="health"};stat=aliases[stat] or stat
    for _,rule in ipairs(kb_tome_v2_rules()) do
        local match=kb_tome_v2_meta_match(unit,rule.target) and not rule.rounds and not rule.trigger
        local rule_stat=aliases[rule.stat] or rule.stat
        if match and rule_stat==stat then
            if rule.kind=="unit_stat" then total=total+rule.amount
            elseif rule.kind=="unit_percent" then total=total+math.floor((base or 0)*rule.amount/100) end
        end
    end
    return total
end
function kb_tome_v2_signed_damage(attacker,receiver,damage,critical,retaliation,minmax)
    if kb_tome_native_probe_damage then kb_tome_native_probe_damage(attacker,receiver,minmax) end
    local sign=damage<0 and -1 or 1
    return sign*kb_tome_v2_damage(attacker,receiver,math.abs(damage),critical,retaliation,minmax)
end
function kb_tome_v2_status_power(status,damage,source)
    local side=nil
    if type(source)=="table" then side=source.side
    elseif source and Attack.get_caa(source) then side=Attack.act_belligerent(source) end
    if side~=1 then return damage end
    local bonus=0
    for _,rule in ipairs(kb_tome_v2_rules()) do if rule.kind=="status_power" and rule.status==status then bonus=bonus+rule.amount end end
    return damage*(1+bonus/100)
end

-- Higher tome spell adapters. ASCII, Lua 5.0. No native calls at file load.
kb_tome_v2_spell_state = kb_tome_v2_spell_state or {}
local spell_state = kb_tome_v2_spell_state
kb_tome_v2_spell_base_parameter = kb_tome_v2_spell_base_parameter or kb_tome_spell_parameter
function kb_tome_qa_enabled()
    return Game and Game.GVNum and Game.GVNum("kb_tome_qa_trace")==1
end
function kb_tome_qa_record(name,before,bonus,after)
    if not kb_tome_qa_enabled() then return end
    local prefix="kb_tome_qa_"..name.."_"
    for key,value in pairs({before=before,bonus=bonus,after=after}) do
        if type(value)=="string" then local _,_,first=string.find(value,"^%s*([%+%-]?%d+%.?%d*)");value=tonumber(first) end
        if type(value)=="number" then Game.GVNum(prefix..key,value) end
    end
    Game.GVNum(prefix.."count",(tonumber((Game.GVNum(prefix.."count"))) or 0)+1)
end

local function invoke(native,a,b,c,d,e,f,g,h)
    -- Native bindings distinguish overloaded call arity. Trim trailing omitted
    -- arguments while retaining every interior nil supplied by stock callers.
    if h ~= nil then return native(a,b,c,d,e,f,g,h)
    elseif g ~= nil then return native(a,b,c,d,e,f,g)
    elseif f ~= nil then return native(a,b,c,d,e,f)
    elseif e ~= nil then return native(a,b,c,d,e)
    elseif d ~= nil then return native(a,b,c,d)
    elseif c ~= nil then return native(a,b,c)
    elseif b ~= nil then return native(a,b)
    elseif a ~= nil then return native(a)
    else return native() end
end

local function summon_scope(scope,native,a,b,c,d,e,f,g,h)
    if not Game or not Game.GVNum then return invoke(native,a,b,c,d,e,f,g,h) end
    local previous=Game.GVNum("kb_tome_summon_scope")
    Game.GVNum("kb_tome_summon_scope",scope)
    local results
    local valid,reason=pcall(function() results={invoke(native,a,b,c,d,e,f,g,h)} end)
    Game.GVNum("kb_tome_summon_scope",previous or 0)
    if not valid then error(reason) end
    return unpack(results)
end
function kb_tome_v2_unit_summon_cast(native,a,b,c,d,e,f,g,h)
    -- Only registered creature script_attack callbacks enter this function.
    return summon_scope(Attack.act_belligerent()==1 and 1 or -1,native,a,b,c,d,e,f,g,h)
end
function kb_tome_v2_summon_followup(native,a,b,c,d,e,f,g,h)
    -- Native summoned-unit lifecycle; preserve owner, without an ability bonus.
    return summon_scope(Attack.act_belligerent(a or 0)==1 and 2 or -2,native,a,b,c,d,e,f,g,h)
end

local function contains(values, value)
    if type(values) ~= "table" then return false end
    for _, candidate in ipairs(values) do if candidate == value then return true end end
    return false
end

local function spell_rules()
    local result = {}
    local function composition_applies(rule)
        if not Game or not Game.LocIsArena() then return false end
        -- Arena visibility is not proof that the Attack function set exists.
        -- Only explicit actual cast/ability execution may inspect the roster.
        local scope=Game.GVNum and (tonumber((Game.GVNum("kb_tome_summon_scope"))) or 0) or 0
        if not spell_state.context and scope<=0 then return false end
        if spell_state.context and (spell_state.context.preview or spell_state.context.suppressed) then return false end
        return kb_tome_v2_composition(rule)
    end
    local function collect(rule, parent)
        if rule.kind == "composition_bonus" or rule.kind == "army_composition" then
            if composition_applies(rule) then
                for index, child in ipairs(rule.effects or {}) do
                    local copy = {}
                    for key, value in pairs(child) do copy[key] = value end
                    copy.rule_id = copy.rule_id or rule.rule_id .. ":" .. index
                    copy.owner_id = copy.owner_id or rule.owner_id
                    collect(copy,rule)
                end
            end
        elseif rule.kind == "spell_modifier" or rule.kind == "spell_power" or
            rule.kind == "spell_damage_modifier" or rule.kind == "summon_modifier" then
            table.insert(result,rule)
        end
    end
    for _, rule in ipairs(kb_tome_v2_rules()) do collect(rule) end
    return result
end

local function applies(rule, id, component)
    if rule.spellIds ~= "all_damaging_hero_spells" and rule.spellId ~= id and not contains(rule.spellIds,id) then return false end
    if rule.spellIds == "all_damaging_hero_spells" and component ~= "damage" then return false end
    if rule.component and rule.component ~= component and
        not (component == "summon" and rule.component == "summon_health") then return false end
    return true
end

local function component_percent(id, component, receiver)
    local bonus = 0
    for _, rule in ipairs(spell_rules()) do
        if applies(rule,id,component) and rule.kind ~= "spell_damage_modifier" then
            if rule.kind == "spell_power" then bonus = bonus + (tonumber(rule.amount) or 0) end
            if rule.kind == "spell_modifier" then
                bonus = bonus + (tonumber(rule.powerPercent) or 0)
                if rule.parameter == "power" and rule.operation == "percent" then bonus = bonus + (tonumber(rule.amount) or 0) end
                if component == "damage" then
                    bonus = bonus + (tonumber(rule.damagePercent) or 0)
                    if receiver ~= nil then
                        for _, conditional in ipairs(rule.conditionalDamage or {}) do
                            local status = conditional.enemyStatus
                            if status and string.sub(status,1,7) ~= "effect_" then status = "effect_" .. status end
                            if status and kb_tome_v2_match(receiver,{side="enemy"},{}) and Attack.act_is_spell(receiver,status) then
                                bonus = bonus + (tonumber(conditional.amount) or 0)
                            end
                        end
                    end
                elseif component == "healing" then bonus = bonus + (tonumber(rule.healingPercent) or 0)
                elseif component == "summon" then bonus = bonus + (tonumber(rule.summonBudgetPercent) or 0) end
            end
        end
    end
    return bonus
end

local function scaled(number, percent)
    return math.max(0, math.floor(number * math.max(0,1+percent/100)+0.5))
end

local function transform(raw, operation)
    if type(raw) ~= "string" and type(raw) ~= "number" then return raw end
    local changed = string.gsub(tostring(raw),"%d+%.?%d*",function(value) return tostring(operation(tonumber(value))) end)
    if type(raw) == "number" then return tonumber(changed) end
    return changed
end

function kb_tome_v2_spell_duration(id, value)
    local add, minimum, maximum = 0, nil, nil
    for _, rule in ipairs(spell_rules()) do
        if applies(rule,id) then
            add = add + (tonumber(rule.durationAdd) or 0)
            if rule.parameter == "duration" then add = add + (tonumber(rule.amount) or 0) end
            if rule.minimumDuration then minimum = math.max(minimum or 0,rule.minimumDuration) end
            if rule.maximumDuration then maximum = math.min(maximum or rule.maximumDuration,rule.maximumDuration) end
        end
    end
    local result = tonumber(value)
    if result == nil then return value end
    result = result + add
    if minimum then result = math.max(minimum,result) end
    if maximum then result = math.min(maximum,result) end
    if spell_state.context and not spell_state.context.preview and not spell_state.context.suppressed and kb_tome_qa_enabled() then
        kb_tome_qa_record("duration",tonumber(value),add,result);Game.GVNum("kb_tome_qa_duration_bless",id=="spell_bless" and 1 or 0)
    end
    return result
end

local function parameter_context(id)
    if spell_state.context then return spell_state.context.spell_id == id end
    if kb_tome_spell_player_context then return kb_tome_spell_player_context(id) end
    return type(id)=="string" and string.sub(id,1,6)=="spell_" and Game and not Game.LocIsArena() or false
end

function kb_tome_spell_parameter(id,key)
    local baseline = kb_tome_v2_spell_base_parameter(id,key)
    if type(id)~="string" or string.sub(id,1,6)~="spell_" then return baseline end
    if key~="duration" and key~="lead" and key~="leadership" and key~="leadship" and key~="health" and
        key~="power" and key~="rephits" and key~="heal" and key~="cure_hp" and key~="damage" and key~="periphery_damage" then return baseline end
    if not parameter_context(id) then return baseline end
    local live = spell_state.context ~= nil
    if key == "duration" then
        -- Change the final native duration after intellect, including hard caps.
        if live then return baseline end
        return transform(baseline,function(value) return kb_tome_v2_spell_duration(id,value) end)
    end
    local component
    if key == "lead" or key == "leadership" or key == "leadship" or
        (id == "spell_necromancy" and (key == "health" or key == "power")) then component = "summon"
    elseif key == "rephits" or key == "heal" or key == "cure_hp" then component = "healing"
    elseif key == "damage" or key == "periphery_damage" or key == "power" then component = "damage" end
    if not component or component == "summon" or id == "spell_phantom" then return baseline end
    if not live and component ~= "summon" and id ~= "spell_trap" and Game and Game.LocIsArena() then
        return baseline
    end
    -- Healing consumes the shared Holy Rain roll at act_cure, not its damage half.
    -- All direct spell damage consumes recipient-specific rules at native damage.
    if live and component ~= "summon" and id ~= "spell_trap" then return baseline end
    if id == "spell_holy_rain" then return baseline end
    local percent = component_percent(id,component)
    if percent == 0 then return baseline end
    return transform(baseline,function(value) return scaled(value,percent) end)
end

local function native_damage_context()
    if spell_state.context then return spell_state.context end
    -- Arena and spell-power callbacks may execute in another Lua environment.
    -- Native attack storage is shared by those callbacks and serialized by the
    -- engine for multi-cycle attacks; Lua locals are not a transport.
    if Attack.get_caa(0) ~= nil or Attack.act_belligerent() ~= 1 then return nil end
    local id=Attack.val_restore("kbt2_spell_id")
    local side=tonumber((Attack.val_restore("kbt2_spell_side")))
    if type(id)~="string" or string.sub(id,1,6)~="spell_" or side~=1 then return nil end
    return {spell_id=id,preview=false}
end

function kb_tome_v2_spell_damage(receiver,damage,minmax)
    local context = native_damage_context()
    if not context or context.suppressed or context.spell_id == "spell_trap" then return damage end
    local result = damage * math.max(0,1+component_percent(context.spell_id,"damage",receiver)/100)
    for _, rule in ipairs(spell_rules()) do
        if rule.kind == "spell_damage_modifier" and applies(rule,context.spell_id,"damage") and
            kb_tome_v2_match(receiver,rule.target,context) then result = result * rule.damageMultiplier end
    end
    result=math.max(0,math.floor(result+0.5))
    if minmax==0 and not context.preview and kb_tome_qa_enabled() then
        kb_tome_qa_record("damage",damage,damage~=0 and (result/damage-1)*100 or 0,result)
        Game.GVNum("kb_tome_qa_damage_lightning",context.spell_id=="spell_lightning" and 1 or 0)
        Game.GVNum("kb_tome_qa_damage_cell",Attack.cell_id(Attack.get_cell(receiver)))
    end
    return result
end

local function changed()
    if spell_state.context and not spell_state.context.suppressed then spell_state.context.changed = true end
end

function kb_tome_v2_spell_effect(native,a,b,c,d,e,f,g,h)
    local result, second = invoke(native,a,b,c,d,e,f,g,h)
    if result ~= false then changed() end
    return result, second
end

local function total_hp(actor)
    if not Attack.get_caa(actor) then return 0 end
    return tonumber((Attack.act_totalhp(actor))) or 0
end

local function healed(actor,before)
    local context = spell_state.context
    if not context or context.suppressed then return end
    changed()
    local restored = total_hp(actor)-before
    if restored > 0 then
        kb_tome_v2_event("hero_heal_applied",{spell_id=context.spell_id,receiver=actor,
            healed_actor=actor,actual_hp_restored=restored,actual_damage=0,preview=false})
    end
end

function kb_tome_v2_spell_cure(native,actor,amount,delay)
    local context = spell_state.context
    local before = context and total_hp(actor) or 0
    if context and not context.suppressed then amount = scaled(amount,component_percent(context.spell_id,"healing",actor)) end
    local result = invoke(native,actor,amount,delay)
    if context then healed(actor,before) end
    return result
end

function kb_tome_v2_spell_resurrect(native,cell,amount,a,b)
    local context = spell_state.context
    local before = context and total_hp(cell) or 0
    if context and not context.suppressed then amount = scaled(amount,component_percent(context.spell_id,"healing",cell)) end
    local result = invoke(native,cell,amount,a,b)
    if context then healed(cell,before) end
    return result
end

function kb_tome_v2_spell_apply(native,actor,id,duration,flag)
    local context = spell_state.context
    if context and not context.suppressed and context.spell_id == id then duration = kb_tome_v2_spell_duration(id,duration) end
    local result = invoke(native,actor,id,duration,flag)
    changed()
    return result
end

function kb_tome_v2_spell_spawn(native,cell,side,name,angle,count)
    local context = spell_state.context
    local location = context and Attack.get_cell(cell) or cell
    if context and not context.suppressed and context.spell_id == "spell_phantom" then
        for _, rule in ipairs(spell_rules()) do
            if applies(rule,context.spell_id,"summon") and (rule.capSourceCount or rule.capAtSourceSize) then
                local source = Attack.val_restore("source_unit")
                if source ~= nil and count ~= nil then count = math.min(count,Attack.act_size(source)) end
            end
        end
    end
    local result = invoke(native,cell,side,name,angle,count)
    if result ~= false then
        if context and not context.suppressed then changed() end
        local actor = Attack.get_caa(location)
        if actor then
            local event = {spell_id=context and context.spell_id,actor=actor,receiver=actor,spawned_actor=actor,preview=false,
                round=kb_tome_v2_current_round and kb_tome_v2_current_round() or 1}
            if kb_tome_refresh_unit then kb_tome_refresh_unit(actor,event.round) end
            local ability=not context and Game and Game.GVNum and Game.GVNum("kb_tome_summon_scope")==1
            if ((context and not context.suppressed) or ability) and Attack.act_belligerent(actor)==1 then
                if context then
                    for _, rule in ipairs(spell_rules()) do
                        if rule.kind == "summon_modifier" and applies(rule,context.spell_id,"summon") and kb_tome_v2_match(actor,rule.target,event) then
                            for _, action in ipairs(rule.effects or {}) do kb_tome_v2_action(action,actor,event,rule) end
                        end
                    end
                end
                kb_tome_v2_event("unit_spawn",event)
            elseif kb_tome_v2_refresh_unit then
                Attack.val_store(actor,"kbt2:original",0)
                kb_tome_v2_refresh_unit(actor,event)
            end
        end
    end
    return result
end

function kb_tome_v2_spell_summon_power(id,native,a,b,c,d)
    local power,second,third = invoke(native,a,b,c,d)
    local raw=power
    if parameter_context(id) and type(power) == "number" then
        local bonus=component_percent(id,"summon")
        local effects=type(kb_tome_effects_active)=="function" and kb_tome_effects_active() or {}
        for _,effect in ipairs(effects or {}) do
            if effect.kind=="summon_power" and contains(effect.sources,"spell") then
                bonus=bonus+(tonumber(effect.amount) or 0)
            end
        end
        power = math.max(0,math.floor(power*math.max(0,1+bonus/100)+0.000001))
    end
    local index=({spell_phantom=1,spell_necromancy=2,spell_animal_call=3,spell_demonologist=4})[id]
    if index and type(raw)=="number" and type(power)=="number" and spell_state.context and spell_state.context.spell_id==id and not spell_state.context.preview and not spell_state.context.suppressed and kb_tome_qa_enabled() then
        kb_tome_qa_record("summon",raw,raw~=0 and (power/raw-1)*100 or 0,power)
        Game.GVNum("kb_tome_qa_summon_spell",index)
    end
    return power,second,third
end

function kb_tome_v2_spell_reset()
    spell_state.context = nil
end

function kb_tome_v2_burn_source(actor,source)
    local side
    if source ~= nil and Attack.get_caa(source) ~= nil then side = Attack.act_belligerent(source)
    else side = Attack.act_belligerent() end
    -- This parameter belongs to the newly attached native spell, so removal,
    -- dispelling, replacement and serialization follow the engine's lifecycle.
    Attack.act_spell_param(actor,"effect_burn","kbt_owner_side",side)
end

function kb_tome_v2_burn_damage(actor,damage)
    local side = tonumber((Attack.act_spell_param(actor,"effect_burn","kbt_owner_side")))
    if side ~= 1 then return damage end
    return kb_tome_v2_status_power("burn",damage,{side=side})
end

function kb_tome_v2_spell_resource(native,stat,key,value)
    local context = spell_state.context
    if context and not context.suppressed and stat == "mana" and key == "count" and value ~= nil then
        local before = native(stat,key)
        if value > before then
            local percent = 0
            for _, rule in ipairs(spell_rules()) do
                if applies(rule,context.spell_id) then percent = percent + (tonumber(rule.manaRestoredPercent) or 0) end
            end
            value = math.min(native(stat,"limit"),before+scaled(value-before,percent))
        end
    end
    local result = invoke(native,stat,key,value)
    if value ~= nil then changed() end
    return result
end

local function success(context)
    for _, rule in ipairs(spell_rules()) do
        if applies(rule,context.spell_id) and rule.kind == "spell_modifier" then
            local refund = tonumber(rule.refundManaAfterSuccessfulCast) or 0
            if rule.parameter == "mana_refund" then refund = refund + (tonumber(rule.amount) or 0) end
            if refund > 0 and kb_tome_v2_limit(rule,context,true) then
                local trace=kb_tome_qa_enabled()
                local before=trace and Logic.hero_lu_item("mana","count")
                kb_tome_v2_action({action="mana",amount=refund},nil,context,rule)
                if trace then
                    kb_tome_qa_record("refund",before,refund,Logic.hero_lu_item("mana","count"));Game.GVNum("kb_tome_qa_refund_bless",context.spell_id=="spell_bless" and 1 or 0)
                end
            end
            local after = rule.afterSuccessfulCast
            if after then
                local limited = {}
                for key, value in pairs(rule) do limited[key] = value end
                limited.rule_id = rule.rule_id .. ":after"
                limited.limit = after.limit
                if kb_tome_v2_limit(limited,context,true) then
                    for actor = 1,Attack.act_count()-1 do
                        if (after.target == "spell_target" and context.receiver and Attack.act_equal(actor,context.receiver)) or
                            (type(after.target) == "table" and kb_tome_v2_match(actor,after.target,context)) then
                            for _, action in ipairs(after.effects or {}) do kb_tome_v2_action(action,actor,context,rule) end
                        end
                    end
                end
            end
        end
    end
    kb_tome_v2_event("hero_spell_success",context)
end

function kb_tome_v2_probe_spell(id,receiver,callback)
    if not kb_tome_v2_probe_scope_active or not kb_tome_v2_probe_scope_active() then error("Native spell probe scope is not armed") end
    local previous=spell_state.context
    local context={spell_id=id,receiver=receiver,spell_target=receiver,preview=false,changed=false}
    spell_state.context=context
    local valid,result=pcall(callback)
    if valid and result~=false and context.changed then
        valid,result=pcall(function() success(context);return result end)
    end
    spell_state.context=previous
    if not valid then error(result) end
    return result
end

function kb_tome_v2_spell_cast(id,native,a,b,c,d,e,f,g,h)
    if spell_state.context or Attack.get_caa(0) ~= nil then return invoke(native,a,b,c,d,e,f,g,h) end
    if Attack.act_belligerent() ~= 1 then
        Attack.val_store("kbt2_spell_id","")
        Attack.val_store("kbt2_spell_side",2)
        return summon_scope(-2,native,a,b,c,d,e,f,g,h)
    end
    Attack.val_store("kbt2_spell_id",id)
    Attack.val_store("kbt2_spell_side",1)
    local receiver = Attack.get_target()
    if id == "spell_teleport" and Attack.get_cycle() == 1 then receiver = Attack.val_restore("teleport_source") end
    local context = {spell_id=id,receiver=receiver,spell_target=receiver,preview=false,changed=false}
    spell_state.context = context
    -- A failed native callback must clear its context and remain observable.
    local valid,result = pcall(function() return summon_scope(2,native,a,b,c,d,e,f,g,h) end)
    spell_state.context = nil
    if not valid then
        Attack.val_store("kbt2_spell_id","")
        error(result)
    end
    if result==false then Attack.val_store("kbt2_spell_id","") end
    if result == true and context.changed then success(context) end
    return result
end

function kb_tome_v2_spell_delayed(id,native,a,b,c,d,e)
    if spell_state.context then return invoke(native,a,b,c,d,e) end
    if tonumber((Attack.val_restore("belligerent"))) ~= 1 then return summon_scope(-2,native,a,b,c,d,e) end
    local context = {spell_id=id,preview=false,changed=false}
    spell_state.context = context
    local valid,result = pcall(function() return summon_scope(2,native,a,b,c,d,e) end)
    spell_state.context = nil
    if not valid then error(result) end
    return result
end

function kb_tome_v2_native_spell(action,actor,context)
    -- Stock spell_weakness_attack(lvl,dmgts) ultimately attaches only the native
    -- spell marker: arena.lua reads that marker to force the minimum damage roll.
    if action.spellId ~= "spell_weakness" or action.strength ~= "base" then error("Unsupported native tome spell action") end
    if not Attack.get_caa(actor) then return false end
    local previous = spell_state.context
    spell_state.context = {suppressed=true}
    Attack.act_del_spell(actor,"spell_weakness")
    Attack.act_del_spell(actor,"spell_bless")
    Attack.act_apply_spell_begin(actor,"spell_weakness",action.durationRounds or 1,false)
    Attack.act_apply_spell_end()
    spell_state.context = previous
    return true
end

-- Lightweight native evidence. Files are empty: the engine does not expose write().
local kbt2_audit_seen={}
function kb_tome_v2_trace(event,rule,detail)
    local owner=type(rule)=="table" and rule.rule_id or tostring(rule or "runtime")
    local key=string.gsub(event.."_"..owner.."_"..tostring(detail or "ok"),"[^%w_%-]","_")
    if kbt2_audit_seen[key] then return end
    kbt2_audit_seen[key]=true
    -- Diagnostics must never change or interrupt the native battle.
    pcall(function()
        local file=io.open("bridge-mailbox/tome_audit_"..string.sub(key,1,160)..".ready","wb")
        if file then file:close() end
    end)
end

if type(kb_tome_v2_damage)=="function" then
    local native_damage=kb_tome_v2_damage
    function kb_tome_v2_damage(attacker,receiver,damage,critical,retaliation,minmax)
        local phase=minmax==0 and "actual" or "preview"
        kb_tome_v2_trace("damage_enter",phase,"begin")
        local ok,result=pcall(native_damage,attacker,receiver,damage,critical,retaliation,minmax)
        if not ok then kb_tome_v2_trace("error","damage",result);error(result) end
        kb_tome_v2_trace("damage_ok",phase,"ok")
        return result
    end
end

if type(kb_tome_v2_knockout)=="function" then
    local native_knockout=kb_tome_v2_knockout
    function kb_tome_v2_knockout(attacker,victim)
        kb_tome_v2_trace("knockout_enter","native","begin")
        local ok,result=pcall(native_knockout,attacker,victim)
        if not ok then kb_tome_v2_trace("error","knockout",result);error(result) end
        kb_tome_v2_trace("knockout_ok","native","ok")
        return result
    end
end

local kbt2_audit_round=kb_tome_v2_round
function kb_tome_v2_round(round)
    local ok,reason=pcall(kbt2_audit_round,round)
    if not ok then
        kb_tome_v2_trace("error","round",reason)
        error(reason)
    end
    local actors=0
    for actor=1,Attack.act_count()-1 do
        if Attack.get_caa(actor) and not Attack.act_pawn(actor) then actors=actors+1 end
    end
    kb_tome_v2_trace("native_round",tostring(round),"actors_"..actors.."_rules_"..table.getn(kb_tome_v2_rules()))
end

-- Developer-only native test entry. Inert without an explicitly armed request.
local function probe_read(path)
    local file=io.open(path,"rb")
    if not file then return nil end
    local value=file:read("*a");file:close()
    return value
end
local function probe_token()
    local request=probe_read("../Workspace/tome-game/native-run/tome_probe_request.txt")
    if type(request)~="string" then return nil end
    local first,last,run=string.find(request,"^v1|(%x+)|armed%s*$")
    if not first or string.len(run)~=16 then return nil end
    return run
end
local function probe_emit(state,label,actual,expected)
    state.output=(state.output or 0)+1
    local result="info"
    if expected~=nil and expected~="observation" then
        local equals=actual==expected
        if type(actual)=="number" and type(expected)=="number" then equals=math.abs(actual-expected)<0.00001 end
        result=equals and "pass" or "fail"
    end
    local function safe(value) return string.sub(string.gsub(tostring(value),"[^%w_%.%-]","~"),1,42) end
    local function value(value) return string.sub(string.gsub(safe(value),"_","~u"),1,42) end
    local path="../Workspace/tome-game/native-run/kbprobe_"..state.run.."_"..state.output.."_"..safe(label).."_"..result.."_"..value(actual).."_"..value(expected)..".ready"
    local file=io.open(path,"wb")
    if file then file:close() end
    if result=="fail" then state.failed=(state.failed or 0)+1 end
    return result~="fail"
end
function kb_tome_v2_probe_scope_active()
    return kb_tome_native_probe_state and kb_tome_native_probe_state.scope_active==true or false
end
local function probe_map_state(run)
    local state={run=run,output=0,failed=0}
    state.emit=function(label,actual,expected) return probe_emit(state,"map_"..label,actual,expected) end
    state.next=function(delay)
        state.scheduled=true
        Game.DelayExec(delay or 0.25,"kb_tome_probe_map:"..run)
    end
    kb_tome_native_map_state=state
    return state
end
function kb_tome_native_probe_map_tick()
    if not Game or not Logic or not Logic.is_available() or Game.LocIsArena() then return end
    local run=probe_token()
    if not run then return end
    local state=kb_tome_native_map_state
    if not state or state.run~=run then state=probe_map_state(run) end
    if not state.scheduled and not state.done then state.next(5) end
end
local function probe_map_step(run)
    local state=kb_tome_native_map_state
    if not state or state.run~=run then state=probe_map_state(run) end
    state.scheduled=false
    if state.done or Game.LocIsArena() then return end
    if not Logic.is_available() then state.next(1);return end
    local function module(name)
        local source=probe_read("../Workspace/tome-game/native-run/"..name)
        assert(type(source)=="string","Map probe source missing")
        local chunk,reason=loadstring(source,"@"..name)
        if not chunk then error(reason) end
        return chunk()
    end
    local valid,reason=pcall(function()
        if not kb_tome_native_cases then kb_tome_native_cases=module("native-cases.lua") end
        module("native_probe_map_host.lua").step(state)
    end)
    if not valid then state.emit("error",reason,"ok");state.done=true end
end
local function probe_state(run,round)
    local target=nil
    for actor=1,Attack.act_count()-1 do
        if Attack.get_caa(actor) and Attack.act_belligerent(actor)==1 and not Attack.act_pawn(actor) then
            target=Attack.cell_id(Attack.get_cell(actor));break
        end
    end
    local state={run=run,target=target,round=round,phase=0,output=0,failed=0}
    kb_tome_native_probe_state=state
    state.emit=function(label,actual,expected) return probe_emit(state,label,actual,expected) end
    state.next=function(delay)
        if state.done then return end
        state.sequence=(state.sequence or 0)+1
        Game.DelayExec(delay or 0.25,"kb_tome_probe:"..run..":"..state.sequence..":"..state.target)
    end
    state.emit("lua_loader",type(loadstring),"function")
    if not target or type(loadstring)~="function" then state.done=true end
    return state
end
function kb_tome_native_probe_start(round)
    local run=probe_token()
    if not run then return end
    local previous=kb_tome_native_probe_state
    if previous and previous.run==run then return end
    local state=probe_state(run,round)
    state.emit("armed_round",round,nil)
    state.next()
end
function kb_tome_native_probe_damage(attacker,receiver,minmax)
    local state=kb_tome_native_probe_state
    if not state or state.done or not state.core or state.core.phase~="wait_au" or minmax~=0 then return end
    if probe_token()~=state.run then return end
    local valid,reason=pcall(function()
        local source=probe_read("../Workspace/tome-game/native-run/native_probe_damage_host.lua")
        assert(type(source)=="string","Native damage probe source missing")
        local chunk,message=loadstring(source,"@native_probe_damage_host.lua")
        assert(chunk,message)
        chunk().run(state,attacker,receiver,minmax)
    end)
    if not valid then state.emit("damage_probe_error",reason,"ok");state.done=true end
end
function kb_tome_probe_delay(payload)
    if type(payload)~="string" then return false end
    local first,last,map_run=string.find(payload,"^kb_tome_probe_map:(%x+)$")
    if first then
        if probe_token()==map_run then probe_map_step(map_run) end
        return true
    end
    local first,last,run,sequence,target=string.find(payload,"^kb_tome_probe:(%x+):(%d+):(%d+)$")
    if not first then return false end
    if probe_token()~=run or not Game.LocIsArena() then return true end
    local active=kb_tome_native_probe_state
    if active and active.run==run and tonumber(sequence)~=active.sequence then return true end
    -- logic_hero and arena can have separate Lua globals. Carry the dispatch
    -- sequence through native save-scoped variables to the spell callback.
    Game.GVNum("kb_tome_probe_dispatch_run",tonumber(string.sub(run,1,8),16))
    Game.GVNum("kb_tome_probe_dispatch_seq",tonumber(sequence))
    Game.ExecSpell("spell_kbtprobe",tonumber(target),1)
    return true
end
function kb_tome_probe_step()
    local run=probe_token()
    if not run then return false end
    local state=kb_tome_native_probe_state
    if not state or state.run~=run then state=probe_state(run,0) end
    if state.done then return false end
    local dispatch_run=tonumber((Game.GVNum("kb_tome_probe_dispatch_run")))
    local dispatch_sequence=tonumber((Game.GVNum("kb_tome_probe_dispatch_seq")))
    if dispatch_run~=tonumber(string.sub(run,1,8),16) or dispatch_sequence~=state.sequence or state.consumed_sequence==dispatch_sequence then
        return true
    end
    state.consumed_sequence=dispatch_sequence
    if not state.entered then state.entered=true;state.emit("callback_entered",true,true) end
    local raw=probe_read("../Workspace/tome-game/native-run/tome_probe_program.lua")
    if type(raw)~="string" then state.emit("program",false,true);state.done=true;return false end
    local chunk,reason=loadstring(raw,"@tome_probe_program")
    if not chunk then state.emit("compile",reason,"ok");state.done=true;return false end
    local valid,module=pcall(chunk)
    if not valid or type(module)~="table" or type(module.step)~="function" then
        state.emit("module",module,"table_step");state.done=true;return false
    end
    local ok,error_text=pcall(module.step,state)
    if not ok then state.emit("error",error_text,"ok");state.done=true end
    if state.done then state.emit("finished",state.failed,0) end
    -- ExecSpell is a developer-triggered zero-cost spell. Commit its native
    -- animation queue; a false result can discard queued cleanup operations.
    return state.should_commit~=false
end

kb_affinity_definition=kb_tome_definition.affinity_tree
kb_affinity_definition.by_id={}
for _,node in ipairs(kb_affinity_definition.nodes) do kb_affinity_definition.by_id[node.id]=node end
-- Save-scoped affinity purchases; Lua 5.0 and existing tome transport.
function kb_affinity_points()
 local points={}
 for _,book in ipairs(kb_tome_definition.books) do
  if kb_tome_learned(book.id) then
   local amount=2
   for _,affinity in ipairs(book.affinities) do points[affinity]=(points[affinity] or 0)+amount end
  end
 end
 return points
end
function kb_affinity_spell_level(spell)
 local result=1
 for _,affinity in ipairs(kb_affinity_definition.spells[spell] or {}) do
  if kb_tome_learned("affinity_"..affinity.."_rank3") then result=3
  elseif result<2 and kb_tome_learned("affinity_"..affinity.."_rank2") then result=2 end
 end
 return result
end
function kb_affinity_sync_spells()
 for spell,_ in pairs(kb_affinity_definition.spells) do
  local raw=tonumber((Logic.hero_lu_var("kbt_spell_rank:"..spell)))
  if raw==nil then return false end
  local current=math.max(raw,tonumber((Game.GVNum("kbl_grant_"..spell))) or 0)
  local desired=kb_affinity_spell_level(spell)
  if current>0 and current<desired then
   local school=({[1]="order",[2]="dist",[3]="chaos"})[kb_tome_definition.spell_schools[spell]]
   if school and (tonumber((Logic.hero_lu_skill(school))) or 0)<desired then Logic.hero_lu_skill(school,desired) end
   Logic.hero_add_spell(spell,desired)
   Game.GVNum("kbl_grant_"..spell,desired)
  end
 end
 return true
end
function kb_affinity_buy(id)
 local node=kb_affinity_definition.by_id[id]
 if not node then return "invalid" end
 if kb_tome_learned(id) then return "owned" end
 if not Logic or not Logic.is_available() then return "locked" end
 if node.affinity~="" and (kb_affinity_points()[node.affinity] or 0)<node.requiredAffinity then return "locked" end
 local crystals=tonumber((Logic.hero_lu_item("crystals","count")))
 if crystals==nil or crystals<node.cost then return "locked" end
 -- All IDs and levels are validated against the installed native catalogue.
 -- Setters execute synchronously; the saved receipt also rejects command retries.
 Logic.hero_lu_item("crystals","count",crystals-node.cost)
 if tonumber((Logic.hero_lu_item("crystals","count")))~=crystals-node.cost then return "error" end
 for _,reward in ipairs(node.rewards) do
  if reward.kind=="scroll" then Logic.hero_add_spell(reward.id,0,reward.count)
  elseif reward.kind=="item" then Logic.hero_add_item(reward.id,reward.count)
  elseif reward.kind=="skill" then
   local current=tonumber((Logic.hero_lu_skill(reward.id))) or 0
   if current<reward.level then Logic.hero_lu_skill(reward.id,reward.level) end
  end
 end
 Game.GVNum(node.save_key,1)
 if kb_tome_v2_invalidate then kb_tome_v2_invalidate() end
 kb_affinity_sync_spells()
 return "bought"
end
local kba_previous_sync=kb_tome_sync_hero
function kb_tome_sync_hero()
 if kba_previous_sync()==false then return false end
 return kb_affinity_sync_spells()
end
local function kba_resource(resource,amount)
 local current=tonumber((Logic.hero_lu_item(resource,"count")))
 local maximum=tonumber((Logic.hero_lu_item(resource,"limit")))
 if current and maximum then Logic.hero_lu_item(resource,"count",math.min(maximum,current+amount)) end
end
if type(kb_tome_v2_round)=="function" then
 local kba_previous_round=kb_tome_v2_round
 function kb_tome_v2_round(round)
  kba_previous_round(round)
  local anchor=nil
  for actor=1,Attack.act_count()-1 do
   if Attack.get_caa(actor) and Attack.act_belligerent(actor)==1 and Attack.act_size(actor)>0 then anchor=actor;break end
  end
  if not anchor then return end
  if Attack.val_restore(anchor,"kba_round")==round then return end
  for actor=1,Attack.act_count()-1 do
   if Attack.get_caa(actor) and Attack.act_belligerent(actor)==1 then Attack.val_store(actor,"kba_round",round) end
  end
  if round>1 and kb_tome_learned("affinity_materium_balance") then kba_resource("mana",2);kba_resource("rage",2) end
  if round==2 and kb_tome_learned("affinity_astral_second_cast") then
   local current=tonumber((Logic.hero_lu_var("book_times"))) or 1
   Logic.hero_lu_var("book_times",current+1)
  end
 end
end
if type(on_knockout)=="function" then
 local kba_previous_knockout=on_knockout
 function on_knockout(koN,caa,wnm)
  if caa and Attack.get_caa(caa) and Attack.act_size(caa)<=0 and kb_tome_learned("affinity_shadow_harvest") and
      Attack.val_restore(caa,"kba_death")~=1 and not Attack.act_pawn(caa) then
   Attack.val_store(caa,"kba_death",1)
   kba_resource("mana",6)
  end
  return kba_previous_knockout(koN,caa,wnm)
 end
end

-- Existing native special-parameter and actor-turn interfaces.
function kb_tome_native_probability(status, base, actor)
    if base == nil then return nil end
    local ok, side = pcall(Attack.act_belligerent, actor)
    if not ok or side ~= 1 then return base end
    return math.min(100, base + kb_tome_bonus("status_chance", status))
end

function kb_tome_side_probability(status, base, side)
    if side ~= 1 then return base end
    return math.min(100, base + kb_tome_bonus("status_chance", status))
end

function kb_tome_summon_skill_bonus()
    local sum = 0
    for _, effect in ipairs(kb_tome_effects_active()) do
        if effect.kind == "summon_power" then
            for _, source in ipairs(effect.sources or {}) do
                if source == "ability" then sum = sum + effect.amount end
            end
        end
    end
    return sum
end

local kb_tome_remaining_sync = kb_tome_sync_hero
function kb_tome_sync_hero()
    if kb_tome_remaining_sync() == false then return false end
    local desired = 0
    for _, effect in ipairs(kb_tome_effects_active()) do
        if effect.kind == "unit_percent" and effect.stat == "leadership" then
            desired = desired - effect.amount
        end
    end
    local previous = tonumber((Game.GVNum("kbl_animal_lead_applied"))) or 0
    if previous ~= desired then
        local current = tonumber((Logic.hero_lu_item("sp_lead_tome_animals", "count")))
        if current == nil then return false end
        Logic.hero_lu_item("sp_lead_tome_animals", "count", current + desired - previous)
        if tonumber((Logic.hero_lu_item("sp_lead_tome_animals", "count"))) ~= current + desired - previous then return false end
        Game.GVNum("kbl_animal_lead_applied", desired)
    end
    return true
end

function kbtome_turn_kingthorn()
    kb_tome_unit_turn(0)
    return true
end

function kbtome_turn_thorn()
    kb_tome_unit_turn(0)
    return true
end

function kbtome_turn_thorn_warrior()
    kb_tome_unit_turn(0)
    return true
end

function kbtome_turn_ent()
    kb_tome_unit_turn(0)
    return true
end

function kbtome_turn_ent2()
    kb_tome_unit_turn(0)
    return true
end

function kbtome_turn_satyr()
    kb_tome_unit_turn(0)
    return true
end
