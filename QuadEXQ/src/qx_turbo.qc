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

float	qx_turbo_t0;		// when the run started (0: not yet)
float	qx_turbo_next;		// the next time the horde comes in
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

void() info_qx_horde = {};		// a spot the horde comes in at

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
	if (!qx_turbo)
		return;
	qx_turbo_t0 = 0;
	qx_turbo_over = 0;
	qx_turbo_kills = 0;
	qx_turbo_score = 0;
	qx_maptrack = QX_BOSS_MUSIC_TRACK;	// the boss theme, the whole run (the map says so too: "sounds" "1")
	QX_TurboPrecache ();
};

// what comes in, by the run's clock (seconds): the later, the worse
string(float t) QX_TurboPick =
{
	local float r, n;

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
	if (r < 1)  return "monster_dog";
	if (r < 2)  return "monster_army";
	if (r < 3)  return "monster_knight";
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
		{
			if (m.solid == SOLID_SLIDEBOX || m.solid == SOLID_BBOX)
				ok = FALSE;
			m = m.chain;
		}
		if (ok)
			return best;
	}
	return world;
};

// one of the horde, in through a slipgate at spot s, straight for you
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
	t = time - qx_turbo_t0;
	pts = 10 + floor (targ.max_health / 2);
	pts = floor (pts * (1 + t / 120));
	qx_turbo_kills = qx_turbo_kills + 1;
	qx_turbo_score = qx_turbo_score + pts;
};

// every frame (QX_StartFrame)
void() QX_TurboThink =
{
	local entity p, s, m;
	local float t, cap, every, burst, n;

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
		QX_ArenaItems ();			// the pickups come back, as in deathmatch
		QX_PlayTrack (QX_BOSS_MUSIC_TRACK);	// track01, the boss theme
		QX_Center (p, "QX TURBO ME\n\nthe horde is coming\nhow long can you last?", "", "", "");
		sound (world, CHAN_AUTO, "weapons/lstart.wav", 1, ATTN_NONE);
		return;
	}
	if (time < qx_turbo_t0)
		return;
	t = time - qx_turbo_t0;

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
					n = n + 1;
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

	// the horde: more on the field and sooner, the longer you last
	cap = 10 + floor (t / 5);
	if (cap > 90)
		cap = 90;
	every = 2.4 - t / 90;
	if (every < 0.4)
		every = 0.4;
	burst = 1 + floor (t / 75);
	if (burst > 5)
		burst = 5;
	if (time >= qx_turbo_next)
	{
		qx_turbo_next = time + every;
		while (burst > 0 && qx_turbo_alive < cap)
		{
			s = QX_TurboSpot (p);
			if (!s)
				break;
			QX_TurboSpawn (s, p);
			qx_turbo_alive = qx_turbo_alive + 1;
			burst = burst - 1;
		}
	}

	if (time > qx_turbo_tell)
	{
		qx_turbo_tell = time + 30;
		qx_sprint4 (p, "TURBO  ", "", "", "");
		QX_TurboTime (p, t);
		qx_sprint4 (p, "   kills ", ftos (qx_turbo_kills), "   score ", ftos (qx_turbo_score));
		qx_sprint4 (p, "\n", "", "", "");
	}
};

// you died (QX_PlayerDied, self = you): the run is over
void() QX_TurboDied =
{
	local float t, best, rec;

	if (qx_turbo_over)
		return;
	if (!qx_turbo_t0 || time < qx_turbo_t0)
		t = 0;
	else
		t = time - qx_turbo_t0;
	qx_turbo_over = time;
	rec = !cvar ("qx_cheated");
	best = cvar ("qx_turbo_best");
	if (rec)
	{
		if (qx_turbo_score > best)
			cvar_set ("qx_turbo_best", ftos (qx_turbo_score));
		if (t > cvar ("qx_turbo_besttime"))
			cvar_set ("qx_turbo_besttime", ftos (floor (t)));
	}

	if (rec && qx_turbo_score > best && qx_turbo_score > 0)
		qx_cprint8 (self, "RUN OVER\n\nNEW BEST!\n\nSCORE ", ftos (qx_turbo_score), "\nkills ", ftos (qx_turbo_kills),
			"   seconds ", ftos (floor (t)), "\n\nFIRE: go again", "");
	else
		qx_cprint8 (self, "RUN OVER\n\nSCORE ", ftos (qx_turbo_score), "   best ", ftos (cvar ("qx_turbo_best")),
			"\nkills ", ftos (qx_turbo_kills), "   seconds ", ftos (floor (t)));
	qx_sprint4 (self, "QX TURBO ME: ", "", "", "");
	QX_TurboTime (self, t);
	qx_sprint4 (self, "   kills ", ftos (qx_turbo_kills), "   score ", ftos (qx_turbo_score));
	if (!rec)
		qx_sprint4 (self, "   (cheats used: no record)", "", "", "");
	qx_sprint4 (self, "\n", "", "", "");

	QX_LB ();
	QX_LS ("    QX TURBO ME  seconds ");
	QX_LN (floor (t));
	QX_LS ("  kills ");
	QX_LN (qx_turbo_kills);
	QX_LS ("  score ");
	QX_LN (qx_turbo_score);
	if (!rec)
		QX_LS ("  (cheats used)");
	QX_LE ();
};
