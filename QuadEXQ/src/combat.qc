
void() T_MissileTouch;
void() info_player_start;
void(entity targ, entity attacker) ClientObituary;

void() monster_death_use;

//============================================================================

/*
============
CanDamage

Returns true if the inflictor can directly damage the target.  Used for
explosions and melee attacks.
============
*/
float(entity targ, entity inflictor) CanDamage =
{
// bmodels need special checking because their origin is 0,0,0
	if (targ.movetype == MOVETYPE_PUSH)
	{
		traceline(inflictor.origin, 0.5 * (targ.absmin + targ.absmax), TRUE, self);
		if (trace_fraction == 1)
			return TRUE;
		if (trace_ent == targ)
			return TRUE;
		return FALSE;
	}
	
	traceline(inflictor.origin, targ.origin, TRUE, self);
	if (trace_fraction == 1)
		return TRUE;
	traceline(inflictor.origin, targ.origin + '15 15 0', TRUE, self);
	if (trace_fraction == 1)
		return TRUE;
	traceline(inflictor.origin, targ.origin + '-15 -15 0', TRUE, self);
	if (trace_fraction == 1)
		return TRUE;
	traceline(inflictor.origin, targ.origin + '-15 15 0', TRUE, self);
	if (trace_fraction == 1)
		return TRUE;
	traceline(inflictor.origin, targ.origin + '15 -15 0', TRUE, self);
	if (trace_fraction == 1)
		return TRUE;

	return FALSE;
};


/*
============
Killed
============
*/
void(entity targ, entity attacker) Killed =
{
	local entity oself;

	oself = self;
	self = targ;
	
	if (self.health < -99)
		self.health = -99;		// don't let sbar look bad if a player

	if (self.movetype == MOVETYPE_PUSH || self.movetype == MOVETYPE_NONE)
	{	// doors, triggers, etc
		self.th_die ();
		self = oself;
		return;
	}

	self.enemy = attacker;

// bump the monster counter
	if (self.flags & FL_MONSTER)
	{
		killed_monsters = killed_monsters + 1;
		WriteByte (MSG_ALL, SVC_KILLEDMONSTER);
	}

	QX_OnKilled (self, attacker);	// QuadEXQ: PlayerSkill / revenant

	ClientObituary(self, attacker);
	
	self.takedamage = DAMAGE_NO;
	self.touch = SUB_Null;

	monster_death_use();
	self.th_die ();

	// QuadEXQ: loop 2 on, Vengeance Lightning -- every monster you kill
	// answers with a bolt (the BFG fiend's way), the more you overdid it the more
	if (self.flags & FL_MONSTER)
	if (!self.qx_ender_boss)
		QX_VengeanceLightning (self, attacker, self.qx_overkill);
	
	self = oself;
};


/*
============
T_Damage

The damage is coming from inflictor, but get mad at attacker
This should be the only function that ever reduces health.
============
*/
void(entity targ, entity inflictor, entity attacker, float damage) T_Damage=
{
	local	vector	dir;
	local	entity	oldself;
	local	float	save;
	local	float	take;

	if (!targ.takedamage)
		return;

// QuadEXQ: Delta team (allies) and the player never hurt each other
	if (attacker.qx_delta)
	if (targ.flags & FL_CLIENT || targ.qx_delta)
		return;
	if (targ.qx_delta)
	if (attacker.flags & FL_CLIENT)
	{
		if (inflictor.classname == "b1")
			QX_AchBFGDelta (inflictor);	// (achievement)
		return;
	}

// QuadEXQ: the Jet Knight Stalker in lava (QX_MonsterLiquid): nothing hurts it there
	if (targ.qx_stalk_lava > time)
		return;

// QuadEXQ: the Cyberdemon boss fight (only your BFG hurts the boss)
	if (qx_ender_arena)
	{
		damage = QX_EnderDamage (targ, inflictor, attacker, damage);
		if (damage <= 0)
			return;
	}

// used by buttons and triggers to set activator for target firing
	damage_attacker = attacker;


	if(deathmatch)
		damage = damage * 0.5;

// check for quad damage powerup on the attacker
	if (attacker.super_damage_finished > time)
		damage = damage * 4;
	if (qx_rogue)
	if (attacker.flags & FL_CLIENT)
	if (targ.flags & FL_MONSTER)
		damage = damage * (1 + attacker.qx_rb_dmg);	// QuadEXQ: QX ME TURBO -- the DAMAGE bonus

// QuadEXQ: PlayerSkill makes monsters hit harder
	damage = damage * QX_DamageMult (attacker, targ);

// QuadEXQ: Delta team is the Jet Knight Stalker's bane -- one of their
// rockets and it's in pieces; anything else of theirs hits it three times as hard
	if (targ.qx_stalker)
	if (attacker.qx_delta)
	{
		if (inflictor.classname == "missile")
			damage = targ.max_health + 1;
		else
			damage = damage * 3;
	}

// QuadEXQ: your BFG's ball, square on, and the Stalker is in pieces; its
// lightning (the ball zapping it: attacker = inflictor = the ball) knocks it down
	if (targ.qx_stalker)
	if (inflictor.classname == "b1")
	if (inflictor.owner.flags & FL_CLIENT)
	{
		if (attacker == inflictor)
			damage = targ.max_health * (QX_STALKER_DOWN + 0.05);
		else
			damage = targ.max_health + 1;
	}

// QuadEXQ: QX ME TURBO -- the BFG's lightning (its bolts, its chains) only
// knocks the Stalker down: the ball square on is what puts it in pieces
	if (targ.qx_stalker)
	if (qx_rogue_bolt)
		damage = targ.max_health * (QX_STALKER_DOWN + 0.05);

// QuadEXQ: the abyss (a trigger_hurt of 1000 or more): whatever monster falls
// in is gone, however tough -- the unleashed Stalker included (see below)
	if (inflictor.classname == "trigger_hurt" && inflictor.dmg >= 1000)
	if (targ.flags & FL_MONSTER)
	{
		damage = 999999;
		targ.qx_stalk_mk2 = 0;
		targ.qx_stalk_chal = 0;
		targ.armorvalue = 0;
	}

// QuadEXQ: QX ME TURBO LAP 2 on -- the Stalker and the Cyber Delta at war:
// a blow of the Stalker's (not the sting of its lightning) takes a quarter of it
// (only once the Cyber Delta's stray shots made the Stalkers turn on it)
	if (targ.qx_stalker)
	if (attacker.qx_rogue_delta)
	if (inflictor != attacker)		// (a rocket or a ball, not the chaingun or the fist)
	if (qx_rogue && qx_rogue_lap >= 2)
	if (qx_rogue_feud < QX_ROGUE_FEUD_HITS)
		QX_RogueFeudHit ();
	if (attacker.qx_stalker)
	if (targ.qx_rogue_delta)
	if (qx_rogue_lap >= 2)
	if (qx_rogue_feud >= QX_ROGUE_FEUD_HITS)
	if (damage >= 5)
		damage = targ.max_health * QX_STALKER_VS_DELTA;

// QuadEXQ: QX ME TURBO LAP 3 -- the Stalker unleashed: a big hit knocks it
// down, and nothing ends it but the Golden Left Hand while it's down there
	if (targ.qx_stalk_mk2 || targ.qx_stalk_chal)
	{
		if (qx_stalk_fist && targ.qx_stalk_down > time && !targ.qx_stalk_feint && attacker.flags & FL_CLIENT)
		{
			damage = targ.max_health + 1;
			if (targ.qx_final == 2)
			if (targ.qx_last_rises < QX_LAST_RISES)
			{	// the last Stalker: it gets up again (that many times)
				targ.qx_last_rises = targ.qx_last_rises + 1;
				targ.qx_stalk_down = time;		// (its next think: up)
				targ.qx_last_rams = 0;
				damage = 1;
				sound (targ, CHAN_VOICE, "hknight/sight1.wav", 1, ATTN_NONE);
				QX_Center (attacker, "IT GETS UP AGAIN\n\n", ftos (QX_LAST_RISES + 1 - targ.qx_last_rises), " more", "");
			}
		}
		else if (damage > targ.max_health * (QX_STALKER_DOWN + 0.05))
			damage = targ.max_health * (QX_STALKER_DOWN + 0.05);
	}

// QuadEXQ: the Jet Knight Stalker's sword (or its jet charge) takes your Quad
	if (attacker.qx_stalker)
	if (inflictor == attacker)
	if (!attacker.qx_stalk_beam)		// (the sword or the jet, not its beam)
	if (targ.super_damage_finished > time)
	if (targ.flags & FL_CLIENT || targ.classname == "monster_runehunter")	// (the hunter's, in a duel, too)
		QX_StalkerSteal (attacker, targ);

	// QuadEXQ: QX ME TURBO -- your own blast throws you (as hard as in id's
	// Quake), it doesn't hurt you: Rocket Arena rules
	if (qx_rogue)
	if (targ == attacker)
	if (targ.flags & FL_CLIENT)
	{
		if ( (inflictor != world) && (targ.movetype == MOVETYPE_WALK) )
		{
			dir = targ.origin - (inflictor.absmin + inflictor.absmax) * 0.5;
			dir = normalize(dir);
			targ.velocity = targ.velocity + dir*(damage / QX_SELF_BLAST)*8;
		}
		return;
	}

// save damage based on the target's armor level

	save = ceil(targ.armortype*damage);
	if (save >= targ.armorvalue)
	{
		save = targ.armorvalue;
		targ.armortype = 0;	// lost all armor
		targ.items = targ.items - (targ.items & (IT_ARMOR1 | IT_ARMOR2 | IT_ARMOR3));
	}
	
	targ.armorvalue = targ.armorvalue - save;
	take = ceil(damage-save);

// add to the damage total for clients, which will be sent as a single
// message at the end of the frame
// FIXME: remove after combining shotgun blasts?
	if (targ.flags & FL_CLIENT)
	{
		targ.dmg_take = targ.dmg_take + take;
		targ.dmg_save = targ.dmg_save + save;
		targ.dmg_inflictor = inflictor;
	}

// figure momentum add
	if ( (inflictor != world) && (targ.movetype == MOVETYPE_WALK) )
	{
		dir = targ.origin - (inflictor.absmin + inflictor.absmax) * 0.5;
		dir = normalize(dir);
		targ.velocity = targ.velocity + dir*damage*8;
	}

// check for godmode or invincibility
	if (targ.flags & FL_GODMODE){
	sound (targ, CHAN_ITEM, "items/protect3.wav", 1, ATTN_NORM);
		return;}
	if (targ.qx_back_prot > time)	// QuadEXQ: just back from the arena
		return;
	if (targ.invincible_finished >= time)
	{
		if (self.invincible_sound < time)
		{
			sound (targ, CHAN_ITEM, "items/protect3.wav", 1, ATTN_NORM);
			self.invincible_sound = time + 2;
		}
		return;
	}

// team play damage avoidance
	if ( (teamplay == 1) && (targ.team > 0)&&(targ.team == attacker.team) )
		return;
		
// QuadEXQ: lightning with no armor left fries a jetpack stage
	if (qx_elec_hit)
	if (targ.flags & FL_CLIENT)
	if (targ.qx_hasjet > 0)
	if (targ.armorvalue <= 0)
	if (attacker != targ)
		QX_JetBreak (targ);

// QuadEXQ: getting hit costs PlayerSkill
	if (targ.flags & FL_CLIENT)
	{
		QX_PlayerHurt (targ, attacker, take);
		QX_StatHurt (targ, attacker, take);
	}
	if (attacker.flags & FL_CLIENT)
	if (targ.flags & FL_MONSTER)
		QX_StatHit (attacker, inflictor, targ, take);	// map report

// do the damage
	if (qx_rogue)
	if (attacker.qx_rb_steal)
	if (attacker.flags & FL_CLIENT)
	if (targ.flags & FL_MONSTER)
	if (attacker.health > 0 && attacker.health < attacker.max_health)
	{	// QuadEXQ: QX ME TURBO -- the LIFESTEAL bonus
		attacker.health = attacker.health + take * attacker.qx_rb_steal;
		if (attacker.health > attacker.max_health)
			attacker.health = attacker.max_health;
	}
	if (qx_rogue)
	if (targ.flags & FL_CLIENT)
	if (inflictor.classname != "trigger_hurt")	// (not the abyss, not the lava: no saving you there)
	{	// QuadEXQ: QX ME TURBO -- the LOTUS bonus: a killing blow leaves
		// you at 1 (and a moment untouchable: the next one is right behind it)
		if (time < targ.qx_rb_ls_until)
			take = 0;
		else if (targ.qx_rb_lotus > 0)
		if (targ.health - take < 1)
		{
			targ.qx_rb_lotus = targ.qx_rb_lotus - 1;
			take = targ.health - 1;
			targ.qx_rb_ls_until = time + 1.5;
			sound (targ, CHAN_ITEM, "items/protect3.wav", 1, ATTN_NONE);
			stuffcmd (targ, "bf\n");
			centerprint (targ, "!!! LOTUS !!!");
		}
	}
	targ.health = targ.health - take;
			
	if (targ.health <= 0)
	{
		targ.qx_overkill = 0 - targ.health;	// QuadEXQ: (Killed holds health at -99 at most: the real overkill, here)
		Killed (targ, attacker);
		return;
	}

// react to the damage
	oldself = self;
	self = targ;

	if ( (self.flags & FL_MONSTER) && attacker != world)
	{
	// get mad unless of the same class (except for soldiers)
		if (self != attacker && attacker != self.enemy)
		if (!(self.qx_stalker && attacker.qx_rogue_delta && qx_rogue_feud < QX_ROGUE_FEUD_HITS))
		{	// (QuadEXQ: a Stalker shrugs off the Cyber Delta's shots -- until the feud)
			if ( (self.classname != attacker.classname) 
			|| (self.classname == "monster_army" ) )
			{
				if (self.enemy.classname == "player")
					self.oldenemy = self.enemy;
				self.enemy = attacker;
				FoundTarget ();
			}
		}
	}

	if (self.th_pain)
	{
		self.th_pain (attacker, take);
	// nightmare mode monsters don't go into pain frames often
		if (skill == 3)
			self.pain_finished = time + 5;		
	}

	self = oldself;
};

/*
============
T_RadiusDamage
============
*/
void(entity inflictor, entity attacker, float damage, entity ignore) T_RadiusDamage =
{
	local	float 	points;
	local	entity	head;
	local	vector	org;

	head = findradius(inflictor.origin, damage+40);
	
	while (head)
	{
		if (head != ignore)
		{
			if (head.takedamage)
			{
				org = head.origin + (head.mins + head.maxs)*0.5;
				points = 0.5*vlen (inflictor.origin - org);
				if (points < 0)
					points = 0;
				points = damage - points;
				if (head == attacker)
				{
					points = points * 0.5;
					if (attacker.flags & FL_CLIENT)
						points = points * QX_SELF_BLAST;	// QuadEXQ: your own rockets / grenades hurt you less
				}
				if (points > 0)
				{
					if (CanDamage (head, inflictor))
					{	// QuadEXQ: no more shambler x2.5 from explosions (EXQ had it): the same as everyone
						T_Damage (head, inflictor, attacker, points);
					}
				}
			}
		}
		head = head.chain;
	}
};

/*
============
T_BeamDamage
============
*/
void(entity attacker, float damage) T_BeamDamage =
{
	local	float 	points;
	local	entity	head;
	
	head = findradius(attacker.origin, damage+80);
	
	while (head)
	{
		if (head.takedamage)
		{
			points = 0.5*vlen (attacker.origin - head.origin);
			if (points < 0)
				points = 0;
			points = damage - points;
			if (head == attacker)
				points = points * 0.5;
			if (points > 0)
			{
				if (CanDamage (head, attacker))
				{
					if (head.classname == "monster_shambler")						
						T_Damage (head, attacker, attacker, points*0.5);
					else
						T_Damage (head, attacker, attacker, points);
				}
			}
		}
		head = head.chain;
	}
};

