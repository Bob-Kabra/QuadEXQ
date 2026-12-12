/*
QX ME TURBO (the code calls it ROGUE): the horde field (qxturbo.bsp) with no
weapons lying around.

You come in with the axe and the shotgun (and no knights till you have the
nailgun). Every 60 seconds (game time: bullet time stretches it) a BOSS
comes through a slipgate, and each boss you kill hands you the next weapon:
SSG, NG, SNG, GL, RL, LG, then the Golden Left Hand. At 8:00 the Jet Knight
Stalker comes as a boss with two scouts -- in pieces, it leaves you the Quad
for good. At 9:00 the BFG fiend -- killed, it leaves you nothing but the
BFG. At 10:00 (the clock hits zero) the run is CLEARED, the Cyber Delta comes
in, and from then on more of them, and Stalkers by the dozen. The clock runs
on into the red.

The horde itself is QX ME CLASSIC's (qx_turbo.qc), only slower to grow: the
weak ones first, everything by the end.
*/

float	qx_rogue_wmask;			// the weapons you've won (IT_ bits)
float	qx_rogue_next;			// the next boss (run time, seconds)
float	qx_rogue_wave;			// bosses come so far
float	qx_rogue_delta_next;		// (past zero) the next Cyber Delta
float	qx_rogue_jks_next;		// (past zero) the next Stalker
float	QX_ROGUE_DELTA_EVERY	= 30;	// past zero: a Cyber Delta this often (6 at most) ...
float	QX_ROGUE_JKS_EVERY	= 2;	// ... a Stalker this often ...
float	QX_ROGUE_JKS_MAX	= 10;	// ... this many at most (and no horde)
float	QX_ROGUE_DELTA_HP	= 40000;	// the first Cyber Delta past zero (each next: x1.25)
float	qx_rogue_deltas_in;		// (past zero) Cyber Deltas so far
float	qx_rogue_rushed;		// 9:30: the rush is on (announced)
float	qx_rogue_jks_wait;		// the boss Stalker is on its way: give it scouts when it's out

float	QX_ROGUE_EVERY		= 60;	// a boss every 60 seconds
float	QX_ROGUE_END		= 600;	// 10:00: the clock hits zero
float	QX_ROGUE_JKS_AT		= 480;	// 8:00
float	QX_ROGUE_FIEND_AT	= 540;	// 9:00
float	QX_ROGUE_WEAPONS	= 127;	// SG .. LG (the IT_ bits a run can be kept from)

// worldspawn (QX_TurboWorld): the extra monsters a ROGUE run brings
void() QX_RogueWorld =
{
	// (qx_me_mode 3: TURBO from LAP 2 -- its first lap cleared once, the menu asks)
	qx_rogue = (qx_turbo && (cvar ("qx_me_mode") == 1 || cvar ("qx_me_mode") == 3));
	qx_rogue_from2 = (qx_rogue && cvar ("qx_me_mode") == 3);
	qx_rogue_wmask = IT_AXE | IT_SHOTGUN;
	qx_rogue_next = QX_ROGUE_EVERY;
	qx_rogue_wave = 0;
	qx_rogue_won = 0;
	qx_rogue_quad = 0;
	qx_rogue_bfg = 0;
	qx_rogue_cleared = 0;
	qx_rogue_jks_wait = 0;
	if (!qx_rogue)
		return;
	// PlayerSkill: a fixed 50 for the run. Yours (the cvar) is left as it is:
	// QX_SetSkill and the sync in StartFrame don't write it in a TURBO run
	qx_rogue_lap = 1;
	qx_rogue_feud = 0;
	qx_rogue_picks = 0;
	qx_rogue_skill = QX_ROGUE_SKILL;
	if (qx_rogue_from2)
	{	// LAP 2 from the start: PlayerSkill 100, the Quad for good -- and nothing else
		qx_rogue_lap = 2;
		qx_rogue_skill = QX_ROGUE_SKILL2;
		qx_rogue_quad = 1;
	}
	qx_lasttier = floor (qx_rogue_skill / 10);	// (no "PlayerSkill up" banner for it)
	QX_SetSkill (qx_rogue_skill);
	qx_exq_skill = QX_ExqSkillFor (qx_pskill);
	skill = qx_exq_skill;
	QX_PrecacheMonster ("monster_demon2");
	QX_PrecacheMonster ("monster_shambler_QUTF");
	qx_rogue_cyber = TRUE;			// (monster_cyber: the real one, here)
	QX_PrecacheMonster ("monster_cyber");
	qx_rogue_cyber = FALSE;
};

// the start: no weapons on the field (they come from the bosses), no ammo
// (yours never runs out), no Megahealth (a plain health box instead)
void() QX_RogueStart =
{
	local entity e, n;

	e = nextent (world);
	while (e)
	{
		n = nextent (e);
		if (e.touch == weapon_touch || e.touch == ammo_touch)
			remove (e);		// (ammo too: yours never runs out)
		else if (e.touch == health_touch && e.healtype == 2)
		{	// (no Megahealth: the boss menu has the big heals -- a plain 25)
			setmodel (e, "maps/b_bh25.bsp");
			setsize (e, '0 0 0', '32 32 56');
			e.noise = "items/health1.wav";
			e.healamount = 25;
			e.healtype = 1;
		}
		e = n;
	}
};

// the horde's clock: TURBO grows slower (everything is out by 9:30)
float(float t) QX_RogueHordeT =
{
	if (!qx_rogue)
		return t;
	// every kind is out by 9:30 (the horde's last tier, 270 on CLASSIC's
	// clock), for the rush to 10:00
	if (t >= QX_ROGUE_RUSH)
		return t + 300;			// the rush, and past zero: all out
	return t * 270 / QX_ROGUE_RUSH;
};

string(float n) QX_RogueBossClass =
{
	if (n == 1) return "monster_ogre";
	if (n == 2) return "monster_demon1";
	if (n == 3) return "monster_hell_knight";
	if (n == 4) return "monster_shalrath";
	if (n == 5) return "monster_shambler";
	if (n == 6) return "monster_enforcertank";
	return "monster_shambler_QUTF";	// (the Juggernaut: the Mega Enforcer went down too easily)
};

string(float n) QX_RogueBossName =
{
	if (n == 1) return "OGRE";
	if (n == 2) return "FIEND";
	if (n == 3) return "DEATH KNIGHT";
	if (n == 4) return "VORE";
	if (n == 5) return "SHAMBLER";
	if (n == 6) return "TANK ENFORCER";
	if (n == 7) return "JUGGERNAUT";
	if (n == 8) return "JET KNIGHT STALKER";
	return "BFG FIEND";
};

// a boss through a slipgate, far from you (self is kept)
entity(entity p, vector org, string c) QX_RogueSpawnAt =
{
	local entity m, oself;
	local float ok;

	m = spawn ();
	m.classname = c;
	m.qx_spawnclass = c;
	setorigin (m, org);
	m.angles_y = vectoyaw (p.origin - org);
	m.qx_home = m.origin;
	m.qx_homeang = m.angles;
	m.qx_gen = 2;				// never comes back
	m.qx_hunt = 1;
	oself = self;
	self = m;
	qx_respawning = TRUE;
	ok = QX_CallSpawn (c);
	qx_respawning = FALSE;
	self = oself;
	if (!ok)
	{
		remove (m);
		return world;
	}
	spawn_tfog (m.origin);
	return m;
};

entity(entity p, string c) QX_RogueSpawn =
{
	local entity s;

	s = QX_TurboSpot (p);
	if (!s)
		return world;
	return QX_RogueSpawnAt (p, s.origin + '0 0 8', c);
};

// make m a boss: elite, sparkling, scouts (the campaign's QX_PickBoss)
void(entity m, float n) QX_RogueMakeBoss =
{
	local entity oself;

	m.qx_rogue_boss = n;
	m.qx_isboss = 1;
	m.qx_revenant = 0;
	m.qx_announced = 0;
	oself = self;
	self = m;
	if (!self.qx_elite)
		QX_MakeElite ();
	self.effects = self.effects | EF_BRIGHTFIELD;
	self.qx_tier = 0;			// HP again, with the boss factor
	self = oself;
	qx_boss = m;
	QX_SpawnScouts (m);
};

// (FALSE: no room for it just now -- it tries again in a moment)
float(entity p, float n) QX_RogueBossIn =
{
	local entity m;
	local string c;

	if (n == 9)
		c = "monster_demon2";
	else
		c = QX_RogueBossClass (n);
	m = QX_RogueSpawn (p, c);
	if (!m)
		return FALSE;
	QX_RogueMakeBoss (m, n);
	sound (world, CHAN_AUTO, "weapons/lstart.wav", 1, ATTN_NONE);
	if (n == 9)
		QX_Center (p, "!! BOSS !!\n\nthe BFG FIEND\n\nkill it: the BFG is yours\n(and nothing else)", "", "", "");
	else
		QX_Center (p, "!! BOSS !!\n\n", QX_RogueBossName (n), "\n\nkill it for a new weapon", "");
	QX_Msg (p, "BOSS: ", QX_RogueBossName (n), "\n", "");
	return TRUE;
};

// the Stalker as a boss: its slipgate opens near you; scouts when it's out
float(entity p) QX_RogueStalkerIn =
{
	local float i;

	qx_stalk_clear = TRUE;
	i = 0;
	while (i < 24)
	{
		if (QX_StalkerSpotAt (p, p.v_angle_y + crandom () * 35, 300 + random () * 150))
		{
			qx_stalk_clear = FALSE;
			QX_StalkerCall (p, qx_stalk_spot, 3);
			return TRUE;
		}
		i = i + 1;
	}
	qx_stalk_clear = FALSE;
	i = 0;
	while (i < 24)
	{
		if (QX_StalkerSpotAt (p, random () * 360, 250 + random () * 400))
		{
			QX_StalkerCall (p, qx_stalk_spot, 3);
			return TRUE;
		}
		i = i + 1;
	}
	return FALSE;
};

float() QX_RogueStalkers =
{
	local entity e;
	local float n;

	n = 0;
	e = find (world, classname, "monster_knight");
	while (e)
	{
		if (e.qx_stalker && e.health > 0)
			n = n + 1;
		e = find (e, classname, "monster_knight");
	}
	e = find (world, classname, "qx_revive");
	while (e)
	{
		if (e.qx_stalker)
			n = n + 1;
		e = find (e, classname, "qx_revive");
	}
	return n;
};

// the boss Stalker is out of its slipgate: the boss mark and its two scouts
void() QX_RogueStalkerTag =
{
	local entity e;
	local string c;

	e = find (world, classname, "monster_knight");
	while (e)
	{
		if (e.qx_stalker && e.health > 0 && !e.qx_rogue_boss)
		{
			qx_rogue_jks_wait = 0;
			e.qx_rogue_boss = 8;
			e.effects = e.effects | EF_BRIGHTFIELD;
			c = e.qx_spawnclass;
			e.qx_spawnclass = "monster_hell_knight";	// its scouts: death knights
			QX_SpawnScouts (e);
			e.qx_spawnclass = c;
			return;
		}
		e = find (e, classname, "monster_knight");
	}
};

// a Cyber Delta (past zero)
// (FALSE: no room for it just now -- try again in a moment)
// It comes in near you, where you can see it (out at the field's edge it
// could come and go unseen, the field crowded as it is past zero)
float(entity p) QX_RogueDelta =
{
	local entity m;
	local float i;
	local vector org;

	i = 0;
	org = '0 0 0';
	qx_stalk_clear = TRUE;
	while (i < 24)
	{
		if (QX_StalkerSpotAt (p, p.v_angle_y + crandom () * 60, 350 + random () * 250))
		{
			org = qx_stalk_spot;
			i = 99;
		}
		i = i + 1;
	}
	qx_stalk_clear = FALSE;
	qx_rogue_cyber = TRUE;
	if (org != '0 0 0')
		m = QX_RogueSpawnAt (p, org, "monster_cyber");
	else
		m = QX_RogueSpawn (p, "monster_cyber");
	qx_rogue_cyber = FALSE;
	if (!m)
	{
		dprint ("QX ME TURBO: no room for a Cyber Delta, trying again\n");
		return FALSE;
	}
	m.netname = "CYBER DELTA";
	m.skin = 1;
	m.qx_rogue_delta = 1;
	// TURBO's endgame (a Quad BFG, a Quad Thunderbolt) took the Ender's
	// 1666 in a blink: 40000, and each one after a quarter tougher still
	// (set before its first think: PlayerSkill scales from this)
	m.health = QX_ROGUE_DELTA_HP;
	i = 1;
	while (i <= qx_rogue_deltas_in)
	{
		m.health = m.health * 1.25;
		i = i + 1;
	}
	m.health = floor (m.health);
	m.max_health = m.health;
	m.effects = m.effects | EF_BRIGHTFIELD;
	qx_rogue_deltas_in = qx_rogue_deltas_in + 1;
	sound (world, CHAN_AUTO, "weapons/lstart.wav", 1, ATTN_NONE);
	sound (m, CHAN_VOICE, "cyber/cybsee.wav", 1, ATTN_NONE);
	QX_Center (p, "!!! CYBER DELTA !!!", "", "", "");
	qx_sprint4 (p, "CYBER DELTA #", ftos (qx_rogue_deltas_in), " came through\n", "");
	return TRUE;
};

float() QX_RogueDeltas =
{
	local entity e;
	local float n;

	n = 0;
	e = find (world, classname, "monster_cyber");
	while (e)
	{
		if (e.health > 0)
			n = n + 1;
		e = find (e, classname, "monster_cyber");
	}
	return n;
};

// the BFG ball bursts (BFG_touch, your shot): a bolt to every monster in sight
// of it, near enough -- each bolt its own beam (one entity draws one beam)
float	QX_ROGUE_STORM_N	= 15;	// bolts at most
float	QX_ROGUE_STORM_R	= 700;	// how far
float	QX_ROGUE_STORM_DMG	= 400;	// a bolt (the Quad's x4 on top)

void(vector org, entity who) QX_RogueBFGStorm =
{
	local entity e, b;
	local float n;
	local vector to;

	n = 0;
	e = findradius (org, QX_ROGUE_STORM_R);
	while (e && n < QX_ROGUE_STORM_N)
	{
		if (e.flags & FL_MONSTER)
		if (e.health > 0 && e.takedamage)
		{
			to = e.origin + (e.mins + e.maxs) * 0.5;
			traceline (org, to, TRUE, world);
			if (trace_fraction == 1)
			{
				b = spawn ();		// the beam's own entity (gone in a moment)
				setorigin (b, org);
				b.think = SUB_Remove;
				b.nextthink = time + 0.3;
				WriteByte (MSG_BROADCAST, SVC_TEMPENTITY);
				WriteByte (MSG_BROADCAST, TE_LIGHTNING2);
				WriteEntity (MSG_BROADCAST, b);
				WriteCoord (MSG_BROADCAST, org_x);
				WriteCoord (MSG_BROADCAST, org_y);
				WriteCoord (MSG_BROADCAST, org_z);
				WriteCoord (MSG_BROADCAST, to_x);
				WriteCoord (MSG_BROADCAST, to_y);
				WriteCoord (MSG_BROADCAST, to_z);
				particle (to, '0 0 100', 225, 40);
				qx_rogue_bolt = TRUE;
				T_Damage (e, who, who, QX_ROGUE_STORM_DMG);
				qx_rogue_bolt = FALSE;
				n = n + 1;
			}
		}
		e = e.chain;
	}
	if (n)
		sound (who, CHAN_AUTO, "weapons/zap.wav", 1, ATTN_NORM);
};

// 10:00: every monster on the field in pieces (no rewards from it), a breather
void(entity p) QX_RogueWipe =
{
	local entity e;

	e = nextent (world);
	while (e)
	{
		if (e.flags & FL_MONSTER)
		if (e.health > 0)
		{
			e.qx_rogue_boss = 0;		// (a boss still up: no reward for this)
			e.qx_rogue_delta = 0;		// (a Cyber Delta: no lap menu for it)
			e.qx_revenant = 0;		// (and nothing comes back)
			e.qx_gen = 2;
			e.qx_stalk_lava = 0;
			e.qx_stalk_mk2 = 0;		// (the unleashed Stalker too: the wipe ends it)
			e.qx_stalk_chal = 0;		// (and the Quad challenger)
			e.takedamage = DAMAGE_AIM;	// (shields too)
			T_Damage (e, p, p, 50000);
		}
		e = nextent (e);
	}
	stuffcmd (p, "bf\n");
	sound (world, CHAN_AUTO, "weapons/r_exp3.wav", 1, ATTN_NONE);
};

// --- the boss menu: a boss down, the game stops (the QX engine's menu),
// you pick one of three bonuses.  (Another engine: one of them at random.)
float	qx_rogue_offer;			// waiting for a pick
float	qx_rogue_offer_at;		// (re-open it if the menu went away)
float	qx_rogue_o1, qx_rogue_o2, qx_rogue_o3;
string	qx_rogue_got;			// what the boss gave you
float	qx_rogue_lapmenu;		// the menu up is the lap menu (a Cyber Delta down), not the bonuses

float	QX_RB_COUNT	= 8;		// the common ones (1-8) ...
float	QX_RB_LOTUS	= 9;		// ... and the rare one: a killing blow leaves you at 1, once
float	QX_RB_LOTUS_CHANCE	= 0.1;	// (each of the three, this likely)

string(float b) QX_RBName =
{
	if (b == 1) return "MAX HEALTH +25";
	if (b == 2) return "DAMAGE +15%";
	if (b == 3) return "REGEN +1 HP/s";
	if (b == 4) return "LIFESTEAL +3%";
	if (b == 5) return "RED ARMOR";
	if (b == 6) return "MEGAHEALTH";
	if (b == 7) return "ADRENALINE FULL";
	if (b == QX_RB_LOTUS) return "LOTUS (survive once)";
	return "QUAD 30 SECONDS";
};

float(float a, float b) QX_RBPick =	// one not a or b
{
	local float r, n;

	n = QX_RB_COUNT;
	if (qx_rogue_quad)
		n = n - 1;			// (the Quad for good already: no QUAD 30)
	if (random () < QX_RB_LOTUS_CHANCE)
	if (a != QX_RB_LOTUS && b != QX_RB_LOTUS)
		return QX_RB_LOTUS;		// (now and then: the rare one)
	r = 1 + floor (random () * n);
	while (r == a || r == b)
	{
		r = r + 1;
		if (r > n)
			r = 1;
	}
	return r;
};

void(entity p, float b) QX_RBApply =
{
	local entity oself;

	if (b == 1)
	{
		p.max_health = p.max_health + 25;
		p.health = p.health + 25;
	}
	else if (b == 2)
		p.qx_rb_dmg = p.qx_rb_dmg + 0.15;
	else if (b == 3)
		p.qx_rb_regen = p.qx_rb_regen + 1;
	else if (b == 4)
		p.qx_rb_steal = p.qx_rb_steal + 0.03;
	else if (b == 5)
	{
		p.armortype = 0.8;
		p.armorvalue = 200;
		p.items = p.items - (p.items & (IT_ARMOR1 | IT_ARMOR2 | IT_ARMOR3)) + IT_ARMOR3;
	}
	else if (b == 6)
	{
		if (p.health < 250)
			p.health = 250;
	}
	else if (b == 7)
		p.qx_adren = 100;
	else if (b == QX_RB_LOTUS)
		p.qx_rb_lotus = p.qx_rb_lotus + 1;	// (two picks: twice)
	else
	{
		p.items = p.items | IT_QUAD;
		if (p.super_damage_finished < time + 30)
			p.super_damage_finished = time + 30;
		p.super_time = 1;
	}
	sound (p, CHAN_ITEM, "items/armor1.wav", 1, ATTN_NORM);
	QX_Msg (p, "BONUS: ", QX_RBName (b), "\n", "");
	oself = self;
	self = p;
	stuffcmd (self, "bf\n");
	self = oself;
};

// (re)open it.  The command goes in pieces (no strcat here), and the piece
// with the newline must be the newline alone: the engine puts a line break
// in before the first piece that ends in one (cutscene protection) -- with
// options in that piece, the command came apart and the menu never opened
void(entity p) QX_RogueMenu =
{
	qx_rogue_offer_at = time + 0.5;
	stuffcmd (p, "qx_bonus \"");
	stuffcmd (p, qx_rogue_got);
	stuffcmd (p, "\" \"");
	if (qx_rogue_lapmenu)
	{
		if (qx_rogue_lap == 1)
			stuffcmd (p, "LAP 2  (NON NOOB!)");		// (PlayerSkill 100)
		else
			stuffcmd (p, "ONE MORE LAP  (NON NOOB!)");
		stuffcmd (p, "\" \"KEEP GOING  (more Deltas)\" \"END THE RUN\"");
		stuffcmd (p, "\n");
		return;
	}
	stuffcmd (p, QX_RBName (qx_rogue_o1));
	stuffcmd (p, "\" \"");
	stuffcmd (p, QX_RBName (qx_rogue_o2));
	stuffcmd (p, "\" \"");
	stuffcmd (p, QX_RBName (qx_rogue_o3));
	stuffcmd (p, "\"");
	stuffcmd (p, "\n");
};

void(entity p, string got) QX_RogueOffer =
{
	local float r;

	qx_rogue_got = got;
	qx_rogue_o1 = QX_RBPick (0, 0);
	qx_rogue_o2 = QX_RBPick (qx_rogue_o1, 0);
	qx_rogue_o3 = QX_RBPick (qx_rogue_o1, qx_rogue_o2);
	if (cvar ("qx_bonus_pick") == 0)
	{	// (no menu in this engine -- qx_bonus_pick is -1 where there is: one of them, at random)
		r = random ();
		if (r < 0.34)		QX_RBApply (p, qx_rogue_o1);
		else if (r < 0.67)	QX_RBApply (p, qx_rogue_o2);
		else				QX_RBApply (p, qx_rogue_o3);
		return;
	}
	localcmd ("qx_statcard clear\n");	// your weapons so far, for the menu
	QX_TurboCardRows ();
	cvar_set ("qx_bonus_pick", "-1");
	qx_rogue_offer = 1;
	QX_RogueMenu (p);
};

// --- laps: a Cyber Delta down (past zero) -> the lap menu:
// LAP 2 (the clock back to 10:00, your weapons gone -- the bosses have them
// again -- your bonuses kept, PlayerSkill 100, track13), KEEP GOING (more
// Deltas), END THE RUN (you're done: the card)
// lap 2: the Stalkers go -- all but one (it's funnier with one left)
void() QX_RogueStalkersOut =
{
	local entity e, n;
	local float kept;

	kept = 0;
	e = nextent (world);
	while (e)
	{
		n = nextent (e);
		if (e.qx_stalker)
		{
			if (e.classname == "qx_revive")
				remove (e);		// (one still on its way: not now)
			else if (e.classname == "monster_knight")
			{
				if (e.health > 0 && !kept)
					kept = 1;
				else
				{
					spawn_tfog (e.origin);
					remove (e);
				}
			}
		}
		e = n;
	}
};

void(entity p) QX_RogueLapStart =
{
	local entity oself;

	qx_turbo_tbase = qx_turbo_tbase + time - qx_turbo_t0;
	qx_turbo_t0 = time;
	qx_turbo_next = time + 3;
	qx_rogue_lap = qx_rogue_lap + 1;
	qx_rogue_feud = 0;		// (a new lap: the Stalkers' grudge forgotten)

	// the field clean, the schedule from the top
	QX_RogueWipe (p);
	QX_RogueStalkersOut ();
	qx_rogue_wmask = IT_AXE | IT_SHOTGUN;
	qx_rogue_next = QX_ROGUE_EVERY;
	qx_rogue_wave = 0;
	qx_rogue_won = 0;
	// (qx_rogue_quad stays: the Quad for good comes with you -- lap 2 is hard enough)
	qx_chal_until = 0;		// (a Quad challenge still on: off -- the new lap's clock)
	qx_rogue_final = 0;
	qx_final_won = 0;
	qx_rogue_bfg = 0;
	qx_rogue_cleared = 0;
	qx_rogue_rushed = 0;
	qx_rogue_jks_wait = 0;

	// your weapons gone (the bonuses and the Quad for good stay): axe and
	// shotgun, no golden hand
	p.items = p.items - (p.items & QX_ROGUE_WEAPONS) + IT_SHOTGUN;
	if (!qx_rogue_quad)
	{
		p.items = p.items - (p.items & IT_QUAD);
		p.super_damage_finished = 0;
	}
	p.qx_lefthand = 0;
	oself = self;
	self = p;
	self.weapon = IT_SHOTGUN;
	W_SetCurrentAmmo ();
	self = oself;

	// PlayerSkill 100 from here on
	qx_rogue_skill = QX_ROGUE_SKILL2;
	qx_lasttier = floor (qx_rogue_skill / 10);
	QX_SetSkill (qx_rogue_skill);
	qx_exq_skill = QX_ExqSkillFor (qx_pskill);
	skill = qx_exq_skill;

	qx_maptrack = QX_TURBO_LAP2_TRACK;
	QX_PlayTrack (qx_maptrack);
	QX_TurboClock (0);
	qx_turbo_score = qx_turbo_score + 10000;
	sound (world, CHAN_AUTO, "qx/achieve.wav", 1, ATTN_NONE);
	if (qx_rogue_quad)
		QX_Center (p, "LAP ", ftos (qx_rogue_lap), "\n\nPlayerSkill 100\nyour weapons are gone (the Quad stays)\nthe bosses have them again", "");
	else
		QX_Center (p, "LAP ", ftos (qx_rogue_lap), "\n\nPlayerSkill 100\nyour weapons are gone\nthe bosses have them again", "");
	QX_LB ();
	QX_LS ("    TURBO LAP ");
	QX_LN (qx_rogue_lap);
	QX_LS (" at ");
	QX_LT (qx_turbo_tbase);
	QX_LE ();
};

void(entity p, float k) QX_RogueLapPick =
{
	if (k == 1)
	if (qx_rogue_lap < 3)		// (no LAP 4)
		QX_RogueLapStart (p);
	else if (k == 3)
	{	// END THE RUN: the run's over, you with it
		qx_rogue_cashout = 1;
		T_Damage (p, world, world, 50000);
	}
	// (2: KEEP GOING -- nothing to do)
};

// QX_TurboKill: a Cyber Delta down
void() QX_RogueDeltaDown =
{
	local entity p;

	p = QX_FindLivePlayer ();
	if (!p || qx_rogue_offer)
		return;			// (a menu up already: this one passes)
	if (qx_rogue_final || qx_rogue_lap >= 3)
		return;			// (LAP 3: no LAP 4 -- the final duel ends the run)
	if (cvar ("qx_bonus_pick") == 0)
		return;			// (no menu in this engine: just go on)
	qx_rogue_lapmenu = 1;
	qx_rogue_got = "LAST WORD";	// ("you get the LAST WORD")
	cvar_set ("qx_bonus_pick", "-1");
	qx_rogue_offer = 1;
	QX_RogueMenu (p);
};

// every frame while a pick is due (the game only runs again once the menu is gone)
void(entity p) QX_RogueOfferThink =
{
	local float k;

	k = cvar ("qx_bonus_pick");
	if (k >= 1 && k <= 3)
	{
		cvar_set ("qx_bonus_pick", "-1");
		qx_rogue_offer = 0;
		if (qx_rogue_lapmenu)
		{
			qx_rogue_lapmenu = 0;
			QX_RogueLapPick (p, k);
			return;
		}
		if (k == 1)			QX_RBApply (p, qx_rogue_o1);
		else if (k == 2)	QX_RBApply (p, qx_rogue_o2);
		else				QX_RBApply (p, qx_rogue_o3);
		return;
	}
	if (time > qx_rogue_offer_at)
		QX_RogueMenu (p);		// (the menu went away without a pick: again)
};

// a boss / a Cyber Delta down: the body goes at once, in a flash (its
// sparkle left lying there looked like a boss still up)
void(entity m) QX_RogueBodyGone =
{
	m.effects = 0;
	setmodel (m, "");
	WriteByte (MSG_BROADCAST, SVC_TEMPENTITY);
	WriteByte (MSG_BROADCAST, TE_EXPLOSION);
	WriteCoord (MSG_BROADCAST, m.origin_x);
	WriteCoord (MSG_BROADCAST, m.origin_y);
	WriteCoord (MSG_BROADCAST, m.origin_z);
	spawn_tfog (m.origin);
};

// a boss down (QX_TurboKill): its reward
void(entity targ) QX_RogueBossDown =
{
	local entity p, oself;
	local float w;
	local string s;

	p = QX_FindLivePlayer ();
	if (!p)
		return;
	qx_turbo_score = qx_turbo_score + 500 * targ.qx_rogue_boss;
	sound (p, CHAN_ITEM, "qx/achieve.wav", 1, ATTN_NONE);
	if (targ.qx_rogue_boss == 8)
	{
		QX_LB ();		// (the log: it isn't a qx_isboss, so QX_StatKill says nothing of it)
		QX_LS ("    BOSS Jet Knight Stalker down at ");
		QX_LT (QX_RunTime (time));
		QX_LS ("   PlayerSkill ");
		QX_LN (qx_pskill);
		QX_LE ();
		qx_rogue_quad = 1;
		if (cvar ("qx_bonus_pick") == 0)
			QX_Center (p, "JET KNIGHT STALKER DOWN\n\nTHE QUAD IS YOURS\nfor good", "", "", "");
		QX_RogueOffer (p, "QUAD, FOR GOOD");
		return;
	}
	if (targ.qx_rogue_boss == 9)
	{
		qx_rogue_bfg = 1;
		QX_EnderBFG (p);
		stuffcmd (p, "bf\n");
		QX_RogueOffer (p, "BFG (AND NOTHING ELSE)");
		if (cvar ("qx_bonus_pick") == 0)
			QX_Center (p, "BFG FIEND DOWN\n\nTHE BFG IS YOURS\nand that's all you've got now", "", "", "");
		return;
	}
	qx_rogue_won = qx_rogue_won + 1;
	w = 0;
	if (qx_rogue_won == 1)		{ w = IT_SUPER_SHOTGUN;	s = "SUPER SHOTGUN";	p.ammo_shells = p.ammo_shells + 30; }
	else if (qx_rogue_won == 2)	{ w = IT_NAILGUN;		s = "NAILGUN";			p.ammo_nails = p.ammo_nails + 60; }
	else if (qx_rogue_won == 3)	{ w = IT_SUPER_NAILGUN;	s = "SUPER NAILGUN";	p.ammo_nails = p.ammo_nails + 80; }
	else if (qx_rogue_won == 4)	{ w = IT_GRENADE_LAUNCHER; s = "GRENADE LAUNCHER"; p.ammo_rockets = p.ammo_rockets + 15; }
	else if (qx_rogue_won == 5)	{ w = IT_ROCKET_LAUNCHER; s = "ROCKET LAUNCHER";	p.ammo_rockets = p.ammo_rockets + 20; }
	else if (qx_rogue_won == 6)	{ w = IT_LIGHTNING;		s = "THUNDERBOLT";		p.ammo_cells = p.ammo_cells + 50; }
	else if (qx_rogue_won == 7)	{ p.qx_lefthand = 1;	s = "THE GOLDEN LEFT HAND"; }
	else
	{	// (more than seven: ammo)
		s = "AMMO";
		p.ammo_shells = p.ammo_shells + 20;
		p.ammo_nails = p.ammo_nails + 40;
		p.ammo_rockets = p.ammo_rockets + 10;
		p.ammo_cells = p.ammo_cells + 30;
	}
	if (w)
	{
		qx_rogue_wmask = qx_rogue_wmask | w;
		p.items = p.items | w;
	}
	if (cvar ("qx_bonus_pick") == 0)
		QX_Center (p, "BOSS DOWN\n\nyou get the\n", s, "", "");
	QX_RogueOffer (p, s);
	QX_Msg (p, "BOSS DOWN: you get the ", s, "\n", "");
	if (!qx_rogue_bfg)
	{
		oself = self;
		self = p;
		bound_other_ammo ();
		if (w)
			self.weapon = w;		// in your hands at once
		W_SetCurrentAmmo ();
		self = oself;
	}
};

// every frame: all the ammo you can carry, always
void(entity p) QX_RogueAmmo =
{
	local float w;

	p.ammo_shells = 100;
	p.ammo_nails = 200;
	p.ammo_rockets = 100;
	if (p.ammo_cells < 100)
		p.ammo_cells = 100;
	w = p.weapon;
	if (w == IT_SHOTGUN || w == IT_SUPER_SHOTGUN)
		p.currentammo = p.ammo_shells;
	else if (w == IT_NAILGUN || w == IT_SUPER_NAILGUN)
		p.currentammo = p.ammo_nails;
	else if (w == IT_GRENADE_LAUNCHER || w == IT_ROCKET_LAUNCHER)
		p.currentammo = p.ammo_rockets;
	else if (w == IT_LIGHTNING || w == IT_BFG)
		p.currentammo = p.ammo_cells;
};

// every frame (self is kept): what you may hold
void(entity p) QX_RogueWeapons =
{
	local float drop;
	local entity oself;

	if (p.health > 0)
		QX_RogueAmmo (p);

	if (qx_rogue_quad)
	{	// the Quad for good (the Stalkers may take it: it comes right back)
		p.items = p.items | IT_QUAD;
		if (p.super_damage_finished < time + 5)
		{
			p.super_damage_finished = time + 30;
			p.super_time = 1;
		}
	}
	if (qx_rogue_final)
	{	// the final duel: the axe (and the left hand), nothing else
		p.items = p.items - (p.items & QX_ROGUE_WEAPONS);
		p.items = p.items | IT_AXE;
		if (p.weapon != IT_AXE)
		{
			oself = self;
			self = p;
			self.weapon = IT_AXE;
			W_SetCurrentAmmo ();
			self = oself;
		}
		return;
	}
	if (qx_rogue_bfg)
	{
		p.items = p.items - (p.items & QX_ROGUE_WEAPONS);
		QX_EnderBFG (p);
		return;
	}
	drop = p.items & QX_ROGUE_WEAPONS & (QX_ROGUE_WEAPONS - (qx_rogue_wmask & QX_ROGUE_WEAPONS));
	if (drop)
	{	// (a backpack with a weapon in it: not in ROGUE)
		p.items = p.items - drop;
		if (p.weapon & drop)
		if (p.weapon < 128)
		{
			oself = self;
			self = p;
			self.weapon = W_BestWeapon ();
			W_SetCurrentAmmo ();
			self = oself;
		}
	}
};

// every frame of the run (QX_TurboThink), t = the run's time
// ---------------------------------------------------------------- the Stalker unleashed (LAP 3 on, past zero)

// self = a Stalker just made (QX_ReviveThink): unleash it
// (kind 2: in a Cyber Delta's place -- brighter, harder to knock down, and its kill opens the lap menu)
void(float kind) QX_StalkerMk2 =
{
	self.qx_stalk_mk2 = kind;
	if (qx_rogue_final)
	{
		self.qx_final = 1;		// (the final duel's: counted down to CLEARED)
		if (kind == 2)
			self.qx_final = 2;	// .. and the last of them
	}
	self.qx_tempo = QX_STALKER_MK2_TEMPO;
	self.qx_jet_next = time + 0.5;
	self.netname = "Jet Knight Stalker UNLEASHED";
	if (kind == 2)
	{
		self.max_health = self.max_health * 2;	// (twice as hard to knock down)
		self.health = self.max_health;
		self.qx_basehp = self.health;
		self.effects = self.effects | EF_BRIGHTFIELD;
		self.qx_rogue_delta = 1;
	}
};

// (QX_AIRun) your rocket coming at it, not yet in swatting reach: it jumps
// it -- sideways and up, its jet lit, and the homing bends it back at you
float() QX_StalkerDodge =
{
	local entity e;
	local vector d;
	local float side;

	if (self.health <= 0 || self.qx_stalk_down || self.qx_charging || self.qx_stalk_beam)
		return FALSE;
	if (time < self.qx_stalk_dodge)
		return FALSE;
	e = findradius (self.origin, 900);
	while (e)
	{
		if (e.classname == "missile")
		if (e.owner.flags & FL_CLIENT)
		{
			d = self.origin - e.origin;
			if (vlen (d) > QX_VORE_DEFLECT_RANGE + 40)	// (closer: it swats it)
			if (normalize (e.velocity) * normalize (d) > 0.9)	// coming at it
			{
				self.qx_stalk_dodge = time + 0.8;
				if (random () >= QX_STALKER_DODGE_CHANCE)
					return FALSE;
				if (e.owner.health > 0)
				if (self.enemy != e.owner)
				{
					self.enemy = e.owner;
					FoundTarget ();
				}
				QX_JetStart ();
				makevectors (self.angles);
				side = 1;
				if (random () < 0.5)
					side = -1;
				self.velocity = self.velocity * 0.6 + v_right * side * 650 + '0 0 260';
				sound (self, CHAN_BODY, "hknight/attack1.wav", 1, ATTN_NORM);
				return TRUE;
			}
		}
		e = e.chain;
	}
	return FALSE;
};

float() QX_RogueBigStalkers =
{
	local entity e;
	local float n;

	n = 0;
	e = find (world, classname, "monster_knight");
	while (e)
	{
		if (e.qx_stalk_mk2 == 2 && e.health > 0)
			n = n + 1;
		e = find (e, classname, "monster_knight");
	}
	e = find (world, classname, "qx_revive");
	while (e)
	{
		if (e.qx_stalk_mk2 == 2)
			n = n + 1;
		e = find (e, classname, "qx_revive");
	}
	return n;
};

// past zero, LAP 3 on: the Cyber Delta's slot (every 30 s, 6 at most) and the
// Stalkers' (every 2 s, 10 at most), all of them unleashed
void(entity p) QX_RogueUnleashed =
{
	if (time > qx_rogue_delta_next)
	{
		qx_rogue_delta_next = time + QX_ROGUE_DELTA_EVERY;
		if (QX_RogueBigStalkers () >= QX_UNLEASHED_BIG_MAX || QX_RogueStalkers () >= QX_UNLEASHED_MAX)
			qx_rogue_delta_next = time + 5;
		else
		{
			qx_stalk_mk2_call = 2;
			if (QX_RogueStalkerIn (p))
				QX_Center (p, "!!! THE STALKER -- UNLEASHED !!!\n\nknock it down, then the LEFT HAND", "", "", "");
			else
				qx_rogue_delta_next = time + 1;		// (no room: in a second)
			qx_stalk_mk2_call = 0;
		}
	}
	if (time > qx_rogue_jks_next)
	{
		qx_rogue_jks_next = time + QX_UNLEASHED_EVERY;
		if (QX_RogueStalkers () < QX_UNLEASHED_MAX - 1)		// (room kept for a big one)
		{
			qx_stalk_mk2_call = 1;
			QX_RogueStalkerIn (p);
			qx_stalk_mk2_call = 0;
		}
	}
};

// ---------------------------------------------------------------- THE FINAL DUEL (LAP 3, past zero)
// Man to man: the axe and the left hand only. Jet into a Stalker (a burst,
// then straight at it) and it's down; the left hand ends it. QX_FINAL_COUNT
// of them, QX_FINAL_AT_ONCE at most, the last one the big one. All down:
// CLEARED -- no LAP 4. MEGA is unlocked, the TRUE JKS trophy, and the run ends.
void(entity p) QX_RogueFinalStart =
{
	qx_rogue_final = 1;
	qx_final_in = 0;
	qx_final_down = 0;
	qx_final_won = 0;
	qx_rogue_jks_next = time + 6;
	if (!p.qx_hasjet)
		p.qx_hasjet = 1;		// (no jetpack: no duel -- here's one)
	QX_RogueWeapons (p);		// (the axe, now)
	QX_Center (p, "10:00\n\nTHE FINAL DUEL\n\nthe AXE and the LEFT HAND only\njet into them: they go down", "", "", "");
	QX_Msg (p, "TURBO: THE FINAL DUEL -- axe and left hand. Jet into a Stalker to knock it down, the left hand ends it.\n", "", "", "");
};

// (every frame of the duel) your jet burst into a Stalker: down it goes
void(entity p) QX_RogueFinalRam =
{
	local entity e;
	local vector d;

	if (p.qx_jet_ram < time || p.health <= 0)
		return;
	e = find (world, classname, "monster_knight");
	while (e)
	{
		if (e.qx_stalker && e.health > 0 && !e.qx_stalk_down)
		{
			d = e.origin - p.origin;
			// the last Stalker sees you coming: it jets aside
			if (e.qx_final == 2)
			if (vlen (d) < 260 && vlen (d) >= 90)
			if (time > e.qx_last_dodge)
			{
				e.qx_last_dodge = time + 1.2;
				if (random () < QX_LAST_DODGE)
				{
					makevectors (p.v_angle);
					if (random () < 0.5)
						e.velocity = v_right * 750 + '0 0 220';
					else
						e.velocity = v_right * -750 + '0 0 220';
					e.flags = e.flags - (e.flags & FL_ONGROUND);
					sound (e, CHAN_BODY, "hknight/attack1.wav", 1, ATTN_NORM);
					particle (e.origin - '0 0 24', '0 0 -150', 230, 40);
				}
			}
			if (vlen (d) < 90)
			{
				p.qx_jet_ram = 0;
				sound (e, CHAN_WEAPON, "zombie/z_hit.wav", 1, ATTN_NORM);
				particle (e.origin + '0 0 16', '0 0 0', 75, 60);
				d = normalize (d);
				p.velocity = d * -300 + '0 0 250';		// (and you bounce off)
				if (e.qx_final == 2)
				{	// the last one: three slams for a fall
					e.qx_last_rams = e.qx_last_rams + 1;
					if (e.qx_last_rams < QX_LAST_RAMS)
					{
						e.velocity = d * 400 + '0 0 200';	// (it staggers)
						e.flags = e.flags - (e.flags & FL_ONGROUND);
						QX_Center (p, "JET SLAM ", ftos (e.qx_last_rams), " / 3", "");
						return;
					}
					e.qx_last_rams = 0;
					qx_last_slam = TRUE;
				}
				T_Damage (e, p, world, e.max_health * (QX_STALKER_DOWN + 0.05));	// (from the world: no Quad on it -- a knock, not a kill)
				qx_last_slam = FALSE;
				if (e.qx_stalk_down > time)
					QX_Center (p, "JET SLAM -- IT'S DOWN\n\nTHE LEFT HAND!", "", "", "");
				return;
			}
		}
		e = find (e, classname, "monster_knight");
	}
};

void(entity p) QX_RogueFinal =
{
	local float kind;

	if (qx_final_won)
	{
		if (time > qx_final_end)
		{	// the run ends here, CLEARED (its card)
			qx_rogue_final = 0;
			qx_rogue_victory = 1;
			p.qx_rb_lotus = 0;
			p.qx_rb_ls_until = 0;
			T_Damage (p, world, world, 50000);
		}
		return;
	}
	QX_RogueFinalRam (p);
	if (qx_final_in >= QX_FINAL_COUNT)
	if (QX_RogueFinalLeft () == 0)
	{	// all sent in, none left (however they went): CLEARED
		qx_final_down = QX_FINAL_COUNT - 1;
		QX_RogueFinalKill (world);
		return;
	}
	if (time < qx_rogue_jks_next)
		return;
	qx_rogue_jks_next = time + QX_UNLEASHED_EVERY;
	if (qx_final_in >= QX_FINAL_COUNT)
		return;
	if (QX_RogueFinalLeft () >= QX_FINAL_AT_ONCE)
		return;
	kind = 1;
	if (qx_final_in == QX_FINAL_COUNT - 1)
		kind = 2;			// the last one: the big one
	qx_stalk_mk2_call = kind;
	if (QX_RogueStalkerIn (p))
	{
		qx_final_in = qx_final_in + 1;
		if (kind == 2)
		{
			qx_maptrack = QX_LAST_TRACK;		// its march, to the end
			QX_PlayTrack (qx_maptrack);
			QX_Center (p, "!!! THE LAST STALKER !!!\n\nthree jet slams to drop it\nit gets up again -- end it", "", "", "");
		}
	}
	else
		qx_rogue_jks_next = time + 1;
	qx_stalk_mk2_call = 0;
};

// the duel's Stalkers about (and on their way through a slipgate)
float() QX_RogueFinalLeft =
{
	local entity e;
	local float n;

	n = 0;
	e = find (world, classname, "monster_knight");
	while (e)
	{
		if (e.qx_final && e.health > 0)
			n = n + 1;
		e = find (e, classname, "monster_knight");
	}
	e = find (world, classname, "qx_revive");
	while (e)
	{
		if (e.qx_stalker && e.qx_stalk_mk2)
			n = n + 1;
		e = find (e, classname, "qx_revive");
	}
	return n;
};

// (QX_TurboKill) a Stalker of the final duel ended
void(entity targ) QX_RogueFinalKill =
{
	local entity p;

	if (targ)
		targ.qx_final = 0;
	if (!qx_rogue_final || qx_final_won)
		return;
	p = QX_FindLivePlayer ();
	qx_final_down = qx_final_down + 1;
	if (qx_final_down < QX_FINAL_COUNT)
	{
		if (p)
			QX_Center (p, "STALKER DOWN\n\n", ftos (qx_final_down), " / 5", "");
		QX_MsgAll ("FINAL DUEL: Stalker down, ", ftos (qx_final_down), " of 5\n", "");
		return;
	}
	// all of them: CLEARED
	qx_final_won = 1;
	qx_final_end = time + 6;
	qx_turbo_score = qx_turbo_score + 50000;
	sound (world, CHAN_AUTO, "qx/achieve.wav", 1, ATTN_NONE);
	QX_CenterAll ("!!!!!!!!!!!!!!!!!!!!\n\nQ X   M E   T U R B O\n\nC L E A R E D\n\n", "the last Stalker is down\n\nMEGA is open", "\n\n!!!!!!!!!!!!!!!!!!!!", "");
	QX_MsgAll ("TURBO: CLEARED -- the final duel won. MEGA unlocked.\n", "", "", "");
	if (!cvar ("qx_cheated"))
		cvar_set ("qx_me_mega", "1");		// MEGA unlocked (QX ME menu)
	QX_Ach2 (QX_A2_TRUEJKS, "True JKS", "Win TURBO's final duel: the axe and the left hand");
};

// ---------------------------------------------------------------- the QUAD CHALLENGE
// (the Quad for good is yours: a Quad picked up means nothing -- so it calls
// a Stalker. Hold out QX_CHAL_TIME s and it leaves: a bonus (the menu). Knock
// it down and end it with the left hand: a LOTUS, and the bonus as well.
// Only before zero, one at a time.)
void(entity p) QX_RogueChallenge =
{
	local float t;

	if (qx_chal_until)
		return;				// one at a time
	t = time - qx_turbo_t0;			// (this lap's clock: the run's would be past zero for good from LAP 2)
	if (t >= QX_ROGUE_END || qx_rogue_lapmenu)
		return;				// (past zero: the Stalkers come anyway)
	qx_stalk_chal_call = 1;
	if (!QX_RogueStalkerIn (p))
	{
		qx_stalk_chal_call = 0;
		return;				// (no room for one: no challenge)
	}
	qx_stalk_chal_call = 0;
	qx_chal_until = time + QX_CHAL_TIME;
	qx_chal_won = 0;
	sound (world, CHAN_AUTO, "weapons/lstart.wav", 1, ATTN_NONE);
	QX_Center (p, "!!! QUAD CHALLENGE !!!\n\nhold out 20 seconds: a BONUS\nknock it down + the LEFT HAND: a LOTUS too", "", "", "");
	QX_Msg (p, "QUAD CHALLENGE: a Stalker is coming for you\n", "", "", "");
};

// (QX_TurboKill) the challenger ended
void(entity targ) QX_RogueChalDown =
{
	local entity p;

	targ.qx_stalk_chal = 0;
	p = QX_FindLivePlayer ();
	if (!p || !qx_chal_until)
		return;				// (a challenger left over from an earlier lap: nothing)
	qx_chal_until = 0;
	p.qx_rb_lotus = p.qx_rb_lotus + 1;
	sound (p, CHAN_ITEM, "qx/achieve.wav", 1, ATTN_NONE);
	QX_Msg (p, "QUAD CHALLENGE: the challenger is down -- LOTUS (survive once)\n", "", "", "");
	if (cvar ("qx_bonus_pick") == 0)
		QX_Center (p, "CHALLENGER DOWN\n\nLOTUS (survive once)\nand a BONUS", "", "", "");
	QX_RogueOffer (p, "LOTUS + A BONUS");
};

// (every frame) held out: the challenger goes, the bonus comes
void(entity p) QX_RogueChalThink =
{
	local entity e;

	if (!qx_chal_until || time < qx_chal_until)
		return;
	if (qx_rogue_offer)
		return;				// (a menu up already: after it)
	qx_chal_until = 0;
	e = find (world, classname, "monster_knight");
	while (e)
	{
		if (e.qx_stalk_chal && e.health > 0)
		{	// its time is up: back through the slipgate
			spawn_tfog (e.origin);
			e.qx_stalk_chal = 0;
			e.qx_stalker = 0;
			e.takedamage = DAMAGE_NO;
			e.solid = SOLID_NOT;
			e.flags = e.flags - (e.flags & FL_MONSTER);
			e.model = string_null;
			e.think = SUB_Remove;
			e.nextthink = time + 0.1;
		}
		e = find (e, classname, "monster_knight");
	}
	sound (p, CHAN_ITEM, "qx/achieve.wav", 1, ATTN_NONE);
	QX_Msg (p, "QUAD CHALLENGE: you held out\n", "", "", "");
	if (cvar ("qx_bonus_pick") == 0)
		QX_Center (p, "YOU HELD OUT\n\nthe challenger leaves\na BONUS", "", "", "");
	QX_RogueOffer (p, "HELD OUT (THE CHALLENGE)");
};

void(entity p, float t) QX_RogueThink =
{
	QX_RogueWeapons (p);
	QX_CenterHoldThink ();
	if (qx_rogue_offer)
		QX_RogueOfferThink (p);
	else if (qx_rogue_picks > 0)
	{	// (started on LAP 2: the bonuses to begin with, one menu after another)
		qx_rogue_picks = qx_rogue_picks - 1;
		if (qx_rogue_picks >= 4)		QX_RogueOffer (p, "STARTING BONUS 1 / 5");
		else if (qx_rogue_picks == 3)	QX_RogueOffer (p, "STARTING BONUS 2 / 5");
		else if (qx_rogue_picks == 2)	QX_RogueOffer (p, "STARTING BONUS 3 / 5");
		else if (qx_rogue_picks == 1)	QX_RogueOffer (p, "STARTING BONUS 4 / 5");
		else							QX_RogueOffer (p, "STARTING BONUS 5 / 5");
	}
	if (qx_turbo_t0 == time)
		return;		// (a lap just began: t is the old lap's -- past zero, it cleared the new lap at once, and no horde came)
	if (p.qx_rb_regen)
	if (p.health > 0 && p.health < p.max_health)
	{	// (the REGEN bonus)
		p.health = p.health + p.qx_rb_regen * frametime;
		if (p.health > p.max_health)
			p.health = p.max_health;
	}

	if (qx_rogue_jks_wait)
		QX_RogueStalkerTag ();
	QX_RogueChalThink (p);

	if (t < QX_ROGUE_END)
	{
		if (t >= QX_ROGUE_RUSH)
		if (!qx_rogue_rushed)
		{
			qx_rogue_rushed = 1;
			sound (world, CHAN_AUTO, "weapons/lstart.wav", 1, ATTN_NONE);
			if (qx_rogue_lap >= 3)
				QX_Center (p, "!!! FINAL RUSH !!!\n\nhold out till zero", "", "", "");	// (no Delta Team from LAP 3: the Stalkers' turn, at zero)
			else
			{
				// Delta Team's song, and Delta Team drops in (no reason. they just do)
				qx_maptrack = QX_ENDER_TRACK;		// track12, to the end of the run
				QX_PlayTrack (qx_maptrack);
				QX_DeltaArrive ();
				QX_Center (p, "!!! FINAL RUSH !!!\n\n!! DELTA TEAM !!\nno reason. they just showed up\n\nhold out till zero", "", "", "");
			}
		}
		if (t >= qx_rogue_next)
		{
			if (qx_rogue_next == QX_ROGUE_JKS_AT)
			{
				if (!QX_RogueStalkerIn (p))
					return;		// (no room: next frame)
				qx_rogue_jks_wait = 1;
				sound (world, CHAN_AUTO, "weapons/lstart.wav", 1, ATTN_NONE);
				QX_Center (p, "!! BOSS !!\n\nthe JET KNIGHT STALKER\nand two of its scouts\n\nin pieces, it leaves you the Quad", "", "", "");
			}
			else if (qx_rogue_next == QX_ROGUE_FIEND_AT)
			{
				if (!QX_RogueBossIn (p, 9))
					return;		// (no room: next frame)
			}
			else
			{
				if (!QX_RogueBossIn (p, qx_rogue_wave + 1))
					return;
				qx_rogue_wave = qx_rogue_wave + 1;
			}
			qx_rogue_next = qx_rogue_next + QX_ROGUE_EVERY;
		}
		return;
	}

	// past zero
	if (!qx_rogue_cleared)
	{
		qx_rogue_cleared = 1;
		qx_turbo_score = qx_turbo_score + 10000;
		if (qx_rogue_lap == 1)
		if (!cvar ("qx_cheated"))
		if (!cvar ("qx_me_turbo_lap2"))
		{	// the first lap cleared: from now on TURBO can start from LAP 2
			cvar_set ("qx_me_turbo_lap2", "1");
			QX_Msg (p, "TURBO: you can start from LAP 2 now (QX ME > TURBO)\n", "", "", "");
		}
		sound (world, CHAN_AUTO, "qx/achieve.wav", 1, ATTN_NONE);
		QX_RogueWipe (p);			// the whole field in pieces, as in Vampire Survivors
		if (qx_rogue_lap >= 3)
		{
			qx_maptrack = QX_STALKER_TRACK;		// the Stalker's theme, to the end of the run
			QX_PlayTrack (qx_maptrack);
			QX_RogueFinalStart (p);
		}
		else
			QX_Center (p, "10:00\n\nRUN CLEARED\n\nthe CYBER DELTA is coming\nand more of them", "", "", "");
		QX_Msg (p, "TURBO: 10:00 survived. RUN CLEARED. Now see how long you last.\n", "", "", "");
		qx_turbo_next = time + 5;		// (the horde stays away now: only Deltas and Stalkers)
		qx_rogue_delta_next = time + 4;		// the first Cyber Delta, in a moment
		qx_rogue_jks_next = time + 10;
		return;
	}
	if (qx_rogue_final)
	{	// LAP 3: the final duel
		QX_RogueFinal (p);
		return;
	}
	if (qx_rogue_lap >= 3)
	{	// (a later lap, should there be one: the Stalker unleashed, no Cyber Deltas)
		QX_RogueUnleashed (p);
		return;
	}
	if (time > qx_rogue_delta_next)
	{
		qx_rogue_delta_next = time + QX_ROGUE_DELTA_EVERY;
		if (QX_RogueDeltas () >= 6)
			qx_rogue_delta_next = time + 5;
		else if (!QX_RogueDelta (p))
			qx_rogue_delta_next = time + 1;		// (no room: in a second)
	}
	if (time > qx_rogue_jks_next)
	{
		qx_rogue_jks_next = time + QX_ROGUE_JKS_EVERY;
		if (QX_RogueStalkers () < QX_ROGUE_JKS_MAX)
			QX_RogueStalkerIn (p);
	}
};

// ---------------------------------------------------------------- impulse 163
// every entity wearing progs/lavaball.mdl: who threw it, how it moves, what
// it'll do next and when -- to find the ones hanging in the air for good
void() QX_LavaReport =
{
	local entity e;
	local float n;

	n = 0;
	e = nextent (world);
	while (e)
	{
		if (e.model == "progs/lavaball.mdl")
		{
			n = n + 1;
			sprint (self, "LAVA "); sprint (self, e.classname);
			sprint (self, " at "); sprint (self, vtos (e.origin));
			sprint (self, " by "); sprint (self, e.owner.classname);
			if (e.owner.health <= 0) sprint (self, "(dead)");
			sprint (self, " mt "); sprint (self, ftos (e.movetype));
			sprint (self, " so "); sprint (self, ftos (e.solid));
			if (e.flags & FL_ONGROUND) sprint (self, " ONGROUND");
			sprint (self, " v "); sprint (self, ftos (vlen (e.velocity)));
			sprint (self, "\n   think ");
			if (e.think == HomeThink) sprint (self, "HomeThink");
			else if (e.think == CyberLavaBurst) sprint (self, "CyberLavaBurst");
			else if (e.think == CyberLavaBit) sprint (self, "CyberLavaBit");
			else if (e.think == MGrenadeExplode) sprint (self, "MGrenadeExplode");
			else if (e.think == QOgreGrenadeExplode2) sprint (self, "QOgreGrenadeExplode2");
			else if (e.think == QOgreGrenadeExplode) sprint (self, "QOgreGrenadeExplode");
			else if (e.think == QOgreNukeExplode) sprint (self, "QOgreNukeExplode");
			else if (e.think == fire_fly) sprint (self, "fire_fly");
			else if (e.think == SUB_Remove) sprint (self, "SUB_Remove");
			else if (e.think == SUB_Null) sprint (self, "SUB_Null");
			else if (!e.think) sprint (self, "NONE");
			else sprint (self, "other");
			sprint (self, " in "); sprint (self, ftos (e.nextthink - time));
			if (e.nextthink <= 0) sprint (self, " (never)");
			if (!e.touch) sprint (self, "  no touch");
			sprint (self, "\n");
		}
		e = nextent (e);
	}
	sprint (self, "LAVA: "); sprint (self, ftos (n)); sprint (self, " on the map\n");
};

// ---------------------------------------------------------------- variant caps / the Stalker vs the Cyber Delta
float(string c) QX_RogueCountClass =
{
	local entity e;
	local float n;

	n = 0;
	e = find (world, classname, c);
	while (e)
	{
		if (e.health > 0)
			n = n + 1;
		e = find (e, classname, c);
	}
	return n;
};

float(string m) QX_RogueCountModel =
{
	local entity e;
	local float n;

	n = 0;
	e = nextent (world);
	while (e)
	{
		if (e.flags & FL_MONSTER)
		if (e.health > 0)
		if (e.model == m)
			n = n + 1;
		e = nextent (e);
	}
	return n;
};

// (QX_AIRun, self = a Stalker) LAP 2 on: a Cyber Delta in sight within
// 1500, and it goes for that instead of you (TRUE: it changed its mind)
float() QX_StalkerHuntDelta =
{
	local entity e, best;
	local float d, bestd;

	if (!qx_rogue || qx_rogue_lap < 2)
		return FALSE;
	if (qx_rogue_feud < QX_ROGUE_FEUD_HITS)
		return FALSE;			// (no feud yet: you're the one it wants)
	if (self.enemy.qx_rogue_delta && self.enemy.health > 0)
		return FALSE;			// (at it already)
	if (time < self.qx_stalk_hunt)
		return FALSE;
	self.qx_stalk_hunt = time + 1;
	best = world;
	bestd = 1500;
	e = find (world, classname, "monster_cyber");
	while (e)
	{
		if (e.qx_rogue_delta && e.health > 0)
		{
			d = vlen (e.origin - self.origin);
			if (d < bestd)
			if (visible (e))
			{
				best = e;
				bestd = d;
			}
		}
		e = find (e, classname, "monster_cyber");
	}
	if (!best)
		return FALSE;
	self.qx_stalk_beam = 0;
	self.enemy = best;
	self.goalentity = best;
	return TRUE;
};

// ---------------------------------------------------------------- impulse 164
// straight to the final duel: LAP 3, the Quad for good, 5 seconds to 10:00
void() QX_FinalTest =
{
	if (!qx_rogue || !qx_turbo_t0 || qx_turbo_over || time < qx_turbo_t0)
	{
		sprint (self, "FINAL DUEL TEST: in a TURBO run only\n");
		return;
	}
	qx_rogue_lap = 3;
	qx_rogue_quad = 1;
	qx_rogue_rushed = 1;			// (no FINAL RUSH banner)
	qx_rogue_cleared = 0;
	qx_rogue_final = 0;
	qx_final_won = 0;
	qx_rogue_next = QX_ROGUE_END + 9999;	// (no more bosses on the way)
	qx_turbo_t0 = time - (QX_ROGUE_END - 5);
	localcmd ("qx_cheat\n");
	sprint (self, "FINAL DUEL TEST: LAP 3, 10:00 in 5 seconds (no record for this run)\n");
};

// (impulse 165) try TURBO LAP 3's arms (EXQ's last ones): LAP 3 now, the 4, 5 and 7
// yours, ammo full (no record for this run)
void() QX_Lap3Test =
{
	if (!qx_rogue || !qx_turbo_t0 || qx_turbo_over || time < qx_turbo_t0)
	{
		sprint (self, "LAP 3 ARMS TEST: in a TURBO run only\n");
		return;
	}
	qx_rogue_lap = 3;
	qx_rogue_wmask = qx_rogue_wmask | IT_NAILGUN | IT_SUPER_NAILGUN | IT_ROCKET_LAUNCHER;
	self.items = self.items | IT_NAILGUN | IT_SUPER_NAILGUN | IT_ROCKET_LAUNCHER;
	self.ammo_nails = 200;
	self.ammo_rockets = 100;
	self.ammo_cells = 100;
	W_SetCurrentAmmo ();
	localcmd ("qx_cheat\n");
	sprint (self, "LAP 3 ARMS TEST: LAP 3, the 4, 5 and 7 yours (no record for this run)\n");
};

// (impulse 166) try TURBO LAP 3 with the BFG yours (the Banes come thick):
// LAP 3 at 9:00, the BFG, no more bosses (no record for this run)
void() QX_BaneTest =
{
	if (!qx_rogue || !qx_turbo_t0 || qx_turbo_over || time < qx_turbo_t0)
	{
		sprint (self, "BANE TEST: in a TURBO run only\n");
		return;
	}
	qx_rogue_lap = 3;
	qx_rogue_quad = 1;
	qx_rogue_rushed = 1;			// (no FINAL RUSH banner)
	qx_rogue_cleared = 0;
	qx_rogue_final = 0;
	qx_rogue_next = QX_ROGUE_END + 9999;	// (no more bosses on the way)
	qx_turbo_t0 = time - (QX_ROGUE_END - 60);	// (9:00: a minute to the final duel)
	qx_rogue_bfg = 1;
	QX_EnderBFG (self);
	stuffcmd (self, "bf\n");
	localcmd ("qx_cheat\n");
	sprint (self, "BANE TEST: LAP 3 at 9:00, the BFG yours -- the Banes come thick (no record for this run)\n");
};

// (T_Damage) LAP 2 on: a Cyber Delta's rocket or ball hit a Stalker. Five
// of those, and every Stalker turns on the Cyber Deltas
void() QX_RogueFeudHit =
{
	local entity e;

	qx_rogue_feud = qx_rogue_feud + 1;
	if (qx_rogue_feud < QX_ROGUE_FEUD_HITS)
		return;
	sound (world, CHAN_AUTO, "knight/sword2.wav", 1, ATTN_NONE);
	QX_CenterHold ("IT'S PAIN!\n\n", "CYBER DELTA SHALL DIE!");	// (it stays up a while)
	QX_MsgAll ("Stalker: It's pain! Cyber Delta shall die!\n", "", "", "");
	e = find (world, classname, "monster_knight");
	while (e)
	{
		if (e.qx_stalker)
			e.qx_stalk_hunt = 0;	// (all of them, at once)
		e = find (e, classname, "monster_knight");
	}
};
