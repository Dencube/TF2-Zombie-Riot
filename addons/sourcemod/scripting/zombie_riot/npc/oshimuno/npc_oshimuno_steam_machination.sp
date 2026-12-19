#pragma semicolon 1
#pragma newdecls required

static const char g_WhistleSounds[][] = 
{
	"misc/cp_harbor_blue_whistle.wav",
	"misc/cp_harbor_red_whistle.wav",
};

static const char g_ScreamSounds[][] = 
{
	"vo/mvm/norm/heavy_mvm_battlecry03.mp3",
	"vo/mvm/norm/heavy_mvm_battlecry05.mp3",
};

static const char g_DeathSounds[][] = 
{
	"vo/mvm/norm/heavy_mvm_paincrticialdeath01.mp3",
};

static const char g_HurtSounds[][] = 
{
	"vo/mvm/norm/heavy_mvm_painsharp01.mp3",
	"vo/mvm/norm/heavy_mvm_painsharp02.mp3",
	"vo/mvm/norm/heavy_mvm_painsharp03.mp3",
	"vo/mvm/norm/heavy_mvm_painsharp04.mp3",
	"vo/mvm/norm/heavy_mvm_painsharp05.mp3",
};

static const char g_IdleAlertedSounds[][] = 
{
	"vo/mvm/norm/heavy_mvm_standonthepoint01.mp3",
	"vo/mvm/norm/heavy_mvm_standonthepoint02.mp3",
	"vo/mvm/norm/heavy_mvm_standonthepoint03.mp3",
	"vo/mvm/norm/heavy_mvm_standonthepoint04.mp3",
};

static const char g_MeleeAttackSounds[][] = 
{
	"ui/item_robot_arm_drop.wav",
};

static const char g_MeleeHitSounds[][] = 
{
	"player/taunt_tank_drop.wav",
};

void OshimunoSteamMachinationOnMapStart()
{
	PrecacheSoundArray(g_WhistleSounds);
	PrecacheSoundArray(g_ScreamSounds);
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_HurtSounds);
	PrecacheSoundArray(g_IdleAlertedSounds);
	PrecacheSoundArray(g_MeleeHitSounds);
	PrecacheSoundArray(g_MeleeAttackSounds);
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Steam Machination");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_oshimuno_steam_machination");
	strcopy(data.Icon, sizeof(data.Icon), "heavy_steelfist");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Oshimuno;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	return OshimunoSteamMachination(vecPos, vecAng, team);
}

methodmap OshimunoSteamMachination < CClotBody
{
	public void PlayIdleSound()
	{
		if(this.m_flNextIdleSound > GetGameTime(this.index))
			return;
		
		EmitSoundToAll(g_IdleAlertedSounds[GetRandomInt(0, sizeof(g_IdleAlertedSounds) - 1)], this.index, SNDCHAN_VOICE, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
		this.m_flNextIdleSound = GetGameTime(this.index) + GetRandomFloat(12.0, 24.0);
	}
	public void PlayHurtSound()
	{
		EmitSoundToAll(g_HurtSounds[GetRandomInt(0, sizeof(g_HurtSounds) - 1)], this.index, SNDCHAN_VOICE, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
	}
	public void PlayDeathSound() 
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
	}
	public void PlayMeleeSound()
 	{
		EmitSoundToAll(g_MeleeAttackSounds[GetRandomInt(0, sizeof(g_MeleeAttackSounds) - 1)], this.index, SNDCHAN_AUTO, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME, _);
	}
	public void PlayMeleeHitSound()
	{
		EmitSoundToAll(g_MeleeHitSounds[GetRandomInt(0, sizeof(g_MeleeHitSounds) - 1)], this.index, SNDCHAN_AUTO, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME, _);	
	}
	public void PlayWhistleSound()
	{
		EmitSoundToAll(g_WhistleSounds[GetRandomInt(0, sizeof(g_WhistleSounds) - 1)], this.index, SNDCHAN_AUTO, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME, _);	
	}
	public void PlayScreamSound()
	{
		EmitSoundToAll(g_ScreamSounds[GetRandomInt(0, sizeof(g_ScreamSounds) - 1)], this.index, SNDCHAN_VOICE, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME, _);	
	}
	property float m_flTransformIn
	{
		public get()							{ return fl_NextChargeSpecialAttack[this.index]; }
		public set(float TempValueForProperty) 	{ fl_NextChargeSpecialAttack[this.index] = TempValueForProperty; }
	}
	property float m_flSteamRunCooldown
	{
		public get()							{ return fl_AbilityOrAttack[this.index][0]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][0] = TempValueForProperty; }
	}
	property float m_flSteamBurstCooldown
	{
		public get()							{ return fl_AbilityOrAttack[this.index][1]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][1] = TempValueForProperty; }
	}
	property float m_flSteamCloudCooldown
	{
		public get()							{ return fl_AbilityOrAttack[this.index][2]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][2] = TempValueForProperty; }
	}
	property float m_flSteamPhaseDuration
	{
		public get()							{ return fl_AbilityOrAttack[this.index][3]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][3] = TempValueForProperty; }
	}
	property float m_flSteamStatAdjust
	{
		public get()							{ return fl_AbilityOrAttack[this.index][4]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][4] = TempValueForProperty; }
	}
	public OshimunoSteamMachination(float vecPos[3], float vecAng[3], int ally)
	{
		OshimunoSteamMachination npc = view_as<OshimunoSteamMachination>(CClotBody(vecPos, vecAng, "models/player/heavy.mdl", "1.35", "5000", ally));
		float gameTime = GetGameTime(npc.index);
		i_NpcWeight[npc.index] = 7;
		npc.SetActivity("ACT_MP_RUN_MELEE");
		KillFeed_SetKillIcon(npc.index, "fists");
		
		npc.m_iBleedType = BLEEDTYPE_NORMAL;
		npc.m_iStepNoiseType = STEPSOUND_NORMAL;
		npc.m_iNpcStepVariation = STEPTYPE_NORMAL;
		

		func_NPCDeath[npc.index] = ClotDeath;
		func_NPCOnTakeDamage[npc.index] = OshimunoSteamMachinationOnTakeDamage;
		func_NPCThink[npc.index] = ClotThink;
		
		npc.m_flSpeed = 200.0;
		npc.m_flSteamRunCooldown = gameTime + 15.0; // TODO:change before release
		fl_TotalArmor[npc.index] = 0.1;
		npc.m_flSteamStatAdjust = 0.0; //for modifying stats while enraged
		// fl_BEAM_ChargeUpTime[npc.index] = gameTime + 50.0;

		SetEntityRenderMode(npc.index, RENDER_NONE); // override their model with the robot model
		npc.m_iWearable1 = npc.EquipItem("head", "models/bots/heavy/bot_heavy.mdl");
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
		
		npc.m_iWearable2 = npc.EquipItem("head", "models/player/items/all_class/xms_steamwhistle_heavy.mdl");

		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/pyro/robo_pyro_prancers_pride/robo_pyro_prancers_pride.mdl");

		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/heavy/sf14_heavy_robo_chest/sf14_heavy_robo_chest.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetVariantInt(2);
		AcceptEntityInput(npc.index, "SetBodyGroup");

		npc.StartPathing();
		return npc;
	}
}

static void ClotThink(int iNPC)
{
	OshimunoSteamMachination npc = view_as<OshimunoSteamMachination>(iNPC);

	float gameTime = GetGameTime(npc.index);
	if(npc.m_flNextDelayTime > gameTime)
		return;
	
	npc.m_flNextDelayTime = gameTime + DEFAULT_UPDATE_DELAY_FLOAT;
	npc.Update();

	if(npc.m_blPlayHurtAnimation)
	{
		npc.AddGesture("ACT_MP_GESTURE_FLINCH_CHEST", false);
		npc.PlayHurtSound();
		npc.m_blPlayHurtAnimation = false;
	}
	
	if(npc.m_flNextThinkTime > gameTime)
		return;
	
	npc.m_flNextThinkTime = gameTime + 0.1;

	int target = npc.m_iTarget;
	if(i_Target[npc.index] != -1 && !IsValidEnemy(npc.index, target))
		i_Target[npc.index] = -1;
	
	if(i_Target[npc.index] == -1 || npc.m_flGetClosestTargetTime < gameTime)
	{
		target = GetClosestTarget(npc.index);
		npc.m_iTarget = target;
		npc.m_flGetClosestTargetTime = gameTime + GetRandomRetargetTime();
	}
	
	if(target > 0)
	{
		float vecTarget[3]; WorldSpaceCenter(target, vecTarget);
		float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
		float distance = GetVectorDistance(vecTarget, VecSelfNpc, true);	
		
		if(distance < npc.GetLeadRadius())
		{
			float vPredictedPos[3]; PredictSubjectPosition(npc, target,_,_, vPredictedPos);
			npc.SetGoalVector(vPredictedPos);
		}
		else 
		{
			npc.SetGoalEntity(target);
		}
		OshimunoSteamMachinationSelfDefense(npc, distance, vecTarget, gameTime); 
	}
	if(OshimunoSteamMachinationTransform(npc))
		return;
	
	if(npc.Anger)
	{
		float TimeLeft2 = npc.m_flSteamPhaseDuration - gameTime;
		CPrintToChatAll("ANGER TIMELEFT:%f ", TimeLeft2); //TODO:temp remove later
		float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
		if(npc.m_flSteamBurstCooldown < gameTime)
		{
			float legsPos[3];
			legsPos[0] = VecSelfNpc[0];
			legsPos[1] = VecSelfNpc[1];
			legsPos[2] = VecSelfNpc[2] - 30.0;
			spawnRing_Vectors(legsPos, 170.0, 0.0, 0.0, 15.0, "materials/sprites/laserbeam.vmt", 190, 175, 175, 175, 1, 0.5, 6.0, 0.1, 1, 640.0);
			npc.m_flSteamBurstCooldown = gameTime + 1.5;
		}
		if(npc.m_flSteamPhaseDuration < gameTime) //end steam phase
		{
			npc.m_flSteamPhaseDuration = 0.0;
			npc.m_flSteamStatAdjust = 0.0;
			npc.m_flSpeed = 200.0;
			fl_TotalArmor[npc.index] = 0.1;
			npc.m_flSteamRunCooldown = gameTime + 50.0;
			npc.Anger = false;
			if(IsValidEntity(npc.m_iWearable9))
				RemoveEntity(npc.m_iWearable9);
		}
	}
	if(!npc.Anger)
	{
		float TimeLeft1 = npc.m_flSteamRunCooldown - gameTime;
		CPrintToChatAll("NORMAL TIMELEFT:%f ", TimeLeft1); //TODO:temp remove later
		if(npc.m_flSteamRunCooldown < gameTime) //ENRAGE!
		{
			npc.StopPathing();
			npc.PlayScreamSound();

			float flPos[3], flAng[3];
			npc.GetAttachment("head", flPos, flAng);
			npc.m_iWearable9 = ParticleEffectAt_Parent(flPos, "smoke_campfire", npc.index, "head", {0.0,0.0,-10.0});

			ApplyStatusEffect(npc.index, npc.index, "Clear Head", 5.0);	
			ApplyStatusEffect(npc.index, npc.index, "Solid Stance", 5.0);	
			ApplyStatusEffect(npc.index, npc.index, "Fluid Movement", 5.0);

			npc.AddActivityViaSequence("taunt_mourning_mercs_heavy");
			npc.SetPlaybackRate(0.8);
			npc.SetCycle(0.05);
			
			npc.m_flAttackHappens = 0.0;
			npc.Anger = true;
			npc.m_bisWalking = false;
			npc.m_iChanged_WalkCycle = 0;
			npc.m_flSteamRunCooldown = gameTime + FAR_FUTURE;
			npc.m_flTransformIn = gameTime + 2.5;
		}
	}
	npc.PlayIdleSound();
}

void OshimunoSteamMachinationSelfDefense(OshimunoSteamMachination npc, float distance, float vecTarget[3], float gameTime)
{
	if(npc.m_flAttackHappens)
	{
		if(npc.m_flAttackHappens < gameTime)
		{
			npc.m_flAttackHappens = 0.0;

			Handle swingTrace;
			npc.FaceTowards(vecTarget, 15000.0);
			if(npc.DoSwingTrace(swingTrace, npc.m_iTarget, _, _, _, _))
			{
				int target = TR_GetEntityIndex(swingTrace);
				if(target > 0)
				{
					float damage;
					if(npc.m_flSteamStatAdjust)
					{
						damage = 270.0;
					}
					else
					{
						damage = 150.0;
					}
					npc.PlayMeleeHitSound();
					SDKHooks_TakeDamage(target, npc.index, npc.index, damage, DMG_CLUB);
				}
			}
			delete swingTrace;
		}
	}

	if(distance < (NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED) && npc.m_flNextMeleeAttack < gameTime)
	{
		int target = Can_I_See_Enemy(npc.index, npc.m_iTarget);
		if(IsValidEnemy(npc.index, target, false, true))
		{
			npc.m_iTarget = target;

			npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE",_,_,_, 0.85);
			npc.PlayMeleeSound();
			if(npc.m_flSteamStatAdjust)
			{
				npc.m_flAttackHappens = gameTime + 0.1;
				npc.m_flNextMeleeAttack = gameTime + 0.6;
			}
			else
			{
				npc.m_flAttackHappens = gameTime + 0.25;
				npc.m_flNextMeleeAttack = gameTime + 1.5;
			}
		}
	}
}

bool OshimunoSteamMachinationTransform(OshimunoSteamMachination npc)
{
	if(!npc.m_flTransformIn)
		return false;
	
	float gameTime = GetGameTime(npc.index);

	if(npc.m_flTransformIn < gameTime)
	{
		fl_TotalArmor[npc.index] = 2.0;
		npc.m_flSpeed = 400.0;
		npc.m_bisWalking = true;
		npc.StartPathing();
		npc.SetActivity("ACT_MP_RUN_MELEE");
		npc.m_flTransformIn = 0.0;
		npc.m_flSteamStatAdjust = 1.0;
		npc.m_flSteamPhaseDuration = gameTime + 25.0;
		return false;
	}
	if(npc.m_flTransformIn < gameTime + 1.5)
	{
		if(npc.m_iChanged_WalkCycle == 0)
		{
			npc.SetPlaybackRate(1.35);
			npc.m_iChanged_WalkCycle = 1;
		}
		return true;
	}
	if(npc.m_flTransformIn < gameTime + 0.5)
	{
		if(npc.m_iChanged_WalkCycle == 1)
		{
			npc.PlayWhistleSound();
			npc.m_iChanged_WalkCycle = 2;
		}
		return true;
	} 
	return true;
}
static Action OshimunoSteamMachinationOnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{	
	OshimunoSteamMachination npc = view_as<OshimunoSteamMachination>(victim);
	if(!npc.Anger)
	{
		//fl_BEAM_ChargeUpTime[npc.index] = fl_BEAM_ChargeUpTime[npc.index] - 1.0;
		npc.m_flSteamRunCooldown = npc.m_flSteamRunCooldown - 1.0;
	}

	return Plugin_Changed;
}
static void ClotDeath(int entity)
{
	OshimunoSteamMachination npc = view_as<OshimunoSteamMachination>(entity);

	if(!npc.m_bGib)
		npc.PlayDeathSound();
	
	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);
	
	if(IsValidEntity(npc.m_iWearable2))
		RemoveEntity(npc.m_iWearable2);
	
	if(IsValidEntity(npc.m_iWearable3))
		RemoveEntity(npc.m_iWearable3);
	
	if(IsValidEntity(npc.m_iWearable4))
		RemoveEntity(npc.m_iWearable4);
	
	if(IsValidEntity(npc.m_iWearable9))
		RemoveEntity(npc.m_iWearable9);
}