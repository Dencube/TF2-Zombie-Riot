#pragma semicolon 1
#pragma newdecls required

static int NPCID;

static const char g_DeathSounds[][] =
{
	"vo/medic_paincrticialdeath01.mp3",
	"vo/medic_paincrticialdeath02.mp3",
	"vo/medic_paincrticialdeath03.mp3"
};

static const char g_IdleAlertedSounds[][] =
{
	"vo/medic_battlecry01.mp3",
	"vo/medic_battlecry02.mp3",
	"vo/medic_battlecry03.mp3",
	"vo/medic_battlecry04.mp3",
};

static const char g_HurtSounds[][] =
{
	"vo/medic_painsharp01.mp3",
	"vo/medic_painsharp02.mp3",
	"vo/medic_painsharp03.mp3",
	"vo/medic_painsharp04.mp3"
};

static const char g_MeleeHitSounds[][] =
{
	"weapons/fist_hit_world1.wav",
	"weapons/fist_hit_world2.wav",
};

static const char g_MeleeAttackSounds[][] =
{
	"weapons/boxing_gloves_swing1.wav",
	"weapons/boxing_gloves_swing2.wav",
	"weapons/boxing_gloves_swing4.wav"
};
static const char g_TeleportSound[][] = 
{
	"weapons/rescue_ranger_teleport_receive_01.wav",
	"weapons/rescue_ranger_teleport_receive_02.wav",
};

#define POPSTAR_MAX_TELEPORT 10

void OshimunoPopstarOnMapStart()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_HurtSounds);
	PrecacheSoundArray(g_IdleAlertedSounds);
	PrecacheSoundArray(g_MeleeHitSounds);
	PrecacheSoundArray(g_MeleeAttackSounds);
	PrecacheSoundArray(g_TeleportSound);
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Popstar");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_oshimuno_popstar");
	strcopy(data.Icon, sizeof(data.Icon), "medic_uber");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Dancer;
	data.Func = ClotSummon;
	NPCID = NPC_Add(data);
}

int OshimunoPopstar_ID()
{
	return NPCID;
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team, const char[] data)
{
	return OshimunoPopstar(vecPos, vecAng, team, data);
}

methodmap OshimunoPopstar < CClotBody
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
	public void PlayTeleportSound() 
	{
		EmitSoundToAll(g_TeleportSound[GetRandomInt(0, sizeof(g_TeleportSound) - 1)], this.index, SNDCHAN_STATIC, RAIDBOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
	}
	property float m_flTauntLoop
	{
		public get()							{ return fl_AbilityOrAttack[this.index][0]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][0] = TempValueForProperty; }
	}
	property float m_flDanceDuration
	{
		public get()							{ return fl_AbilityOrAttack[this.index][1]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][1] = TempValueForProperty; }
	}
	property float m_flSpawnFrequency
	{
		public get()							{ return fl_AbilityOrAttack[this.index][2]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][2] = TempValueForProperty; }
	}
	property float m_flTeleportRandomly
	{
		public get()							{ return fl_AbilityOrAttack[this.index][3]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][3] = TempValueForProperty; }
	}
	public OshimunoPopstar(float vecPos[3], float vecAng[3], int ally, const char[] data)
	{
		OshimunoPopstar npc = view_as<OshimunoPopstar>(CClotBody(vecPos, vecAng, "models/player/medic.mdl", "1.35", "5000", ally));
		float gameTime = GetGameTime(npc.index);

		i_NpcWeight[npc.index] = 3;
		npc.SetActivity("ACT_MP_RUN_MELEE_ALLCLASS");
		KillFeed_SetKillIcon(npc.index, "saxxy");
		
		npc.m_iBleedType = BLEEDTYPE_NORMAL;
		npc.m_iStepNoiseType = STEPSOUND_NORMAL;
		npc.m_iNpcStepVariation = STEPTYPE_NORMAL;
		

		func_NPCDeath[npc.index] = ClotDeath;
		func_NPCOnTakeDamage[npc.index] = PopstarOnTakeDamage;
		func_NPCThink[npc.index] = ClotThink;
		
		npc.m_flSpeed = 280.0;
		npc.m_flTauntLoop = 0.0;
		npc.g_TimesSummoned = 0;
		NPCTalkMessage(npc.index, "Looks like we got a brand new set of fans. Boys, give em one hell of a dance battle!"); 
		
		npc.m_iWearable1 = npc.EquipItem("head", "models/weapons/c_models/c_saxxy/c_saxxy.mdl");

		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/all_class/jul13_macho_mann_glasses/jul13_macho_mann_glasses_medic.mdl");

		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/all_class/jogon/jogon_medic.mdl");
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);

		float flPos[3], flAng[3];

		npc.GetAttachment("eyes", flPos, flAng);
		npc.m_iWearable9 = ParticleEffectAt_Parent(flPos, "unusual_icrown_plasma_blue", npc.index, "eyes", {0.0,0.0,0.0}); // using wearable9 for unusuals

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetVariantInt(1);
		AcceptEntityInput(npc.index, "SetBodyGroup");

		npc.StartPathing();
		return npc;
	}
}

static void NPCTalkMessage(int iNPC, const char[] message)
{
	PrintNPCMessageWithPrefixes(iNPC, "turquoise", message);
}

static void ClotThink(int iNPC)
{
	OshimunoPopstar npc = view_as<OshimunoPopstar>(iNPC);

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

	if(OshimunoPopstarDancing(npc))
		return;
	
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
		OshimunoPopstarSelfDefense(npc, distance, vecTarget, gameTime); 
	}
	
	npc.PlayIdleSound();
}

void OshimunoPopstarSelfDefense(OshimunoPopstar npc, float distance, float vecTarget[3], float gameTime)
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
				float maxhealth = float(SDKCall_GetMaxHealth(target));
				if(target > 0)
				{
					float damage = 100.0 + maxhealth*0.03;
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

			npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE_ALLCLASS",_,_,_, 0.85);
			npc.PlayMeleeSound();

			npc.m_flAttackHappens = gameTime + 0.25;
			npc.m_flNextMeleeAttack = gameTime + 1.5;
		}
	}
}

static Action PopstarOnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	OshimunoPopstar npc = view_as<OshimunoPopstar>(victim);
	float gameTime = GetGameTime(npc.index);
	if(attacker <= 0)
		return Plugin_Continue;

	if((i_HexCustomDamageTypes[victim] & ZR_DAMAGE_DO_NOT_APPLY_BURN_OR_BLEED))
	{
		damage *= 0.33;
		return Plugin_Changed;
	}
	if(npc.g_TimesSummoned < 60)
	{
		int nextLoss = ReturnEntityMaxHealth(npc.index) * (70 - npc.g_TimesSummoned) / 100;
		if(GetEntProp(npc.index, Prop_Data, "m_iHealth") < nextLoss)
		{
			npc.g_TimesSummoned = npc.g_TimesSummoned + 30;
			npc.m_flDanceDuration = gameTime + 6.0;
			npc.m_flTauntLoop = gameTime + 3.0;
			npc.m_bisWalking = false;
			npc.AddActivityViaSequence("taunt_surgeons_squeezebox");
			npc.SetPlaybackRate(0.7);
			npc.SetCycle(0.01);
			npc.StopPathing();
			if(!npc.Anger)
			{
				npc.Anger = true;
				fl_TotalArmor[npc.index] = 0.1;
			}
			NPCTalkMessage(npc.index, "Let's give our brand new guests a show!");
		}
	}
	return Plugin_Changed;
}
bool OshimunoPopstarDancing(OshimunoPopstar npc)
{
	float gameTime = GetGameTime(npc.index);

	if(!npc.m_flDanceDuration)
		return false;

	if(!npc.m_flTauntLoop)
		return false;
	
	if(npc.m_flDanceDuration < gameTime)
	{			
		b_CannotBeHeadshot[npc.index] = false;
		b_CannotBeBackstabbed[npc.index] = false;
		b_NpcIsInvulnerable[npc.index] = false; //Special huds for invul targets
		fl_TotalArmor[npc.index] = 1.0;
		npc.Anger = false;
		npc.m_bisWalking = true;
		npc.StartPathing();
		npc.m_flDanceDuration = 0.0;
		npc.m_flTauntLoop = 0.0;
		npc.AddActivityViaSequence("taunt_surgeons_squeezebox_outro");
		npc.SetPlaybackRate(1.0);
		npc.SetCycle(0.01);
		return false;
		
	}
	if(npc.m_flDanceDuration < gameTime + 5.0)
	{
		return true;
	}

	if(npc.m_flTauntLoop < gameTime) // loops the taunt if dancing
	{
		npc.m_bisWalking = false;
		npc.AddActivityViaSequence("taunt_surgeons_squeezebox");
		npc.SetPlaybackRate(0.7);
		npc.SetCycle(0.01);

		npc.AddActivityViaSequence("taunt_surgeons_squeezebox_outro");
		npc.SetPlaybackRate(1.0);
		npc.SetCycle(0.01);
			
		npc.m_flTauntLoop = gameTime + 3.0;
		return true;
	}
}
/*
void OshimunoPopstarTeleportAllies(OshimunoPopstar npc)
{
	ArrayList npcList = new ArrayList();
	float gameTime = GetGameTime(npc.index);
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int entity = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(entity != INVALID_ENT_REFERENCE && entity != npc.index && GetTeam(entity) == GetTeam(npc.index) && IsEntityAlive(entity) && !i_NpcIsABuilding[entity])
		{
			npcList.Push(entity);
			if(npcList.Length >= POPSTAR_MAX_TELEPORT)
			{
				break;
			}
		}
	}
	for(int i = 0; i < npcList.Length; i++)
	{
		int npcTarget = npcList.Get(i);
		static float hullcheckmins[3];
		static float hullcheckmaxs[3];
		hullcheckmins = view_as<float>( { -30.0, -30.0, 0.0 } );
		hullcheckmaxs = view_as<float>( { 30.0, 30.0, 120.0 } );
		float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
		float PosRand[3]; PosRand = VecSelfNpc;
		PosRand[0] += GetRandomFloat(-50.0, 50.0);
		PosRand[1] -= GetRandomFloat(-50.0, 50.0);
		bool Succeed = Npc_Teleport_Safe(npcTarget, PosRand, hullcheckmins, hullcheckmaxs, true);
		if(!Succeed)
		{
			Npc_Teleport_Safe(npcTarget, VecSelfNpc, hullcheckmins, hullcheckmaxs, true);
			ParticleEffectAt(VecSelfNpc, "teleported_blue", 0.5);
		}
		else
		{
			ParticleEffectAt(PosRand, "teleported_blue", 0.5);
		}
	}
	delete npcList;
}
*/
stock void OshimunoPopstarSpawnEnemy(int popstar, char[] plugin_name, int health = 0, int count, bool is_a_boss = false)
{
	Enemy enemy;
	enemy.Index = NPC_GetByPlugin(plugin_name);
	if(health != 0)
	{
		enemy.Health = health;
	}
	enemy.Is_Boss = view_as<int>(is_a_boss);
	enemy.Is_Immune_To_Nuke = true;
	enemy.ExtraMeleeRes = 1.0;
	enemy.ExtraRangedRes = 1.0;
	enemy.ExtraSpeed = 1.0;
	enemy.ExtraDamage = 1.0;
	enemy.ExtraSize = 1.0;
	enemy.Team = GetTeam(popstar);

	if(!Waves_InFreeplay())
	{
		for(int i; i<count; i++)
		{
			Waves_AddNextEnemy(enemy);
		}
	}
	else
	{
		int postWaves = CurrentRound[Rounds_Default] - Waves_GetMaxRound();
		Freeplay_AddEnemy(postWaves, enemy, count, true);
		if(count > 0)
		{
			for(int a; a < count; a++)
			{
				Waves_AddNextEnemy(enemy);
			}
		}
	}

	Zombies_Currently_Still_Ongoing += count;
}

static void ClotDeath(int entity, ArrayList list)
{
	OshimunoPopstar npc = view_as<OshimunoPopstar>(entity);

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