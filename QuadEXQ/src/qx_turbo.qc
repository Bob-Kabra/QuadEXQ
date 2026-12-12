/*
QX TURBO ME (QuadEXQ Mega Edition): the endless horde.

maps/qxturbo.bsp is one big field floating over the abyss. The horde comes in
through slipgates at its info_qx_horde spots -- more of them, faster, and worse
ones as the clock runs -- and never stops. Every kill scores (more the longer
you last); one death and the run is over: your time, kills and score, the best
kept in qx_turbo_best / qx_turbo_besttime (QX engine), and FIRE to go again.

The field's pickups come back as in deathmatch (the duel's QX_DuelArmorThink),
corpses are cleared away after a while, and none of the campaign's business
(checkpoints, PlayerSkill, Rune Hunter calls) happens here.
*/

void(entity client, string s1, string s2, string s3, string s4, string s5, string s6, string s7, string s8) qx_sprint8 = #24;

float	qx_turbo_t0;		// when the run (TURBO: this lap) started (0: not yet)
float	qx_turbo_tbase;		// (TURBO) the run's time before this lap
float	qx_turbo_next;		// the next time the horde comes in
float	qx_turbo_made, qx_turbo_nospot;	// (the log, every 30 s) the horde: in, and turned back for want of a free spot
float	qx_turbo_kills;
float	qx_turbo_score;
float	qx_turbo_over;		// the run is over (you died): its time
float	qx_turbo_tell;		// the next status line
float	qx_turbo_scan;		// the next look over the field (corpses, pickups)
float	qx_turbo_alive;		// the horde on the field, at the last look
.float	qx_turbo_dead;		// (a corpse) when it died: cleared away later

float	QX_TURBO_WAIT		= 4;	// the first wave this long after you come in
float	QX_TURBO_CORPSE		= 12;	// corpses go after this long
float	QX_TURBO_NEAR		= 520;	// nothing comes in closer than this to you

void() info_qx_horde = {};

// QX ME ROGUE (qx_rogue.qc)
void() QX_RogueWorld;
void() QX_RogueStart;
float(float t) QX_RogueHordeT;
void(entity p, float t) QX_RogueThink;
void(entity targ) QX_RogueBossDown;
void() QX_RogueDeltaDown;
void(entity m) QX_RogueBodyGone;
.float	qx_turbo_horde;		// one of the horde (QX_TurboSpawn)
float	qx_rogue_cashout;	// (ROGUE) you picked END THE RUN
float	qx_rogue_cleared;	// (ROGUE) past 10:00
float	qx_rogue_won;		// (ROGUE) weapon bosses down
.float	qx_rogue_boss;		// (ROGUE) a boss: 1..7 the weapon bosses, 8 the Stalker, 9 the BFG fiend
float	qx_turbo_clock;		// the HUD clock's last second (qx_me_clock)

// the clock at the top of the screen (the QX engine draws qx_me_clock):
// CLASSIC counts up, TURBO down from 10:00 and on into the red
void(float t) QX_TurboClock =
{
	local float mn, sc, v;
	local string m, z;

	if (qx_rogue)
		v = ceil (600 - t);		// 10:00 (QX_ROGUE_END) down to 0:00, then -0:01 ...
	else
		v = floor (t);
	if (v == qx_turbo_clock)
		return;
	qx_turbo_clock = v;
	m = "";
	if (v < 0)
	{
		m = "-";
		v = 0 - v;
	}
	mn = floor (v / 60);
	sc = v - mn * 60;
	z = "";
	if (sc < 10)
		z = "0";
	localcmd ("qx_me_clock \"");
	localcmd (m);
	localcmd (ftos (mn));
	localcmd (":");
	localcmd (z);
	localcmd (ftos (sc));
	localcmd ("\"\n");
};		// a spot the horde comes in at

// every monster the horde may bring, put through its spawn function once at
// worldspawn (precaches only work then) and taken away again
void() QX_TurboPrecache =
{
	local entity e, oself;
	local float i;
	local string c;

	i = 0;
	while (i < 15)
	{
		if (i == 0) c = "monster_dog";
		else if (i == 1) c = "monster_army";
		else if (i == 2) c = "monster_knight";
		else if (i == 3) c = "monster_wizard";
		else if (i == 4) c = "monster_enforcer";
		else if (i == 5) c = "monster_ogre";
		else if (i == 6) c = "monster_zombie";
		else if (i == 7) c = "monster_demon1";
		else if (i == 8) c = "monster_tarbaby";
		else if (i == 9) c = "monster_hell_knight";
		else if (i == 10) c = "monster_shalrath";
		else if (i == 11) c = "monster_shambler";
		else if (i == 12) c = "monster_ogre_marksman";
		else if (i == 13) c = "monster_enforcertank";
		else c = "monster_superwizard";
		e = spawn ();
		e.classname = c;
		oself = self;
		self = e;
		QX_CallSpawn (c);
		self = oself;
		remove (e);
		i = i + 1;
	}
};

// worldspawn: is this QX TURBO ME?
void() QX_TurboWorld =
{
	qx_turbo = (mapname == "qxturbo");
	qx_turbo_clock = -99999;
	if (!qx_turbo)
	{
		qx_rogue = FALSE;
		cvar_set ("qx_me_clock", "");	// (no clock off the field)
		cvar_set ("qx_me_kills", "");
		return;
	}
	qx_turbo_t0 = 0;
	qx_turbo_over = 0;
	qx_turbo_kills = 0;
	qx_turbo_score = 0;
	QX_TurboPrecache ();
	QX_RogueWorld ();
	if (qx_rogue_from2)
		qx_maptrack = QX_TURBO_LAP2_TRACK;	// TURBO from LAP 2: lap 2's
	else if (qx_rogue)
		qx_maptrack = QX_TURBO_MUSIC_TRACK;	// TURBO: its own theme
	else
		qx_maptrack = QX_CLASSIC_MUSIC_TRACK;	// CLASSIC: its own theme
	QX_TurboClock (0);
	cvar_set ("qx_me_kills", "0");
	localcmd ("qx_statcard clear\n");	// (the last run's card)
};

// what comes in, by the run's clock (seconds): the later, the worse
string(float t) QX_TurboPick =
{
	local float r, n;

	t = QX_RogueHordeT (t);		// (ROGUE: slower to get worse)
	if (QX_BaneTime ())
	if (random () < QX_BFG_BANE_KNIGHTS)
		return "monster_hell_knight";	// (LAP 3, the BFG yours: the Banes come thick -- hknight.qc)
	n = 3;					// dog, grunt, knight from the start
	if (t > 30)  n = 4;		// + scrag
	if (t > 45)  n = 5;		// + enforcer
	if (t > 60)  n = 7;		// + ogre, zombie
	if (t > 90)  n = 8;		// + fiend
	if (t > 120) n = 10;	// + spawn, death knight
	if (t > 150) n = 11;	// + vore
	if (t > 210) n = 12;	// + shambler
	if (t > 270) n = 15;	// + marksman ogre, tank enforcer, super scrag
	r = floor (random () * n);
	if (qx_rogue)
	if (r >= 8 && r < 9)
		r = floor (random () * 8);	// (TURBO: no Spawn -- one of the others)
	if (r < 1)  return "monster_dog";
	if (r < 2)  return "monster_army";
	if (r < 3)
	{
		if (qx_rogue && qx_rogue_won < 2)
		{	// (TURBO: no knights till you have the nailgun)
			if (random () < 0.5)
				return "monster_dog";
			return "monster_army";
		}
		return "monster_knight";
	}
	if (r < 4)  return "monster_wizard";
	if (r < 5)  return "monster_enforcer";
	if (r < 6)  return "monster_ogre";
	if (r < 7)  return "monster_zombie";
	if (r < 8)  return "monster_demon1";
	if (r < 9)  return "monster_tarbaby";
	if (r < 10) return "monster_hell_knight";
	if (r < 11) return "monster_shalrath";
	if (r < 12) return "monster_shambler";
	if (r < 13) return "monster_ogre_marksman";
	if (r < 14) return "monster_enforcertank";
	return "monster_superwizard";
};

// a spot to come in at: not too close to you, not on top of one already there
entity(entity p) QX_TurboSpot =
{
	local entity s, best, m;
	local float n, k, tries, ok;

	n = 0;
	s = find (world, classname, "info_qx_horde");
	while (s)
	{
		n = n + 1;
		s = find (s, classname, "info_qx_horde");
	}
	if (!n)
		return world;
	tries = 0;
	while (tries < 10)
	{
		tries = tries + 1;
		best = find (world, classname, "info_qx_horde");
		k = floor (random () * n);
		while (k > 0)
		{
			best = find (best, classname, "info_qx_horde");
			k = k - 1;
		}
		if (vlen (best.origin - p.origin) < QX_TURBO_NEAR)
			continue;
		ok = TRUE;
		m = findradius (best.origin, 64);
		while (m)
		{	// (one of the horde there: it gets telefragged, QX_TurboSpawn. You,
			// or a boss, a scout, a Stalker, a Delta: another spot)
			if (m.solid == SOLID_SLIDEBOX || m.solid == SOLID_BBOX)
			if (!(m.flags & FL_MONSTER) || !m.qx_turbo_horde || m.health <= 0)
				ok = FALSE;
			m = m.chain;
		}
		if (ok)
			return best;
	}
	return world;
};

// one of the horde, in through a slipgate at spot s, straight for you
// one of the horde just came in on top of others of the horde: they're
// telefragged, as in deathmatch (only the horde's own: never you, never a
// boss, a scout, a Stalker or a Delta -- QX_TurboSpot keeps clear of those)
void(entity m) QX_TurboTelefrag =
{
	local entity e;

	e = findradius (m.origin, 160);
	while (e)
	{
		if (e != m)
		if (e.flags & FL_MONSTER)
		if (e.qx_turbo_horde)
		if (e.health > 0)
		if (e.absmin_x < m.absmax_x && e.absmax_x > m.absmin_x)
		if (e.absmin_y < m.absmax_y && e.absmax_y > m.absmin_y)
		if (e.absmin_z < m.absmax_z && e.absmax_z > m.absmin_z)
			T_Damage (e, m, m, 50000);
		e = e.chain;
	}
};

void(entity s, entity p) QX_TurboSpawn =
{
	local entity m, oself;
	local float ok;
	local string c;

	c = QX_TurboPick (time - qx_turbo_t0);
	m = spawn ();
	m.classname = c;
	setorigin (m, s.origin + '0 0 8');
	m.angles_y = vectoyaw (p.origin - s.origin);
	m.qx_hunt = 1;
	m.qx_turbo_horde = 1;		// (counts against the horde's cap)
	oself = self;
	self = m;
	qx_respawning = TRUE;		// (precaches were done at worldspawn)
	ok = QX_CallSpawn (c);
	qx_respawning = FALSE;
	self = oself;
	if (!ok)
	{
		remove (m);
		return;
	}
	spawn_tfog (m.origin);
	QX_TurboTelefrag (m);
};

// m:ss
void(entity p, float t) QX_TurboTime =
{
	local float mn, sc;

	mn = floor (t / 60);
	sc = floor (t - mn * 60);
	if (sc < 10)
		qx_sprint4 (p, ftos (mn), ":0", ftos (sc), "");
	else
		qx_sprint4 (p, ftos (mn), ":", ftos (sc), "");
};

// a kill (QX_OnKilled): it scores, more the longer the run has gone
void(entity targ) QX_TurboKill =
{
	local float t, pts;

	if (!qx_turbo || !qx_turbo_t0 || qx_turbo_over)
		return;
	if (!(targ.flags & FL_MONSTER))
		return;
	t = qx_turbo_tbase + time - qx_turbo_t0;	// (the whole run's time)
	pts = 10 + floor (targ.max_health / 2);
	pts = floor (pts * (1 + t / 120));
	qx_turbo_kills = qx_turbo_kills + 1;
	cvar_set ("qx_me_kills", ftos (qx_turbo_kills));	// (the HUD, under the clock)
	qx_turbo_score = qx_turbo_score + pts;
	if (qx_rogue && targ.qx_rogue_boss)
	{
		QX_RogueBossDown (targ);
		targ.qx_rogue_boss = 0;
		QX_RogueBodyGone (targ);
	}
	if (qx_rogue && targ.qx_final)
		QX_RogueFinalKill (targ);		// the final duel: one more down
	if (qx_rogue && targ.qx_stalk_chal)
		QX_RogueChalDown (targ);		// the Quad challenger, ended with the left hand: a LOTUS
	if (qx_rogue && targ.qx_rogue_delta)
	{	// a Cyber Delta down: lap 2? go on? or call it a run?
		targ.qx_rogue_delta = 0;
		QX_RogueBodyGone (targ);
		QX_RogueDeltaDown ();
	}
};

// every frame (QX_StartFrame)
void() QX_TurboThink =
{
	local entity p, s, m;
	local float t, th, cap, every, burst, n;

	if (!qx_turbo || qx_turbo_over)
		return;
	p = QX_FindLivePlayer ();
	if (!p)
		return;
	if (!qx_turbo_t0)
	{	// in: the field is yours for a few seconds
		qx_turbo_t0 = time + QX_TURBO_WAIT;
		qx_turbo_next = qx_turbo_t0;
		qx_turbo_tell = qx_turbo_t0 + 30;
		if (qx_rogue)
			QX_RogueStart ();		// (no weapons lying around: the bosses bring them)
		QX_ArenaItems ();			// the pickups come back, as in deathmatch
		QX_PlayTrack (qx_maptrack);		// each mode its own theme (CLASSIC track15, TURBO track14)
		if (qx_rogue_from2)
		{
			QX_Center (p, "QX ME  TURBO  LAP 2\n\nPlayerSkill 100\nthe Quad for good\n5 bonuses and a jetpack", "", "", "");
			qx_rogue_picks = QX_ROGUE_FROM2_PICKS;		// (one menu after another, from the next frame)
			if (p.qx_hasjet < QX_ROGUE_FROM2_JET)
				p.qx_hasjet = QX_ROGUE_FROM2_JET;
		}
		else if (qx_rogue)
			QX_Center (p, "QX ME  TURBO\n\na boss every 60 seconds\nkill it for a new weapon\n\nlast 10:00", "", "", "");
		else
			QX_Center (p, "QX ME  CLASSIC\n\nthe horde is coming\nhow long can you last?", "", "", "");
		sound (world, CHAN_AUTO, "weapons/lstart.wav", 1, ATTN_NONE);
		return;
	}
	if (time < qx_turbo_t0)
	{
		if (qx_rogue)
			QX_RogueThink (p, 0);	// (what you may hold, from the first frame)
		return;
	}
	t = time - qx_turbo_t0;
	QX_TurboClock (t);
	if (qx_rogue)
		QX_RogueThink (p, t);
	if (qx_turbo_t0 == time)
		return;		// (a TURBO lap just began: next frame, on the new clock)

	if (time > qx_turbo_scan)
	{	// a look over the field: who's still standing, corpses away, pickups back
		qx_turbo_scan = time + 0.5;
		n = 0;
		m = nextent (world);
		while (m)
		{
			if (m.flags & FL_MONSTER)
			{
				if (m.health > 0)
				{
					if (m.qx_turbo_horde || !qx_rogue)
						n = n + 1;	// (TURBO: the horde's own -- bosses, scouts, Stalkers, Deltas don't block it)
				}
				else if (!m.qx_turbo_dead)
					m.qx_turbo_dead = time;
				else if (time > m.qx_turbo_dead + QX_TURBO_CORPSE)
				{
					s = m;
					m = nextent (m);
					remove (s);
					continue;
				}
			}
			m = nextent (m);
		}
		qx_turbo_alive = n;
		QX_DuelArmorThink ();
	}

	// (TURBO past zero: no horde -- the Cyber Deltas and the Stalkers are
	// plenty, and with the horde on top the engine ran out of room)
	if (qx_rogue && qx_rogue_cleared)
		return;

	// the horde: more on the field and sooner, the longer you last
	// (TURBO: on a slower clock, and held to 60 until 10:00)
	th = t;
	if (qx_rogue)
		th = t / 2;
	cap = 10 + floor (th / 5);
	if (cap > 90)
		cap = 90;
	if (qx_rogue && !qx_rogue_cleared && cap > 60)
		cap = 60;
	every = 2.4 - th / 90;
	if (every < 0.4)
		every = 0.4;
	burst = 1 + floor (th / 75);
	if (burst > 5)
		burst = 5;
	if (qx_rogue && !qx_rogue_cleared && t >= QX_ROGUE_RUSH)
	{	// TURBO 9:30 to 10:00: the rush, every kind, as many as fast as it goes
		cap = 90;
		every = 0.25;
		burst = 6;
	}
	if (time >= qx_turbo_next)
	{
		qx_turbo_next = time + every;
		while (burst > 0 && qx_turbo_alive < cap)
		{
			s = QX_TurboSpot (p);
			if (!s)
			{
				qx_turbo_nospot = qx_turbo_nospot + 1;
				break;
			}
			QX_TurboSpawn (s, p);
			qx_turbo_made = qx_turbo_made + 1;
			qx_turbo_alive = qx_turbo_alive + 1;
			burst = burst - 1;
		}
	}

	if (time > qx_turbo_tell)
	{
		qx_turbo_tell = time + 30;
		if (qx_rogue)
			qx_sprint4 (p, "TURBO  ", "", "", "");
		else
			qx_sprint4 (p, "CLASSIC  ", "", "", "");
		QX_TurboTime (p, t);
		qx_sprint4 (p, "   kills ", ftos (qx_turbo_kills), "   score ", ftos (qx_turbo_score));
		qx_sprint4 (p, "\n", "", "", "");
		QX_LB ();		// (the log: how the horde is doing -- is it holding back?)
		QX_LS ("    horde at ");
		QX_LT (t);
		QX_LS ("   alive ");
		QX_LN (qx_turbo_alive);
		QX_LS (" / ");
		QX_LN (cap);
		QX_LS ("   in 30 s: came in ");
		QX_LN (qx_turbo_made);
		QX_LS (", no free spot ");
		QX_LN (qx_turbo_nospot);
		QX_LE ();
		qx_turbo_made = 0;
		qx_turbo_nospot = 0;
	}
};

// who killed you (the run's log and card)
string(entity p) QX_TurboKiller =
{
	if (qx_rogue_victory)
		return "nobody. YOU WON";
	if (qx_rogue_cashout)
		return "your own choice";
	if (p.qx_st_lastatk == p)
		return "yourself";
	if (p.qx_st_lastclass == "" || p.qx_st_lastclass == "worldspawn" || p.qx_st_lastclass == "trigger_hurt")
		return "the abyss";
	return p.qx_st_lastclass;
};

// what the card says when you go down (picked at random -- the sillier the better)
string() QX_TurboDeathLine =
{
	local float r;

	if (qx_rogue_victory)
		return "QX ME TURBO -- CLEARED!";
	if (qx_rogue_cashout)
	{	// (you picked END THE RUN)
		r = floor (random () * 3);
		if (r < 1)	return "CASHED OUT. GIBBED ANYWAY.";
		if (r < 2)	return "YOU WALKED AWAY. IN PIECES.";
		return "SEE YOU NEXT RUN";
	}
	if (qx_rogue && qx_rogue_cleared)
	{	// (past zero: you won, and then you didn't)
		r = floor (random () * 4);
		if (r < 1)	return "CLEARED. THEN GIBBED.";
		if (r < 2)	return "OVERTIME IS HARD";
		if (r < 3)	return "THE DELTA SAYS HI";
		return "TOO MANY STALKERS";
	}
	r = floor (random () * 11);
	if (r < 1)	return "THE END?";
	if (r < 2)	return "QUAD LACK ISSUE?";
	if (r < 3)	return "NO QUAD, NO GLORY";
	if (r < 4)	return "GIBBED. AGAIN.";
	if (r < 5)	return "NOT ENOUGH ROCKETS";
	if (r < 6)	return "RAGE QUIT LOADING...";
	if (r < 7)	return "SHUB SAYS HI";
	if (r < 8)	return "OOPS, ALL GRUNTS";
	if (r < 9)	return "TRY STRAFE JUMPING";
	if (r < 10)	return "INSERT COIN";
	return "RESPAWN, COWARD";
};

// the run's card (the QX engine draws it while you're dead: qx_statcard):
// score, time, kills, and each weapon's time / damage / kills / DPS
void() QX_TurboCardRows;

void(float t, float rec, float newbest, float best) QX_TurboCard =
{

	localcmd ("qx_statcard clear\n");
	QX_CB ("score"); QX_LN (qx_turbo_score); QX_CE ();

	QX_CB ("text");
	if (qx_rogue)
		QX_LS ("QX ME TURBO   ");
	else
		QX_LS ("QX ME CLASSIC   ");
	QX_LS (QX_TurboDeathLine ());
	QX_CE ();

	QX_CB ("text");
	if (qx_rogue_lap > 1)
	{
		QX_LS ("LAP "); QX_LN (qx_rogue_lap); QX_LS ("   ");
	}
	QX_LS ("TIME "); QX_LT (t);
	QX_LS ("   KILLS "); QX_LN (qx_turbo_kills);
	if (!newbest)
	{
		QX_LS ("   BEST "); QX_LN (best);
	}
	QX_CE ();

	QX_CB ("text");
	QX_LS ("KILLED BY ");
	QX_LS (QX_TurboKiller (self));
	if (self.qx_st_lastboss)
		QX_LS (" (BOSS)");
	else if (self.qx_st_lastelite)
		QX_LS (" (ELITE)");
	QX_CE ();

	QX_CB ("text");
	if (newbest)
		QX_LS ("*NEW BEST!   FIRE: go again");
	else if (!rec)
		QX_LS ("CHEATS USED - NO RECORD   FIRE: go again");
	else
		QX_LS ("FIRE: go again");
	QX_CE ();

	QX_TurboCardRows ();
};

// the card's weapon table: each weapon's time / damage / kills / DPS
void() QX_TurboCardRows =
{
	local entity e;
	local float i, ft;

	QX_CB ("row"); QX_LS ("WEAPON|TIME|DMG|KILL|DPS"); QX_CE ();
	i = 1;
	while (i <= 13)
	{
		e = qx_ws_list;
		while (e)
		{
			if (e.qx_ws_id == i)
			if (e.qx_ws_held >= 1 || e.qx_ws_dmg > 0)
			{
				ft = e.qx_ws_fire;
				if (ft < 1)
					ft = 1;
				QX_CB ("row");
				QX_LS (QX_WName (i)); QX_LS ("|");
				QX_LT (e.qx_ws_held); QX_LS ("|");
				QX_LN (e.qx_ws_dmg); QX_LS ("|");
				QX_LN (e.qx_ws_kills); QX_LS ("|");
				QX_LN (e.qx_ws_dmg / ft);
				QX_CE ();
			}
			e = e.enemy;
		}
		i = i + 1;
	}
};

// (a test: impulse 160) the clock 2 minutes on -- the run sets no record
void() QX_TurboSkip =
{
	if (!qx_turbo || qx_turbo_over || !qx_turbo_t0 || time < qx_turbo_t0)
		return;
	qx_turbo_t0 = qx_turbo_t0 - 120;
	localcmd ("qx_cheat\n");
	sprint (self, "QX ME test: the clock 2 minutes on (no record for this run)\n");
};

// you died (QX_PlayerDied, self = you): the run is over
void() QX_TurboDied =
{
	local float t, best, rec;
	local string cb, ct, mode, over;

	if (qx_turbo_over)
		return;
	if (!qx_turbo_t0 || time < qx_turbo_t0)
		t = 0;
	else
		t = qx_turbo_tbase + time - qx_turbo_t0;	// (the whole run, every lap)
	qx_turbo_over = time;
	rec = !cvar ("qx_cheated");
	if (qx_rogue)
	{	// (ROGUE keeps its own records)
		cb = "qx_me_turbo_best";
		ct = "qx_me_turbo_besttime";
		mode = "QX ME TURBO: ";
	}
	else
	{
		cb = "qx_turbo_best";
		ct = "qx_turbo_besttime";
		mode = "QX ME CLASSIC: ";
	}
	best = cvar (cb);
	if (rec)
	{
		if (qx_turbo_score > best)
			cvar_set (cb, ftos (qx_turbo_score));
		if (t > cvar (ct))
			cvar_set (ct, ftos (floor (t)));
	}
	over = "RUN OVER\n\n";
	if (qx_rogue && qx_rogue_cleared)
		over = "RUN CLEARED\n\n";

	if (qx_newengine)
	{	// the QX engine shows the run's card (weapons and all): no centerprint over it
		centerprint (self, "");
		QX_TurboCard (t, rec, rec && qx_turbo_score > best && qx_turbo_score > 0, cvar (cb));
	}
	else if (rec && qx_turbo_score > best && qx_turbo_score > 0)
		qx_cprint8 (self, over, "NEW BEST!\n\nSCORE ", ftos (qx_turbo_score), "\nkills ", ftos (qx_turbo_kills),
			"   seconds ", ftos (floor (t)), "\n\nFIRE: go again");
	else
		qx_cprint8 (self, over, "SCORE ", ftos (qx_turbo_score), "   best ", ftos (cvar (cb)),
			"\nkills ", ftos (qx_turbo_kills), "");
	qx_sprint4 (self, mode, "", "", "");
	QX_TurboTime (self, t);
	qx_sprint4 (self, "   kills ", ftos (qx_turbo_kills), "   score ", ftos (qx_turbo_score));
	if (!rec)
		qx_sprint4 (self, "   (cheats used: no record)", "", "", "");
	qx_sprint4 (self, "\n", "", "", "");

	QX_LB ();
	QX_LS ("    ");
	QX_LS (mode);
	QX_LS (" seconds ");
	QX_LN (floor (t));
	QX_LS ("  kills ");
	QX_LN (qx_turbo_kills);
	QX_LS ("  score ");
	QX_LN (qx_turbo_score);
	if (!rec)
		QX_LS ("  (cheats used)");
	QX_LE ();
	QX_LB ();				// who did it, and how hard
	QX_LS ("      killed by ");
	QX_LS (QX_TurboKiller (self));
	if (self.qx_st_lastboss)
		QX_LS (" (boss)");
	else if (self.qx_st_lastelite)
		QX_LS (" (elite)");
	QX_LS ("   last hit ");
	QX_LN (self.qx_st_lastdmg);
	QX_LS (" on ");
	QX_LN (self.qx_st_lasthp);
	QX_LS (" health   armor ");
	QX_LN (self.armorvalue);
	QX_LE ();
};
