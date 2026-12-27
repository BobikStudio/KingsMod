--*********************************--
--Подсказка опыта умений Дракончика--
--*********************************--
function calc_pet_exp(expirience)
	local SkillK=1+tonumber(skill_power("traning"))/100
	local ClassK=tonumber(Game.Config("hero_"..Game.Config("heroclasses/"..tostring(math.max(0,Game.HSP_class())))..'/k_spirit_up'))
	local EnemyStrengthK=math.max(0.5,math.min(2,Game.FightParams()/(Logic.hero_lu_item("leadership","count")*5)))
	local HeroPetLevelK=math.min(3,tonumber(Logic.hero_lu_var("level"))/tonumber(Attack.get_custom_param("LV")))
	if SkillK==nil then SkillK=1 end
	if ClassK==nil then ClassK=1 end
	if EnemyStrengthK==nil then EnemyStrengthK=1 end
	if HeroPetLevelK==nil then HeroPetLevelK=1 end
	local DifficultyK=tonumber(text_dec(Game.Config('difficulty_k/petexp'),Game.HSP_difficulty()+1,'|')) or 1
	return expirience*SkillK*ClassK*EnemyStrengthK*HeroPetLevelK*DifficultyK
end
function calc_K()
	local K
	if first==0 then
		K=1
	else 
		local CurEnemyLeadership,CurAllyLeadership=0,0
		for c=0,Attack.cell_count()-1 do
			local i = Attack.cell_get(c)
			if Attack.act_enemy(i) then
				CurEnemyLeadership=CurEnemyLeadership+tonumber(Attack.act_leadership(i))*Attack.act_size(i)
			elseif Attack.act_ally(i) then
				CurAllyLeadership=CurAllyLeadership+tonumber(Attack.act_leadership(i))*Attack.act_size(i)
			end
		end
		K=math.min(CurEnemyLeadership/CurAllyLeadership,1)
	end
	return K
end

function gen_pet_exp_hint(data)
	local hint=""
	local base_exp=tonumber(Attack.get_custom_param("exp"))
	local LV=tonumber(Attack.get_custom_param("LV"))
	local Max_LV=tonumber(text_par_count(Game.Config('arenacommon/exptable')))+1
	if Game.LocIsArena() and LV<Max_LV then --В бою или нет, и может ли получать опыт
		local K=calc_K()
		local RewardSkill=1+Logic.hero_lu_item("sp_addexp_spirit","count")/100
		local Total_Exp=exp_round(calc_pet_exp(exp_round(base_exp*RewardSkill)*K))
		if Total_Exp<0 then Total_Exp=0 end
		if Total_Exp>0 then
			hint=hint.."<br><color=222,194,94><label=exp_simple_hint>: </color>"..tostring(Total_Exp)
		else
			hint=hint.."<br><color=222,194,94><label=exp_simple_hint>: </color>".."<label=exp_0_no_hint>"
		end
	else
		hint=hint.."<br><color=222,194,94><label=exp_base_hint>: </color>"..tostring(base_exp)
	end
	return hint
end
function gen_pet_exp_hint_attack(data)
	local hint=""
	local base_exp=tonumber(Attack.get_custom_param("exp"))
	local LV=tonumber(Attack.get_custom_param("LV"))
	local spirittable=Game.Config('arenacommon/exptable')
	local Max_LV=tonumber(text_par_count(spirittable))+1
	if Game.LocIsArena() and LV<Max_LV then --В бою или нет, может ли получать опыт
		local K=calc_K()
		local RewardSkill=1+Logic.hero_lu_item("sp_addexp_spirit","count")/100
		local RawExp=exp_round(base_exp*RewardSkill)*K
		local LimitKilledUnitExp=0
		if LV>1 then
			LimitKilledUnitExp=(tonumber(text_dec(spirittable,LV))-tonumber(text_dec(spirittable,LV-1)))*text_dec(Game.Config('difficulty_k/spexp'),Game.HSP_difficulty()+1,'|')/(LV/5+2)
		else
			LimitKilledUnitExp=tonumber(text_dec(spirittable,LV))*text_dec(Game.Config('difficulty_k/spexp'),Game.HSP_difficulty()+1,'|')/(LV/5+2)
		end
		local Total_Exp=calc_pet_exp(RawExp)
		local temp_exp_max_1=calc_pet_exp(RawExp + LimitKilledUnitExp)
		local temp_exp_max_2=calc_pet_exp(exp_round(base_exp*RewardSkill)*3)
		local Total_Exp_max=math.min(temp_exp_max_1,temp_exp_max_2)
		--local exp_to_lead=1/calc_pet_exp(tonumber(Game.Config('exp_from_lead_k')))
		--local exp_lead_max=(Total_Exp_max-Total_Exp)*exp_to_lead
		hint=hint.."<br><color=222,194,94><label=exp_range_hint>: </color>"..tostring(exp_round(Total_Exp)).."-"..tostring(exp_round(Total_Exp_max))
		--hint=hint.."<br><color=222,194,94><label=exp_to_lead_hint>: </color>"..tostring(exp_round(exp_to_lead))
		--hint=hint.."<br><color=222,194,94><label=exp_lead_max_hint>: </color>"..tostring(exp_round(exp_lead_max))
	else
		hint=hint.."<br><color=222,194,94><label=exp_base_hint>: </color>"..tostring(base_exp)
	end
	return hint
end
function exp_round(exp)
	if math.mod(exp*10,10)>=5 then return math.ceil(exp) end
	if math.mod(exp*10,10)<5 then return math.floor(exp) end
end
function calc_exp_attack(lead)
	local LV=tonumber(Attack.get_custom_param("LV"))
	local pettable=Game.Config('arenacommon/exptable')
	local Max_LV=tonumber(text_par_count(pettable))+1
	if LV<Max_LV then --может ли получать опыт
		local base_exp=tonumber(Attack.get_custom_param("exp"))
		local K=calc_K()
		local LevelDiffExp=0
		if LV>1 then
			LevelDiffExp=(tonumber(text_dec(pettable,LV))-tonumber(text_dec(pettable,LV-1)))*text_dec(Game.Config('difficulty_k/spexp'),Game.HSP_difficulty()+1,'|')
		else
			LevelDiffExp=tonumber(text_dec(pettable,LV))*text_dec(Game.Config('difficulty_k/spexp'),Game.HSP_difficulty()+1,'|')
		end
		local LimitKilledUnitExp=LevelDiffExp/(LV/5+2)
		local KilledUnitExp=math.min(LimitKilledUnitExp,lead*tonumber(Game.Config('exp_from_lead_k')))
		local RewardSkill=1+Logic.hero_lu_item("sp_addexp_spirit","count")/100
		local RawExp=math.min(exp_round(base_exp*RewardSkill)*3,exp_round(base_exp*RewardSkill)*K + KilledUnitExp)
		local Total_Exp=exp_round(calc_pet_exp(RawExp))
		exp_sum=exp_sum+Total_Exp
		if Total_Exp<0 then Total_Exp=0 end
		if Total_Exp>0 then 
			Attack.log(Attack.aseq_time(0),"exp_pet_log_1","name",blog_side_unit(0,0,1),"special",Total_Exp)
		else
			Attack.log(Attack.aseq_time(0),"exp_0_pet_log_1","name",blog_side_unit(0,0,1))
		end
		lead_kill=0
	end
end

function gen_sum_exp_fight()
	local text=""
	if exp_sum~=nil then 
		if exp_sum>0 then
			text=text.."<color=255,243,179><label=exp_gain_battle_hint></color>: <color=252,249,220>"..tostring(exp_round(exp_sum)).."</color>"
		else
			text=text.."<color=255,243,179><label=exp_0_no_gain_battle_hint></color>"
		end
	end
	return text
end
