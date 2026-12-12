/*
==============================================================================
QuadEXQ core definitions  (compiled right after defs.qc)

  PlayerSkill   : grows with kills + survival time, drops on death.
                  Scales enemy HP / damage / speed / AI tricks.
  Adrenaline    : fills when enemies are near. Player move + attack speed
                  up to 300%  (Quad Damage = fixed 400%).
  Modern aim    : no autoaim except NG / SNG / LG, movement spread.
  Smart enemies : dodging, jet knights, revenants, elites.
==============================================================================
*/

// ------------------------------------------------------------- tunables
float	QX_SKILL_MAX		= 100;
float	qx_exq_skill;			// Quake / EXQ skill 0..3 = PlayerSkill / 32, fixed for the map (re-rolled after a death)
float(float ps) QX_ExqSkillFor;
.float	qx_leaphit;			// Blarg: this leap has already bitten
.float	qx_leap_next;			// Blarg: no new leap before this time
.float	qx_counted;
.entity	qx_goalitem;			// Rune Hunter: the pickup it is running for
.float	qx_seek_until;
.float	qx_seek_next;
float() QX_HunterItems;			// already in total_monsters
float() QX_HunterPortal;		// the Rune Hunter takes a teleporter to follow you
float	qx_skill_deaths;		// qx_mapdeaths when it was last worked out
float	QX_BASE_SKILL		= 1;	// EXQ's own skill-based behaviour is frozen at Normal
float	QX_START_PER_SKILL	= 20;	// starting PlayerSkill = menu skill x this (E0 N20 H40 NM60)
float	QX_SKILL_MINRATE	= 0.05;	// gain rate floor near the top (gain x (100-skill)/100, never below this)
float	QX_SKILL_HURT		= 0.05;	// PlayerSkill lost per point of damage taken from enemies (100 dmg = -5)
float	QX_BOSS_HP		= 2;	// map boss: extra HP on top of elite
float	QX_BOSS_MUSIC_TRACK	= 1;	// music/track01.mp3 (or CD track) while fighting the boss
float	QX_ROGUE_BFG_RATE	= 1.5;	// QX ME TURBO: the BFG fires this often (was 3.5)
float	QX_ROGUE_RUSH		= 570;	// QX ME TURBO 9:30: the rush -- every kind out, the horde at full tilt till zero
float	QX_ROGUE_SKILL		= 50;	// QX ME TURBO's PlayerSkill, the whole run (yours isn't touched) ...
float	QX_ROGUE_SKILL2		= 100;	// ... and from lap 2 on
float	qx_rogue_skill;			// (QX ME TURBO) the PlayerSkill it's held at now
float	QX_TURBO_MUSIC_TRACK	= 14;	// music/track14.mp3: QX ME TURBO's theme
float	QX_TURBO_LAP2_TRACK	= 13;	// music/track13.mp3: QX ME TURBO, lap 2 on
float	QX_CLASSIC_MUSIC_TRACK	= 15;	// music/track15.mp3: QX ME CLASSIC's theme
float	QX_STALKER_TRACK	= 16;	// music/track16.mp3: the Stalker's theme (TURBO LAP 3 on, past zero: UNLEASHED)
// (track16: MEGA -- for later)
float	QX_BOSS_MUSIC_RANGE	= 500;	// (unused: the boss music now starts when the boss spots you)
float	QX_SCOUTS		= 2;	// scouts escorting each map boss (squad of 3)
float	QX_SKILL_DEATH		= 20;	// PlayerSkill lost on death
float	QX_SKILL_TIME		= 20;	// seconds alive per +1 PlayerSkill
float	QX_ADREN_RANGE		= 700;	// enemies within this range raise adrenaline
float	QX_ADREN_GAIN		= 0;	// gauge gain per nearby enemy per 0.2s tick (0 = off: gauge comes from hits & kills)
float	QX_ADREN_IDLE		= 1;	// gauge loss per 0.2s tick while not being hit (=5/sec)
float	QX_ADREN_GRACE		= 2;	// seconds after a hit before the idle drain starts
float	QX_REGEN_DELAY		= 5;	// seconds without firing / getting hurt before health regenerates (old EXQ)
float	QX_REGEN_CAP		= 60;	// regenerates up to this much health
float	QX_REGEN_RATE		= 5;	// HP per second (doubled below 20 HP)
float	QX_ADREN_HURT		= 0.3;	// gauge gained per point of damage taken from enemies (30 dmg = +9)
float	QX_ADREN_DECAY		= 2;	// gauge loss per 0.2s tick with no enemy near (=10/sec)
float	QX_ADREN_KILL		= 20;	// gauge gained per kill
float	QX_ADREN_MIN		= 20;	// gauge never drops below this while alive
float	QX_ADREN_SIGHT		= 3;	// gauge per 0.2s tick for each Shambler / Vore / Cyberdemon / demon2 you can SEE (Vore Lord x2)
float	QX_ADREN_SIGHT_MIN	= 50;	// ... and the gauge floor while one is in sight (50 = 200%)
float	QX_ADREN_SHUB_MIN	= 100;	// Shub-Niggurath in sight: the gauge floor (100 = 300%)
float	QX_SLOW_START		= 1.5;	// adrenaline 150%: world starts to slow
float	QX_SLOW_MIN		= 0.5;	// adrenaline 300%: world at half speed
float	QX_QUAD_TIMESCALE	= 0.4;	// Quad Damage (400%): world speed
float	QX_JET_MAX		= 9;	// jetpack stages (one per jetpack found): 1-3 add a half-power
								// burst (yellow), 4-6 bring bursts 1-3 to full power (orange),
								// 7-9 turn bursts 1-3 red (no more thrust: it's red, that's all)
float	QX_JET_STALKER	= 3;	// a Stalker's jetpack: this many stages at once
float	QX_JET_SLOTS	= 3;	// air-jump jet bursts per airtime, at most
float	QX_JET_UP		= 300;	// upward kick per full-power burst (half power: half of it)
float	qx_elec_hit;			// T_Damage: this hit is lightning (LightningDamage, the BFG's chain)
.float	qx_jetbrk;				// the last time lightning broke a jetpack stage
void(entity p) QX_JetBreak;		// lightning with no armor left: a jetpack stage lost
float	QX_SNG_HOMING_SKILL	= 50;	// super nails home in above this PlayerSkill
float	QX_SNG_DAMAGE		= 12;	// super nail damage, grows with PlayerSkill like every weapon (v0.3: 16 -> 12)
float	QX_SNG_FAST_SKILL	= 999;	// above this PlayerSkill the SNG fires every 0.05s (999 = never; was 50)
float	QX_SNG_SPEED		= 2000;	// super nail speed (classic 1000; engine cap sv_maxvelocity = 2000)
float	QX_SNG_TURN		= 0.15;	// homing steer strength per 0.05s (v0.3: 0.3 -> 0.15, gentler)
// ---- weapon ladder (single-target DPS at PlayerSkill 0, before QX_PLAYER_DMG_SCALE)
//   blaster 43 / shotgun 69 / SSG 149 / NG 110 / SNG 160 / GL 140 (+splash) / RL 305 / LG 300 / ION 200
float	QX_NG_DAMAGE		= 11;	// nail damage (vanilla 9) -> 110 DPS
float	QX_SSG_PELLETS		= 13;	// pellets per barrel, x4 dmg, 2 barrels -> 104 per shot
float	QX_ION_DAMAGE		= 20;	// per plasma ball, 4 per volley / 0.4s -> 200 DPS
float	QX_LG_PLASMA_SKILL	= 50;	// Thunderbolt bonus: above this PlayerSkill ...
float	QX_LG_PLASMA_ADREN	= 100;	// ... and at this adrenaline gauge (100 = 300%) ...
float	QX_LG_PLASMA_RATE	= 1;	// ... it also throws a plasma volley this often (real seconds), no cells (was 0.2)
.float	qx_lgplasma_next;
void() QX_LGPlasma;
float	QX_RL_SPEED		= 1500;	// rocket speed (vanilla 1000; EXQ gave 1500 only with the GL)
float	QX_RL_DIRECT		= 120;	// direct hit 120-140 + splash 120 (was 100-120)
float	QX_LG_DAMAGE		= 30;	// per 0.1s -> 300 DPS (vanilla)
float	QX_CLUSTER_CAP		= 32;	// bomblets ("cluster") in the air at once, at most: past it, a burst splits into fewer
// (every cluster burst, each bomblet) the air full of them: no more
float() QX_ClusterFull =
{
	local entity e;
	local float n;

	n = 0;
	e = find (world, classname, "cluster");
	while (e)
	{
		n = n + 1;
		if (n >= QX_CLUSTER_CAP)
			return TRUE;
		e = find (e, classname, "cluster");
	}
	return FALSE;
};
float	QX_GL_CLUSTERS		= 6;	// cluster bomblets when you also own the RL (EXQ: 30)
float	QX_GREN_CHAIN		= 80;	// grenade + Thunderbolt: first zap (was 370)
float	QX_GREN_CHAIN_FALLOFF	= 20;	// lost per jump -> 80, 60, 40, 20 (was -5)
float	QX_GREN_CHAIN_RANGE	= 350;	// how far it jumps (was 500)
float	QX_PLAYER_DMG_SCALE	= 1;	// player damage x(1 + this x PlayerSkill/100): matches enemy HP growth
float	QX_BLASTER_DAMAGE	= 15;	// blaster bolt (same as an Enforcer's laser)
float	QX_BLASTER_RATE		= 0.35;	// seconds between bolts
float	QX_BLASTER_SPEED	= 1000;
float	QX_MELEE_GAP		= 30;
float	QX_REV_WARN		= 3;	// seconds of "The slipgate is raging..." before a revenant comes back
float	QX_RESTART_HEALTH	= 100;
float	QX_SAVE_MIN_HEALTH	= 50;	// autosaves (= death checkpoints) only above this health, and only when calm	// after a death the map restarts with at least this much health (QuadEXQ engine)
float	QX_SELF_BLAST		= 0.5;
float	QX_NAIL_PIERCE		= 2;
float	QX_VORE_SPLITS		= 2;	// times one Vore family may split (EXQ: unlimited)	// nails / super nails vs armored knights (lord, bane, super hknight, aknight)	// your own explosions on yourself: x0.5 on top of Quake's x0.5 (= 1/4)
float	QX_DAIKON		= 0;	// 1 = keep EXQ's daikon monster (left out in v0.3)
float	QX_LIQ_LAVA		= 0.04;	// monsters in lava: share of full HP per 0.2s when fully under (20%/s)
float	QX_LIQ_SLIME		= 0.01;	// monsters in slime: 5%/s fully under (feet only = 1/3 of that)	// auto melee when the bounding-box gap is below this

// ------------------------------------------------------------- globals
float	qx_pskill;			// PlayerSkill 0..100 (shared, coop-friendly)
float	qx_lasttier;			// last announced skill tier (every 10)
float	qx_cvar_time;			// next time to mirror qx_pskill into cvar temp1
string	qx_skillvar;		// cvar holding PlayerSkill+1: qx_playerskill (QuadEXQ engine, archived) or temp1
float	qx_persist;			// TRUE on the QuadEXQ engine: PlayerSkill survives restarts via config.cfg
float	qx_skill_seen;		// menu skill when the map loaded (start map difficulty pads)
float	qx_autosave_at;		// pending autosave time (after a boss dies)
float	qx_timescale;		// current world speed (host_timescale), 1 = normal
float	qx_respawning;
entity	qx_boss;			// this map's boss (must die before the exit opens)
float	qx_boss_picked;
float	qx_bossmusic;		// TRUE while the boss theme is playing
float	qx_maptrack;		// the map's own CD/MP3 track (worldspawn "sounds")
float	qx_exitmsg_time;
float	qx_liq_time;			// next monster liquid check
float	qx_newengine;			// engine has qx_respawn / qx_autosave_ok (death checkpoints)
float	qx_safe_time;			// next autosave-safety check
float	qx_skill_written;
float	qx_duel;			// Rune Hunter duel running (qx_hunter.qc)
float	qx_duel_reload;
float	qx_duel_test;
float	QX_DUEL_ADREN_MIN	= 50;	// duel: adrenaline floor (50 = 200%, world at 0.8x)			// impulse 152 practice duel (no stakes)			// time to reload the start map after losing a rune		// PlayerSkill + 1 this game last wrote to the cvar
float	qx_liq_type;			// CONTENT_LAVA / CONTENT_SLIME found by QX_LiquidLevel

// map report (qx_stats.qc): this run of the current map
float	qx_st_init, qx_st_t0, qx_st_skill0, qx_st_slow, qx_st_dealt, qx_st_taken;
float	qx_st_bosst, qx_st_kills, qx_st_points, qx_st_elites, qx_st_scouts, qx_st_jets;
float	qx_st_ended, qx_st_endt, qx_st_score;
string	qx_st_bossname;
.entity	qx_st_lastatk;		// who hurt this player last
.string	qx_st_lastclass;
.float	qx_st_lastelite;
.float	qx_st_lastdmg;		// (QX ME log) the last hit: how much ...
.float	qx_st_lasthp;		// ... on how much health ...
.float	qx_st_lastboss;		// ... and was it a boss
.float	qx_st_cardtime;
.float	qx_liq_next;
.float	qx_splits;			// Vore family: splits used so far (on the root Vore)
.entity	qx_vroot;			// Vore: the map-placed Vore this one split from		// monster: next lava sizzle sound / boss message

// ------------------------------------------------------------- player fields
.float	qx_adren;			// adrenaline 0..100
.float	qx_amult;			// current speed multiplier (1..3, quad 4)
.float	qx_adren_tick;
.float	qx_adren_shown;		// last announced adrenaline step
.float	qx_vmul;			// velocity multiplier applied this frame (0 = none)
.float	qx_vride;	// bullet time: riding a moving lift, only the horizontal speed is boosted
.float	qx_nt_seen;			// last nextthink we already rescaled
.float	qx_af_seen;			// last attack_finished we already rescaled
.float	qx_alive_time;		// seconds alive since last +1 skill
.float	qx_kills;
.float	qx_life;			// homing nail lifetime
.float	qx_isboss;
.entity	qx_leader;			// scout: the squad leader it follows
.float	qx_isscout;
.float	qx_slot;			// scout: flank side (+1 / -1)
.float	qx_volley;			// leader: time it last opened fire
.float	qx_volley_seen;		// scout: last volley joined
.float	qx_lastaf;			// leader: last attack_finished seen
.float	qx_rage;
.float	qx_following;		// scout walking back to its leader			// scout whose leader died
.float	qx_hasjet;
// last values sent to the QuadEXQ engine HUD (STAT_QX_*)
.float	qx_hs_flags, qx_hs_adren, qx_hs_skill, qx_hs_time, qx_hs_jets, qx_hs_byaw, qx_hs_bdist, qx_hs_full;			// jetpack owned (from a jet knight's backpack), kept in parm10
.float	qx_lasthurt;
.float	qx_lastpain;		// time of any damage (regen delay)
.float	qx_regen_on;		// regen running (for the gasp sound)
.float	qx_lastfire;		// time the fire button was last held		// time an enemy last hurt this player
.float	qx_jets;			// air-jet bursts used this airtime
.float	qx_lgren;			// grenade carries a lightning charge (Thunderbolt owner)
.float	qx_meleeing;
.float	qx_melee_next;
.float	gravity;			// engine field (Mark V / QuakeSpasm): per-entity gravity			// kills this life

// ------------------------------------------------------------- monster fields
.string	qx_spawnclass;		// classname the spawn function was called with
.float	qx_init;			// variants rolled
.float	qx_basehp;			// HP before any PlayerSkill scaling
.float	qx_tier;			// skill tier the stats were synced to (+1)
.float	qx_hpmul;			// current HP multiplier applied
.float	qx_tempo;			// think-speed multiplier (1 = normal)
.float	qx_elite;			// bot-like super enemy
.float	qx_revenant;		// comes back after death
.float	qx_gen;			// how many times it already came back
.float	qx_hunt;			// respawned: go straight for the player
.float	qx_jet;			// jetpack knight
.float	qx_jet_next;
.float	qx_slam_next;			// your body slam hits this one again no sooner than this
.float	qx_jet_end;
.float	qx_charging;
.void(entity attacker, float damage) qx_savepain;
.float	qx_dodge_next;
.float	qx_dodging;
.float	qx_strafe_next;
.float	qx_cy_jets;				// Cyberdemon: jetpack jumps left in this jump
.float	qx_cy_lava;				// Cyberdemon: lob a lava-ball grenade on landing (after a BFG dodge)
.float	qx_cy_dodge_next;		// Cyberdemon: next BFG dodge allowed
.float	qx_cy_bolts;			// Cyberdemon: thunderbolts still to fire (one a frame)
.float	qx_nodeflect;			// a shot the Golden Left Hand can't swat (the Cyber Delta boss's rockets)
.float	qx_cy_jetlock;			// Cyberdemon: jetpack out until then (your BFG's lightning fried it)
.float	qx_cy_punch_next;		// Cyberdemon: next punch allowed
.float	qx_cy_cgn;				// Cyberdemon: chaingun bursts since the last one that hurt
.float	qx_cy_act_next;			// Cyberdemon: next move / dodge check while the fast chaingun runs
.float	qx_cy_stun;				// Cyberdemon: frozen until then (after its thunderbolts)
float	QX_CY_JETLOCK	= 4;	// seconds without the jetpack after a BFG zap
float	QX_CY_STUN		= 1.5;	// seconds frozen after its thunderbolts
.float	qx_announced;
.vector	qx_home;			// spawn origin   (revenant)
.vector	qx_homeang;		// spawn angles   (revenant)
.float	qx_homeflags;		// spawnflags     (revenant)

// ------------------------------------------------------------- precache wrappers
// Revenants re-run their spawn function in the middle of a level, where the
// engine forbids precache calls. Everything is already precached by then,
// so the wrappers simply skip the call while qx_respawning is set.
string(string s) precache_sound =
{
	if (!self.qx_spawnclass)
		self.qx_spawnclass = self.classname;
	if (qx_respawning)
		return s;
	return precache_sound_real (s);
};
string(string s) precache_model =
{
	if (!self.qx_spawnclass)
		self.qx_spawnclass = self.classname;
	if (qx_respawning)
		return s;
	return precache_model_real (s);
};
string(string s) precache_sound2 =
{
	if (!self.qx_spawnclass)
		self.qx_spawnclass = self.classname;
	if (qx_respawning)
		return s;
	return precache_sound2_real (s);
};
string(string s) precache_model2 =
{
	if (!self.qx_spawnclass)
		self.qx_spawnclass = self.classname;
	if (qx_respawning)
		return s;
	return precache_model2_real (s);
};

// multi-string print builtins (engine concatenates every argument)
void(entity client, string s1, string s2, string s3, string s4) qx_sprint4 = #24;
void(entity client, string s1, string s2, string s3, string s4) qx_cprint4 = #73;

// ------------------------------------------------------------- prototypes
void()	QX_AIHook;
float()	QX_AIRun;
void(entity targ, entity attacker) QX_OnKilled;
float(entity attacker, entity targ) QX_DamageMult;
void()	QX_PlayerPreBoost;
void()	QX_PlayerUnboost;
void()	QX_PlayerFrame;
void()	QX_PlayerSpawned;
void()	QX_PlayerDied;
void()	QX_StartFrame;
void()	QX_WorldSpawn;
void()	QX_ShowStatus;
void()	QX_AirJet;
void()	QX_GrenadeLightning;
float(entity p) QX_ExitBlocked;
void() QX_PickBoss;
void(entity boss) QX_SpawnScouts;
void() QX_ScoutHook;
void() QX_ScoutRun;
void(entity L) QX_LeaderDown;
float(string c) QX_CallSpawn;
void() QX_MakeElite;
void(entity m) QX_DropAmmo;
void(vector spot, string what) QX_RiftTell;
float(entity e) QX_Armored;
float(entity v) QX_VoreCanSplit;
void() QX_RiftCrackle;
void() QX_DuelThink;
void(entity targ, entity attacker) QX_HunterDown;
void() QX_HunterScored;
void() QX_DuelRespawn;
void() QX_DuelPractice;
void(entity parent, entity child) QX_VoreSplit;
void(entity targ, entity attacker, float take) QX_PlayerHurt;
void()	W_FireSuperNail;
// map report (qx_stats.qc)
void()	QX_StatStart;
void()	QX_StatTick;
void(entity attacker, entity inflictor, entity targ, float take) QX_StatHit;
void(entity targ, entity attacker, float take) QX_StatHurt;
void(entity targ, entity attacker) QX_StatKill;
void(float oldskill) QX_StatDeath;
void(entity p) QX_StatMapEnd;
float	qx_quadcheated;		// impulse 255 on this map: out the exit, QUAD CHEATER (and to bits)
void(entity p) QX_QuadCheater;
void()	QX_StatInterFrame;
void(float s) QX_SetTimescale;
void()	QX_AutoMelee;
void()	QX_TurboSkip;		// (test, impulse 160) the QX ME clock 2 minutes on
void()	QX_MeleeEnd;		// an auto swing / swat is over: the real weapon back
void(float v) QX_SetSkill;
float() QX_StartSkill;
void(float g) QX_GainSkill;
float() QX_GainRate;
vector(entity e) QX_ManualAim;
vector(entity e) QX_AutoAim;
float(entity e) QX_UsesAutoAim;
.float	qx_hs_duel;			// last duel score sent to the HUD
.float	qx_hs_quad;			// last Quad gauge sent to the HUD
float(string n) QX_HunterIdx;
string	qx_hunter_name;
entity	qx_hunter;
float	qx_duel_pf;
float	qx_duel_hf;
float	qx_arena;			// this map is a Rune Hunter arena (dm1 / dm6 / towersp)
float	qx_arena_go;			// leaving for the arena at this time
void() QX_ArenaInit;
void() QX_ArenaPractice;
float	qx_revenge_pending;		// died while the hunter holds a rune: revenge match on respawn
void() QX_RevengeGo;
void() QX_RevengeDecline;	// jump, not fire, after the call: no arena this time
void() QX_RevengeAsk;		// the call on screen (again every 1.5 s while you lie there)
void() QX_RevengeHint;		// after a rune is lost: play another episode for revenge
float() QX_ArenaCount;		// the QX Abyss arenas open for the real duels (6 more each time the game is beaten)
float	qx_revenge_ask;		// when to put it up again
.vector	qx_safe_org;		// last safe footing on this map (revenge / challenge comes back here)
.vector	qx_safe_ang;
.float	qx_safe_next;
.float	qx_back_prot;
.float	qx_delta;			// Delta team member 1..3 (an ally, qx_hunter.qc)
.entity	qx_chainfrom;			// BFG/plasma chain lightning: who fired it (no jumping to friends)
.float	qx_dl_lost;			// last time it saw what it was after
.float	qx_dl_look;			// next target search
float	qx_arena_title_at;
float	qx_back_ckpt_at;		// just back from the arena: write the checkpoint at this time
float	QX_DEFLECT_ADREN	= 100;	// adrenaline gauge for deflecting (100 = 300%; was 75 = 250%), or Quad
float	QX_DEFLECT_FRONT	= 0;	// only shots in front of you (cos of the half-angle: 0 = the front half)
float	QX_DEFLECT_RANGE	= 110;	// enemy shots this close get swatted back
float	QX_W_FIST		= -1;	// the Golden Left Hand, for the map report
.float	qx_deflect_msg;			// last "DEFLECT!" banner
float	qx_st_deflects;			// enemy shots swatted back on this map (map report)
void(float dash) QX_FireFist;
float	QX_EEL_DAMAGE		= 0.75;
float	QX_CELLS_MAX		= 200;	// cells you can carry (Quake: 100)
float	QX_EF_BLUE		= 64;	// blue glow (Mark V / FitzQuake engines): the quad look
float	QX_HUNTER_QUAD_TEMPO	= 2.5;	// a Rune Hunter on Quad moves and fires this much faster
.float	qx_tempo0;			// the hunter's own tempo (without the Quad)
float	QX_VORE_DEFLECT_RANGE	= 180;	// a Vore Lord swats your rockets / grenades / nails back from this close
float	QX_VORELORD_CHANCE	= 0.25;	// a Vore is a Vore Lord this often
float	QX_BUTTON_STEP		= 64;	// func_button spawnflag: shootable (health) and stepped on too (QX Abyss floor switches)
.entity	qx_hurt_by;			// the trigger_hurt that last hurt it (hurt_touch)
.float	qx_hurt_next;			// and when that one may hurt it again
.vector	qx_imins, qx_imaxs;
float	qx_turbo;			// this map is QX TURBO ME, the endless horde (qx_turbo.qc)
void() QX_AmmoClamp;
// The Mega Enforcer's and the Enforcer tank's shield (takedamage off while it's up)
// stops shots, not a slow blade: the axe, the left hand and a body slam go
// through (an old-fashioned blow, Holtzman-style). QX_ShieldThrough opens it
// for the blow (TRUE if it did), QX_ShieldBack shuts it again.
float(entity t) QX_ShieldThrough =
{
	if (t.takedamage || t.health <= 0 || !(t.flags & FL_MONSTER))
		return FALSE;
	if (t.classname != "monster_me" && t.classname != "monster_enforcertank")
		return FALSE;
	t.takedamage = DAMAGE_AIM;
	return TRUE;
};
void(entity t) QX_ShieldBack =
{
	if (t.health > 0 && t.takedamage == DAMAGE_AIM)
		t.takedamage = DAMAGE_NO;
};		// PlayerPostThink: within what you can carry
float	qx_rogue;			// QX ME ROGUE (qx_me_mode 1, qx_rogue.qc)
void(vector org, entity who) QX_RogueBFGStorm;	// (QX ME TURBO) the BFG ball: a bolt for everything in sight
.float	qx_rb_dmg;			// (QX ME TURBO bonus) +damage (0.15 = +15%)
.float	qx_rb_steal;			// (QX ME TURBO bonus) lifesteal (0.03 = 3% of the damage you do)
.float	qx_rb_regen;			// (QX ME TURBO bonus) HP a second
.float	qx_rb_lotus;		// (QX ME TURBO bonus) killing blows you live through, at 1
.float	qx_rb_ls_until;		// (QX ME TURBO) just lived through one: untouchable a moment
float	qx_rogue_bolt;			// (QX ME TURBO) the BFG's lightning is hitting just now (the Stalker: down, not out)
float	qx_rogue_lap;			// (QX ME TURBO) the lap (1, 2, ...)
float	qx_rogue_from2;			// (QX ME TURBO) this run started at LAP 2 (qx_me_mode 3)
float	qx_rogue_cyber;			// (QX ME ROGUE) monster_cyber may be the real Cyber Delta just now

// QuadEXQ: the Quad's rush wears off -- 400% when you take it, down to 300%
// as its last 30 seconds run out: the world's slowdown eases off with it
// (the damage stays x4). The HUD gauge shows it. QX ME TURBO's Quad for good
// stays at 400%.
float	QX_QUAD_TIME		= 30;
float	qx_rogue_quad;			// (QX ME TURBO) the Quad for good (qx_rogue.qc)
float(entity a) QX_QuadFrac =		// 1 fresh .. 0 gone
{
	local float f;

	if (qx_rogue && qx_rogue_quad && (a.flags & FL_CLIENT))
		return 1;
	f = (a.super_damage_finished - time) / QX_QUAD_TIME;
	if (f > 1)
		f = 1;
	if (f < 0)
		f = 0;
	return f;
};
void() QX_TurboWorld;		// worldspawn: is it?
void() QX_TurboThink;		// every frame: the horde
void(entity targ) QX_TurboKill;	// a kill scores
void() QX_TurboDied;		// you died: the run is over		// an item's box, for when a mover squashes it (QX_ItemSize)
float	QX_SCORE_SANE		= 100000000;	// a score cvar past this (or below 0) is reset: QX_ScoreSane
.float	qx_vorelord;			// a Vore Lord: blood red, swats your shots back
.float	qx_vore_swat;			// a Vore's next swat

// The Jet Knight Stalker: it comes for your Quad, out of a raging slipgate. A legendary
// knight in gold, and undead: only one hit big enough to take all its health
// at once ends it (in pieces) -- anything less, and it's back to full. A big
// hit knocks it down, and it gets back up. Swats your rockets and grenades
// back with its own Golden Left Hand, and its sword (or a jet charge) takes
// your Quad.
float	QX_DUEL_QUAD_WAIT	= 60;	// a duel's Quad shows up this long after the start
float	QX_STALKER_CHANCE	= 0.5;	// a Quad you pick up calls the Stalker this often (one at a time)
float	QX_STALKER_HP		= 360;	// x your damage growth: a Quad rocket's worth, more or less
float	QX_STALKER_DOWN		= 0.25;	// a hit this much of its health knocks it down
float	QX_STALKER_DOWN_SUM	= 400;	// .. and so does this much in all, like a Zombie (x your damage growth)
.float	qx_stalk_dmg;			// .. taken since it last got up
.float	qx_stalkswat;			// (a shot) swatted by the Stalker: the real Golden Left Hand -- no return
.float	qx_lefthand;			// (you) the Stalker's backpack: your Golden Left Hand is on, all this map
void() QX_StalkerPackDrop;
.float	qx_stalker;				// the Jet Knight Stalker
.float	qx_stalk_quad;			// .. with your Quad until then
.float	qx_stalk_lava;			// .. in lava until then: nothing hurts it (QX_MonsterLiquid)
.float	qx_stalk_down;			// .. down on the floor until then
.float	qx_stalk_msg;			// .. its next "UNYIELDING"
.float	qx_stalk_wind;			// .. winding up until then (long -- then three times as fast)
.float	qx_stalk_mode;			// .. for this: 1 sword, 2 a slash on the run, 3 the jet, 4 the beam
.float	qx_stalk_beam;			// .. its left hand's lightning on you until then
.float	qx_stalk_beam_next;		// .. and again no sooner than this
float	QX_STALKER_BEAM_PULL	= 260;	// the beam drags you in this fast (you run at 320: you can fight it)
float	QX_STALKER_WIND		= 0.8;	// its wind-up, in seconds: your window
// its look: progs/jks.mdl -- the knight, a Death Knight's size, the fallen hero's skin
void(float mode) QX_StalkerWind;
void(float n) QX_StalkerFlames;
void() QX_StalkerSwordSparks;
void() QX_StalkerMelee;
void() QX_StalkerMissile;
.float	qx_stalk_qseen;			// (you) this Quad has rolled for the Stalker already
void() QX_StalkerQuadCheck;
void(entity attacker, float take) QX_StalkerPain;
void() QX_StalkerDie;
void() QX_StalkerLie;
void() QX_StalkerRisen;
void(entity st, entity p) QX_StalkerSteal;
void() QX_StalkerTest;
void(entity p) QX_EnderStalker;
float() QX_StalkerAround;
float(entity p, float yaw, float dist) QX_StalkerSpotAt;
void(entity p, vector spot, float delay) QX_StalkerCall;
vector	qx_stalk_spot;
float	qx_stalk_clear;		// (QX_StalkerSpotAt) the whole way to the spot in clear sight: no pillar in between
void() QX_RiftWarn;
void() QX_VoreDeflect;
// (QX ME TURBO, LAP 3 on, past zero) the Stalker UNLEASHED: faster, it jumps
// your rockets (at you), it swats everything back, plasma down its beam --
// and nothing ends it but the Golden Left Hand while it's down
.float	qx_stalk_mk2;			// 1 unleashed, 2 .. and in a Cyber Delta's place (its kill: the lap menu)
.float	qx_stalk_dodge;			// .. its next look at your rockets
.float	qx_stalk_plasma;		// .. its next plasma volley down the beam
float	qx_stalk_fist;			// (QX_FireFist) the Golden Left Hand's punch is landing just now
float	qx_stalk_mk2_call;		// (QX_StalkerCall) the Stalker on its way comes unleashed (1 / 2)
// (QX ME TURBO LAP 3, past zero) THE FINAL DUEL: the axe and the left hand
// only; jet into a Stalker to knock it down, the left hand ends it. Down
// them all and the run is CLEARED (no LAP 4): MEGA unlocked, a trophy
float	qx_rogue_final;			// the final duel is on
// TURBO LAP 3 (not the final duel): EXQ's last arms -- the green phase bolts
// (4), the chaingun with green tracers (5), the main rocket and 4 homing (7)
float() QX_Lap3Arms =
{
	return (qx_rogue && qx_rogue_lap >= 3 && !qx_rogue_final);
};
float	qx_final_in;			// .. Stalkers sent in so far
float	qx_final_down;			// .. and ended
float	qx_final_won;			// .. all of them: CLEARED (the run ends at qx_final_end)
float	qx_final_end;
float	qx_rogue_victory;		// the run ended CLEARED (its card)
float	QX_FINAL_COUNT		= 5;	// Stalkers to end (the last one the big one)
// THE LAST STALKER (the duel's fifth): three jet slams to put it down (nothing
// else will), it gets up again from the left hand QX_LAST_RISES times, and it
// jets aside from your slams; its march on track17
float	QX_LAST_RAMS		= 3;	// jet slams to put it down
float	QX_LAST_RISES		= 3;	// times it gets up from the left hand (ended the time after)
float	QX_LAST_DODGE		= 0.6;	// your slam coming: it jets aside this often
float	QX_LAST_TRACK		= 17;	// music/track17.mp3: the last Stalker's march
.float	qx_last_rams;			// (the last Stalker) slams taken toward the next fall
.float	qx_last_rises;			// .. times it got up from the left hand
.float	qx_last_dodge;			// .. its next jet aside
float	QX_ROGUE_FROM2_PICKS	= 5;	// TURBO started on LAP 2: this many bonus picks to begin with
float	QX_ROGUE_FROM2_JET	= 3;	// ... and the jetpack at this stage at least
float	qx_rogue_picks;			// bonus picks still due (one menu after another)
float	QX_CENTER_HOLD		= 5;	// an important centerprint (QX_CenterHold) stays up this long
float	qx_cen_hold;			// ... till then nothing else gets the middle of the screen
float	qx_cen_hold_next;		// ... (sent again every second, as the engine's own fades)
string	qx_cen_hold_a, qx_cen_hold_b;	// ... what it says (constant strings only)
float	QX_ROGUE_FEUD_HITS	= 5;	// (LAP 2 on) Cyber Delta shots into Stalkers before they all turn on it
float	qx_rogue_feud;			// ... how many so far this lap
float	qx_last_slam;			// (QX_RogueFinalRam) the third slam is landing: down it may go
float	QX_FINAL_AT_ONCE	= 2;	// .. at most this many about at once
.float	qx_final;			// a Stalker of the final duel
.float	qx_jet_ram;			// (you) a jet burst just now: fly into a Stalker and it's down
float	QX_A2_TRUEJKS		= 2097152;	// (qx_ach2) the trophy
void(entity p) QX_RogueFinalStart;
void() QX_FinalTest;			// (impulse 164)
void(entity targ) QX_RogueFinalKill;
void() QX_RogueFeudHit;
void() QX_Lap3Test;		// (qx_rogue.qc, impulse 165)
void() QX_BaneTest;		// (qx_rogue.qc, impulse 166)
float() QX_RogueFinalLeft;
float	QX_UNLEASHED_EVERY	= 6;	// (LAP 3 past zero) an unleashed Stalker this often ..
float	QX_UNLEASHED_MAX	= 4;	// .. this many about at most (the big ones in a Cyber Delta's place included)
float	QX_UNLEASHED_BIG_MAX	= 2;	// .. of which the big ones
float	QX_STALKER_MK2_TEMPO	= 4;	// (the Stalker's 3)
float	QX_STALKER_DODGE_CHANCE	= 0.7;	// a rocket at it: it jumps it, at you, this often
float	QX_STALKER_PLASMA_EVERY	= 0.3;	// a plasma volley down the beam this often ..
float	QX_STALKER_PLASMA_N	= 2;	// .. this many balls (15 each, the Enforcer's)
float	QX_STALKER_FEINT_CHANCE	= 0.3;	// a fall this often is a feint: it lies there ..
float	QX_STALKER_FEINT_RANGE	= 140;	// .. and you come this close: up at once, the sword
.float	qx_stalk_feint;			// (the unleashed Stalker) this fall is a feint -- the left hand does nothing
void(float kind) QX_StalkerMk2;
// (QX ME TURBO) the QUAD CHALLENGE: the Quad for good already yours, a Quad
// picked up calls a Stalker -- hold out 20 s: a bonus; knock it down and end
// it with the left hand: a LOTUS too
.float	qx_stalk_chal;			// the challenger (down + the left hand ends it, like the unleashed one)
float	qx_stalk_chal_call;		// (QX_StalkerCall) the Stalker on its way is the challenger
float	qx_chal_until;			// the challenge is on till then (0: none)
float	qx_chal_won;			// .. the challenger went down for good
float	QX_CHAL_TIME		= 20;	// hold out this long
void(entity p) QX_RogueChallenge;
void(entity targ) QX_RogueChalDown;
void() QOgreNukeExplode;		// (ogre_qutf.qc)
void() QX_LavaReport;
.float	qx_rogue_delta;		// (ROGUE) a Cyber Delta past zero (its kill: the lap menu)
// (QX ME TURBO) PlayerSkill 100 turns nearly every Enforcer into a Tank / Mega
// Enforcer and every Death Knight into a Bane / Lord / Super -- only so many
// of the big ones about at once; past that, one step down
float	QX_ROGUE_CAP_BANE	= 2;	// Banes alive (past that: a Lord)
float	QX_BFG_BANE_CAP		= 6;	// (LAP 3, the BFG yours) ... this many Banes alive instead
float	QX_BFG_BANE_KNIGHTS	= 0.25;	// (LAP 3, the BFG yours) this share of the horde comes in as Death Knights
float	QX_BFG_BANE_SHARE	= 0.7;	// (LAP 3, the BFG yours) ... and this share of those are Banes
float	qx_rogue_bfg;			// the BFG fiend's down: the BFG and nothing else (qx_rogue.qc)
// TURBO LAP 3 with the BFG yours: the Banes come thick
float() QX_BaneTime =
{
	return (qx_rogue && qx_rogue_lap >= 3 && qx_rogue_bfg && !qx_rogue_final);
};
float	QX_ROGUE_CAP_ENF2	= 3;	// Tank + Mega Enforcers alive (past that: a plain Enforcer)
float(string c) QX_RogueCountClass;
float(string m) QX_RogueCountModel;
// (QX ME TURBO LAP 2 on) the Stalker and the Cyber Delta at war: the
// Stalker goes for it, and its sword takes this much of it a blow
float	QX_STALKER_VS_DELTA	= 0.26;
.float	qx_stalk_hunt;			// (the Stalker) its next look for a Cyber Delta
float() QX_StalkerHuntDelta;
.float	qx_home_die;			// (HomeThink) a homing ball goes by then, whatever			// (qx_rogue.qc, impulse 163)
void() QX_NukeTest;			// (ogre_qutf.qc, impulse 162)
float() QX_StalkerDodge;
float	QX_FIST_ADREN		= 10;	// Golden Left Hand, per hit (3 hits a swing): adrenaline % / this
float	QX_FIST_SPEED		= 15;	//   + your speed / this (QuadUTF had 50 + speed / 3)	// the eel's electric zap was brutal: x0.75
void() QX_AutoDeflect;		// show the arena's map name and title at this time
float	qx_delta_call;			// call Delta team in at this time (after an arena win)
float	qx_delta_losses;		// members down since the team arrived (3 = they pull out)
float	qx_delta_kills;			// monsters Delta team killed since it arrived
float	qx_st_delta;			// monsters Delta team killed on this map (map report)
void() QX_DeltaArrive;		// no damage until this time (just back from the arena)
void() QX_RevengeRoll;
void() QX_RevengeTest;
void() QX_ChallengeTest;
.float	qx_hskill;		// Rune Hunter skill 0..2 (2 = Tres: no autoaim lock)

// ---- THE ENDER (qx_ender.qc): the end map's own story
float	QX_ENDER_WON		= 16384;	// serverflags: the Cyberdemon boss is down (end.bsp goes to the finale)
float	QX_ENDER_MODE		= 5;		// scratch1: off to ender.bsp for the Cyberdemon boss
float	qx_ender_go;			// 1: the gate turned on you, respawn goes to ender.bsp (2: on the way)
float	qx_finale;				// end.bsp's end text is up: no centerprints, no rifts
float	qx_ender_arena;			// this is the Cyberdemon boss fight
.float	qx_ender_boss;			// the Cyberdemon boss (only your BFG's direct hits hurt it)
.float	qx_ender_scout;			// one of its scouts
.float	qx_ender_counted;		// (a BFG ball) already counted as a hit
.float	qx_ender_hp0;			// the boss's health before the first hit
void() QX_EnderWorldSpawn;
// qx_achieve.qc
void(entity targ, entity attacker) QX_AchKill;
void() QX_AchDeath;
void(float runtime, float score) QX_AchMapEnd;
void(float pts, string hunter, float perfect) QX_AchDuelWin;
void() QX_AchRuneLost;
void() QX_AchSwat;
void() QX_AchDeltaLost;
void() QX_AchOverflow;
void() QX_AchQuad;
void() QX_AchHumiliation;
void() QX_AchMars;
void() QX_AchDeltaKill;
void() QX_AchTick;
void() QX_AchMaxSkill;
void(float sflags) QX_AchSigil;
void() QX_AchDeltaHere;
void(entity e) QX_AchSwatShot;
void(entity targ, entity attacker) QX_AchRJump;
void(entity inflictor) QX_AchBFGDelta;
void() QX_AchShubGate;
void() QX_AchShubLord;
void(float n) QX_AchFastest;
float(string name, float add) QX_CvAdd;
void() QX_AchBFGSniper;
void(float deltahere) QX_AchDeltaPride;
void() QX_AchMapStart;
// loops: after the end text, FIRE takes you round again (oldone.qc)
float	qx_loop_reset;		// SetChangeParms: the loop starts with a new game's kit
void() QX_FinaleButton;		// IntermissionThink, while the end text is up
.float	qx_fbtn;			// the end text: FIRE held last frame
float(float pts) QX_RunAdd;	// this run's score (qx_stats.qc): TRUE = a new high score
void() QX_RunStart;		// the start map: a loop, or a new run
float() QX_RunLoop;			// this run's loop (1 = the first time through)
float() QX_LoopMult;		// scores this loop: x1.4 a loop (loop 2 x1.4, loop 3 x1.96 ..)
float	qx_loopspd;			// monsters' running speed this loop (0 = not worked out yet)
float() QX_LoopSpeed;
void(entity src, float n) QX_Revenge;	// a fan of lasers (the Cyber Delta dodging, loop 2 on)
.float	qx_overkill;		// how far below zero the killing blow took it
void(entity src, entity killer, float over) QX_VengeanceLightning;	// loop 2 on: every kill answers with a bolt
void(entity e, string a, string b, string c, string d) QX_Center;
.float	qx_ach_vlord;		// a shot a Vore Lord swatted back at you
.entity	qx_ach_swatfrom;	// a shot you swatted: the monster that fired it
.float	qx_ach_ff;			// a BFG ball that already counted a Delta Team hit
.float	qx_ach_rjt;			// last rocket jump counted
entity	qx_ach_infl;		// what dealt your last hit on a monster (QX_StatHit)
float	qx_ach_inflt;		// ... and when
float	qx_ach_bt;			// bullet time not yet added to qx_life_bttime
float	qx_ach_bfgground;	// THE ENDER: a BFG hit landed on the Cyber Delta on the ground
void() QX_EnderArenaInit;
void() QX_EnderArenaStart;
void() QX_EnderThink;
void() QX_EnderGo;
void() QX_EnderRetry;
void() QX_EnderTest;
void() QX_EnderSkip;		// impulse 158: down the Cyber Delta (a test)
float(entity p, entity trig) QX_EnderTeleport;
float(entity targ, entity inflictor, entity attacker, float damage) QX_EnderDamage;
