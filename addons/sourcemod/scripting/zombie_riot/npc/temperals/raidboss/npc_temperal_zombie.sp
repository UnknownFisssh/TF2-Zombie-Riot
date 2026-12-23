#pragma semicolon 1
#pragma newdecls required

static bool b_ZombieNoWaveScaleDmg = false;

#define TEMPZOMBSTATE_NORMAL 0
#define TEMPZOMBSTATE_XENO (1 << 1)
#define TEMPZOMBSTATE_SPECTRAL (1 << 2)

public void TemperalZombie_OnMapStart_NPC()
{
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Temperal Zombie");//Devil himself.
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_temperal_zombie");
	strcopy(data.Icon, sizeof(data.Icon), "norm_headcrab_zombie");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Hidden;
	data.Func = ClotSummon;
	data.Precache = ClotPrecache;
	NPC_Add(data);
}

static void ClotPrecache()
{
	//PrecacheSound("mvm/mvm_tele_activate.wav");
	//PrecacheSoundArray("")
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team, const char[] data)
{
	return TemperalZombie(vecPos, vecAng, team, data);
}
methodmap TemperalZombie < CClotBody
{
	property bool b_Lifelossed
	{
		public get()							{ return b_XenoInfectedSpecialHurt[this.index]; }
		public set(bool TempValueForProperty) 	{ b_XenoInfectedSpecialHurt[this.index] = TempValueForProperty; }
	}
	property bool b_LastManTrigger
	{
		public get()							{ return b_AttackHappenswillhappen[this.index]; }
		public set(bool TempValueForProperty) 	{ b_AttackHappenswillhappen[this.index] = TempValueForProperty; }
	}
	property int i_StatePhase
	{
		public get()							{ return i_TimesSummoned[this.index]; }
		public set(int TempValueForProperty) 	{ i_TimesSummoned[this.index] = TempValueForProperty; }
	}
	property int iXenoHits
	{
		public get()							{ return i_AttacksTillMegahit[this.index]; }
		public set(int TempValueForProperty) 	{ i_AttacksTillMegahit[this.index] = TempValueForProperty; }
	}
	property float fl_StateDuration
	{
		public get()							{ return fl_NextRangedBarrage_Singular[this.index]; }
		public set(float TempValueForProperty) 	{ fl_NextRangedBarrage_Singular[this.index] = TempValueForProperty; }
	}
	property float fl_StateBuildUp
	{
		public get()							{ return fl_NextRangedBarrage_Spam[this.index]; }
		public set(float TempValueForProperty) 	{ fl_NextRangedBarrage_Spam[this.index] = TempValueForProperty; }
	}
	property float m_flTimerInternalSelf
	{
		public get()							{ return fl_AbilityOrAttack[this.index][1]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][1] = TempValueForProperty; }
	}
	public TemperalZombie(float vecPos[3], float vecAng[3], int ally, const char[] data)
	{
		bool clone = StrContains(data, "clone") != -1;
		TemperalZombie npc = view_as<TemperalZombie>(CClotBody(vecPos, vecAng, "models/zombie/classic.mdl", clone ? "1.05" : "1.35", "30000", ally, false, true, true, true));
		
		i_NpcWeight[npc.index] = 5;

		FormatEx(c_HeadPlaceAttachmentGibName[npc.index], sizeof(c_HeadPlaceAttachmentGibName[]), "head");
		
		npc.m_bFUCKYOU = clone ? true : false;
		npc.m_bFUCKYOU_move_anim = clone ? true : false;
		npc.fl_StateDuration = 0.0;
		npc.fl_StateBuildUp = 0.0;
		npc.i_StatePhase = 0;
		npc.iXenoHits = 0;
		npc.b_Lifelossed = false;

		b_ZombieNoWaveScaleDmg = false;

		if(GetTeam(npc.index) != TFTeam_Red)
		{
			if(!clone)
			{
				RaidBossStatus Raid;
				if(StrContains(data, "NoWaveScaling", true) != -1)
				{
					b_ZombieNoWaveScaleDmg = true;
					Raid.ignore_scaling = true;
				}
				else
				{
					if(StrContains(data, "MaxScale", true) != -1)
					{
						Raid.maxscale = true;
					}
					if(StrContains(data, "NoMaxPlayerCap", true) != -1)
					{
						Raid.nomaxplayercap = true;
					}
				}
				bool notime = (StrContains(data, "worthless") != -1 || StrContains(data, "easymode") != -1);
				
				Raid.israid = true; //If raid true, If superboss false
				Raid.allow_builings = true;
				Raid.RaidTime = notime ? FAR_FUTURE : 200.0;
				m_flTimerInternalSelf = GetGameTime() + 210.0;
				//If you want to check if there is already a raid, and want to add args for that !Raid.Setup(true, npc);
				//viceversa
				if(Raid.Setup(Raid.Check() ? false : true, npc, data))//We are the raid!, if not use else or Check()
				{
					//add additional things
					//npc.m_iWearable1 = TF2_CreateGlow_White("models/player/spy.mdl", npc.index, 1.35);
					//if(IsValidEntity(npc.m_iWearable1))
					//{
					//	SetEntProp(npc.m_iWearable1, Prop_Send, "m_bGlowEnabled", false);
					//	SetEntityRenderMode(npc.m_iWearable1, RENDER_ENVIRONMENTAL);
					//	//Cannot be used on the actual npc. Reason is, for whatever reason fire removes it.
					//	Start_TE_Body_Effect(npc.m_iWearable1, "utaunt_storm_parent_o");
					//	npc.Anger = true;
					//}
					//else
					//{
					//	//Even tho i don't wanna force it on him, no choice if it fails to spawn.
					//	//even then fire exists and removes this entirely.. HELP
					//	Start_TE_Body_Effect(npc.index, "utaunt_storm_parent_o");
					//}
					npc.ArmorSet(1.1);
					//Raid.PlayMusic("#", "", "", time);
				}
				else
				{
					//uh, who is the funny person who did multiple spawns..?
				}
				//Normal npcs, if there is a raid going on and they managed to get spawned
				//if(Raid.Check())//if there is a raid going lets this arg instead
				//{
				//	the stuff
				//}
			}
		}

		//int iActivity = npc.LookupActivity("ACT_MP_RUN_MELEE");//if i use the bvb one
		int iActivity = npc.LookupActivity("ACT_WALK");//ACT_WALK_ON_FIRE
		if(iActivity > 0) npc.StartActivity(iActivity);

		npc.m_iBleedType = BLEEDTYPE_NORMAL;
		npc.m_iStepNoiseType = STEPSOUND_GIANT;	
		npc.m_iNpcStepVariation = STEPTYPE_NORMAL;

		npc.m_flNextMeleeAttack = 0.0;

		func_NPCDeath[npc.index] = TemperalZombie_NPCDeath;
		func_NPCThink[npc.index] = TemperalZombie_ClotThink;
		func_NPCOnTakeDamage[npc.index] = TemperalZombie_OnTakeDamage;

		npc.m_flSpeed = 300.0;

		npc.m_bDissapearOnDeath = true;
	}
	public void PhaseChanger()
	{
		switch(this.i_StatePhase)
		{
			case TEMPZOMBSTATE_XENO:
			{
				RequestFrame(Zombie_Xeno_Color_Change, EntIndexToEntRef(entity));
			}
			case TEMPZOMBSTATE_SPECTRAL:
			{
				
			}
			default:
			{
				
			}
		}
	}
}

static void Zombie_Xeno_Color_Change(int id)
{
	int entity = EntRefToEntIndex(id);

	if(entity < MaxClients || !IsValidEntity(entity) || b_NpcHasDied[entity])
		return;
	
	int colorithas[3] = {255, 255, 255};
	int filter, correct_value = 0;
	GetEntityRenderColor(Animator, colorithas[0], colorithas[1], colorithas[2], filter);

	int maxcolor[3] = {50, 185, 50};

	for(int i = 0; i < sizeof(colorithas); i++)
	{
		colorithas[i] -= 15;

		if(colorithas[i] <= maxcolor[i])
		{
			colorithas[i] = maxcolor[i];
			correct_value++;
		}
	}

	SetColorOfEntity(Animator, colorithas[0], colorithas[1], colorithas[2]);

	if(correct_value != 3)
		RequestFrame(Zombie_Xeno_Animator_Color_Change, id);
}

static void TemperalZombie_NPCDeath(int entity)
{
	TemperalZombie npc = view_as<TemperalZombie>(entity);
	//Every plugin doesn't care if someone else is the main raid. Why?
	if(IsNpcCurrentListedRaid(entity))
	RaidBossActive = INVALID_ENT_REFERENCE;

	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);
}
static void MimicLastStandWithoutBuffs()
{
	if(LastMann)//Already is in lastman? well uh gl lol
		return;
	
	LastMann = true;
	for(int client=1; client <= MaxClients; client++)
	{
		if(!IsClientInGame(client))
			continue;

		if(!IsPlayerAlive(client))
			continue;

		if(GetClientTeam(client) != 2 || TeutonType[client] != TEUTON_NONE || Died[client])
			continue;

		dieingstate[client] = 0;
		Store_ApplyAttribs(client);
		SDKCall_SetSpeed(client);

		int entity, i;
		while(TF2U_GetWearable(client, entity, i))
		{
			if(i_WeaponVMTExtraSetting[entity] != -1)
				continue;

			SetEntityRenderMode(entity, RENDER_NORMAL);
			SetEntityRenderColor(entity, 255, 255, 255, 255);
		}
		SetEntityRenderMode(client, RENDER_NORMAL);
		SetEntityRenderColor(client, 255, 255, 255, 255);
		SetEntityCollisionGroup(client, 5);
	}
}
static void TemperalZombie_ClotThink(int iNPC)
{
	TemperalZombie npc = view_as<TemperalZombie>(iNPC);

	float gameTime = GetGameTime(npc.index);
	float gt = GetGameTime();

	bool clone = npc.m_bFUCKYOU;
	if(!clone)
	{
		//Don't allow the ally version to fuck over the round, someone will make them red for sure..
		if(GetTeam(npc.index) != TFTeam_Red)
		{
			int mainraid = EntRefToEntIndex(RaidBossActive);
			
			if(IsNpcCurrentListedRaid(entity))
			{
				//????????????? i dont get this, is it the NPCS GetGameTime or not
				//Every plugin does this yet whenever its if(raidmodetime < GetGameTime(npc.index)) the normal
				//Just to be save im just gonna do GetGameTime(npc.index) on this still.
				bool triggerit = (RaidModeTime != FAR_FUTURE) ? (RaidModeTime < gameTime) : (m_flTimerInternalSelf < gt);
				if(triggerit && !npc.b_LastManTrigger)
				{
					npc.b_LastManTrigger = true;
					npc.fl_StateDuration = FAR_FUTURE;
					MimicLastStandWithoutBuffs();
					npc.ArmorSet((RaidModeTime == FAR_FUTURE) ? 0.35 : 0.1);
					npc.i_StatePhase = (TEMPZOMBSTATE_XENO|TEMPZOMBSTATE_SPECTRAL);
					int hp = RoundFloat(ReturnEntityMaxHealth(npc.index)*0.75);
					Temperals_Spawner(npc, hp, 10, "Defense-Mode", "npc_buster_man", 1.25, 1.25, 0.5, 0.85);
					Temperals_Spawner(npc, hp, 10, "clone", "npc_temperal_zombie", 1.25, 1.25, 0.5, 0.85);
					Temperals_Spawner(npc, hp, 10, "", "npc_xenomalf_robot", 1.25, 1.25, 0.5, 0.85);				//ForcePlayerLoss();
				}
				//RaidBossActive = INVALID_ENT_REFERENCE;
				
				//func_NPCThink[npc.index] = INVALID_FUNCTION;
			}
			else
			{
				if(!IsValidEntity(EntRefToEntIndex(RaidBossActive)))
					RaidBossActive = EntIndexToEntRef(npc.index);
			}
			
		}
		if(npc.fl_StateDuration)
		{
			if(npc.fl_StateDuration != FAR_FUTURE)
			{
				if(npc.fl_StateDuration < gameTime)
				{
					npc.fl_StateDuration = 0.0;
					npc.fl_StateBuildUp = 0.0;
				}
			}
		}
	}

	npc.m_flNextDelayTime = gameTime + DEFAULT_UPDATE_DELAY_FLOAT;
	
	npc.Update();

	if(npc.m_blPlayHurtAnimation)
	{
		npc.m_blPlayHurtAnimation = false;
		npc.AddGesture("ACT_GESTURE_FLINCH_HEAD", false);
		npc.PlayHurtSound();
	}

	if(npc.m_flNextThinkTime > gameTime)
		return;

	if(!clone)
	{
		if(!npc.fl_StateDuration && npc.fl_StateBuildUp != -1.0)
		{
			npc.fl_StateBuildUp += 55.0;
			if(npc.fl_StateBuildUp >= 3000.0)
			{
				npc.ArmorSet(0.2);
				npc.PhaseChanger();
				npc.fl_StateBuildUp = -1.0;
			}
		}
	}

	if(npc.m_flGetClosestTargetTime < gameTime)
	{
		npc.m_iTarget = GetClosestTarget(npc.index);
		npc.m_flGetClosestTargetTime = gameTime + GetRandomRetargetTime();
		npc.StartPathing();
	}
	
	int closest = npc.m_iTarget;
	
	if(IsValidEnemy(npc.index, closest))
	{
		float vecTarget[3]; WorldSpaceCenter(closest, vecTarget);
			
		float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
		float flDistanceToTarget = GetVectorDistance(vecTarget, VecSelfNpc, true);

		//Predict their pos.
		if(flDistanceToTarget < npc.GetLeadRadius())
		{
			float vPredictedPos[3]; PredictSubjectPosition(npc, closest, _, _, vPredictedPos);
			npc.SetGoalVector(vPredictedPos);
		}
		else
		{
			npc.SetGoalEntity(closest);
		}

		//I would've used this, but, i don't wanna modify zr's stuff so workaround it is.
		//gameTime = GetGameTime(npc.index, 3); //3 == attack rate buffs
		TemperalZombie_SelfDefense_Melee(npc, gameTime, npc.m_iTarget, flDistanceToTarget);
	}
	else
	{
		npc.m_flGetClosestTargetTime = 0.0;
		npc.m_iTarget = GetClosestTarget(npc.index);
	}
}

static Action TemperalZombie_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	//Valid attackers only.
	if(attacker < 1)
		return Plugin_Continue;

	TemperalZombie npc = view_as<TemperalZombie>(victim);
	if(!npc.m_bFUCKYOU)//CLONES
	{
	}
}

static void TemperalZombie_SelfDefense_Melee(TheTemperalGambler npc, float gameTime, int target, float flDistanceToTarget)
{
	if(npc.m_flNextMeleeAttack > gameTime)
	{
		return;
	}
	
	if(flDistanceToTarget < (NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED * 1.25))
	{
		int Enemy_I_See;
		Enemy_I_See = Can_I_See_Enemy(npc.index, target);

		if(IsValidEnemy(npc.index, Enemy_I_See))
		{
			npc.m_iTarget = Enemy_I_See;

			//npc.PlayMeleeSound();

			float damage = npc.b_Lifelossed ? 16.0 : 11.0;

			damage *= b_ZombieNoWaveScaleDmg ? 15.0 : RaidModeScaling;
			//If you want to buff the damage or decrease it a bit, just use
			//damage *= value; on their weapontype
			//I didn't felt like making this longer then it should be so i did this instead a dynamic melee system for this npc lol
			Function func = INVALID_FUNCTION;
			func = aoe ? TheGambler_OnTimeHitGains : TheGambler_OnTimeHitGains_SingleTarget;
			float attack = GetRandomFloat(0.56, 0.79);
			bool aoe = true;
			float knockback = 300.0;
			//bool otherattack = false;
			switch(npc.i_StatePhase)
			{
				case TEMPZOMBSTATE_NORMAL://Default
				{

				}
				case TEMPZOMBSTATE_XENO:
				{
					//Elemental Apply or custom apply idk
					//While he is in this phase he emits infection aswell but barely
					//On hit zombie infects the person they slowly take more damage overtime
					//If the gauge is full anyone around them gets infected not by much and the user that took full gauge takes 1/3 off his hp
					//Anyone hit by it in general zombie deals 25% more damage towards them and takes 20% less damage
					knockback *= 0.5;
					if(npc.iXenoHits > 0)
						damage *= 0.6;
					
					func = TemperalZombie_Xeno_OnHit;
					attack = npc.iXenoHits > 0 ? (0.7/npc.iXenoHits) : attack;
					if(attack < 0.15)
						attack = 0.15;
				}
				case TEMPZOMBSTATE_SPECTRAL:
				{
					damage *= 1.7;
					knockback *= 1.8;
					func = TemperalZombie_Spectral_OnHit;
					attack = 0.65;
				}
				case (TEMPZOMBSTATE_XENO | TEMPZOMBSTATE_SPECTRAL):
				{
					damage *= 1.2;
					func = TemperalZombie_XenoSpectral_OnHit;

					attack = npc.iXenoHits > 0 ? (attack/npc.iXenoHits) : attack;
					if(attack < 0.35)
						attack = 0.35;
				}
			}

			npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
			
			npc.m_flNextMeleeAttack = gameTime + attack;
			//if(!IsValidFunction(FuncHit))
			//{
			//	FuncHit = TheGambler_SingleDamage_Melee;
			//}
			//assume we are in the lowest tick amt, do 4 instead of 6
			int frames = TickrateModifyInt != 66 ? 4 : 6;
			float minVec[3] = {-64.0, -64.0, -128.0}, maxVec[3] = {64.0, 64.0, 128.0};
			
			Npc_MeleeAttack_Temperals Melee;
			Melee.index = npc.index;
			Melee.damage = damage;
			Melee.func = func;
			Melee.funcAfter = INVALID_FUNCTION;
			Melee.knockback = knockback;
			Melee.minVec = minVec;
			Melee.maxVec = maxVec;
			Melee.frames = frames;
			Melee.aoeRaid = aoe;
			Melee.Initialize();
		}
	}
}

static void TemperalZombie_Xeno_OnHit(int entity, int victim, float damage, bool PlaySound)
{
	
}
static void TemperalZombie_Spectral_OnHit(int entity, int victim, float damage, bool PlaySound)
{

}
static void TemperalZombie_XenoSpectral_OnHit(int entity, int victim, float damage, bool PlaySound)
{
	TemperalZombie_Xeno_OnHit(entity, victim, damage, PlaySound);
	TemperalZombie_Spectral_OnHit(entity, victim, damage, PlaySound);
}

#undef TEMPZOMBSTATE_NORMAL
#undef TEMPZOMBSTATE_XENO
#undef TEMPZOMBSTATE_SPECTRAL