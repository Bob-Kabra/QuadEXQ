/*
Copyright (C) 1996-2001 Id Software, Inc.
Copyright (C) 2002-2009 John Fitzgibbons and others
Copyright (C) 2009-2018 Baker and others

This program is free software; you can redistribute it and/or
modify it under the terms of the GNU General Public License
as published by the Free Software Foundation; either version 2
of the License, or (at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

See the GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program; if not, write to the Free Software
Foundation, Inc., 59 Temple Place - Suite 330, Boston, MA  02111-1307, USA.

*/

// mnu_singleplayer.c

#include "menu_local.h" // Special access

#define LOCAL_MENU_STATE		menu_state_SinglePlayer
#define LOCAL_EVENT(NAME)		void Mnu_SinglePlayer_ ## NAME

#define local_menu				(&menux[LOCAL_MENU_STATE]) // /*static menux_t *menu = &menux[OUR_MENU_STATE]

// Define menu items
// QuadEXQ: Continue (only when there is a checkpoint, qx_continue.sav) is added above the stock rows, and New Game can offer a list of
// start maps. The main menu is stock again: Enter on Single Player gets here.
typedef enum { ENUM_FORCE_INT_GCC_ (opt)
	opt_continue_0,
	opt_new_game_1,
	opt_load_2,
	opt_save_3,
	opt_levels_4,
	opt_turbo_5,		// QuadEXQ: QX TURBO ME (the endless horde, map qxturbo), under Levels
	opt_COUNT // Ender
} opt_e;

//=============================================================================
/* SINGLE PLAYER MENU */

#define	QX_LEVELS_ROW		(normal_singleplayer_menu && !COM_CheckParm ("-no_levels"))
#define	LOCAL_ITEMS_COUNT	((QX_LEVELS_ROW ? 4: 3) + (qx_has_continue ? 1 : 0) + (QX_LEVELS_ROW && qx_has_turbo ? 1 : 0))

#ifdef SUPPORTS_LEVELS_MENU_HACK
	int normal_singleplayer_menu = 1;
	int normal_backtile = 1;
#endif // SUPPORTS_LEVELS_MENU_HACK

void Mnu_SinglePlayer_Do_NewGame_ (void);
static int qx_has_continue;		// the autosave slot file exists
static int qx_has_turbo;		// QuadEXQ: maps/qxturbo.bsp is there (the QuadEXQ mod): QX TURBO ME under Levels

const char *QX_Checkpoint_Name (void);	// host_cmd.c: qx_continue.sav (or an older game's autosave slot)

static void QX_Continue_Scan (void)
{
	qx_has_continue = QX_Checkpoint_Name () != NULL;
	qx_has_turbo = COM_FindFile_Obsolete ("maps/qxturbo.bsp") != 0;
	if (local_menu->cursor >= LOCAL_ITEMS_COUNT)
		local_menu->cursor = 0;
}

// cursor row -> item (row 0 is New Game when there is nothing to continue)
static int QX_Item (int cursor)
{
	return qx_has_continue ? cursor : cursor + 1;
}

static void QX_Do_Continue_ (void)
{
	const char *ck = QX_Checkpoint_Name ();
	if (!ck)
		return;
	SCR_BeginLoadingPlaque ();
	Key_SetDest (key_game);
	console1.visible_pct = 0;
	Cbuf_AddTextLinef ("load %s", ck);
}

//=============================================================================
// QuadEXQ: NEW GAME start-map picker
// Candidates: start.bsp (anywhere, id1 included) + every map in the game folder
// with "start" in its name. With one candidate New Game starts at once; with
// more, the main menu shows a list (Esc goes back). The default choice is
// newgame_map if set, otherwise start.

#define QX_PICK_MAX		16
static int	qx_me_active;			// QuadEXQ: the QX ME mode list is showing
static int	qx_me_saved_cursor;
static void QX_Me_Draw (void);
static int	qx_pick_active;			// the main menu is showing the list
static int	qx_pick_count;
static char	qx_pick[QX_PICK_MAX][MAX_QPATH_64];
static char	qx_pick_chosen[MAX_QPATH_64];
static int	qx_pick_saved_cursor;	// main menu row to come back to

static void QX_Pick_Add (const char *name)
{
	int i;
	if (qx_pick_count >= QX_PICK_MAX)
		return;
	for (i = 0; i < qx_pick_count; i++)
		if (!strcmp (qx_pick[i], name))
			return;
	c_strlcpy (qx_pick[qx_pick_count++], name);
}

static int QX_Pick_Build (void)
{
	clist_t *cursor;
	const char *want = Game_NewGameMap ();
	int i, def = 0;

	qx_pick_count = 0;
	if (COM_FindFile_Obsolete ("maps/start.bsp"))
		QX_Pick_Add ("start");
	if (newgame_map.string[0] && COM_FindFile_Obsolete (va("maps/%s.bsp", newgame_map.string)))
		QX_Pick_Add (newgame_map.string);
	for (cursor = list_info[list_type_map].plist; cursor; cursor = cursor->next)
		if (strstr (cursor->name, "start"))
			QX_Pick_Add (cursor->name);

	for (i = 0; i < qx_pick_count; i++)
		if (!strcmp (qx_pick[i], want)) { def = i; break; }
	return def;
}

static void QX_Do_NewGame_Picked_ (void)
{
	if (sv.active)
		CL_Disconnect ();

	SCR_BeginLoadingPlaque_Force_NoTransition ();
	Key_SetDest (key_game);
	console1.visible_pct = 0;

	Cbuf_AddTextLine ("maxplayers 1");
	Cbuf_AddTextLine ("deathmatch 0");
	Cbuf_AddTextLine ("coop 0");
	Cbuf_AddTextLine ("resetcvar sv_progs");
	Cbuf_AddTextLinef ("map %s", qx_pick_chosen);
}

static void QX_Pick_Start (int which)
{
	c_strlcpy (qx_pick_chosen, qx_pick[which]);
	qx_pick_active = false;
	if (sv.active)	Mnu_Dialog_Modal_YesNo (QX_Do_NewGame_Picked_, NULL, "Are you sure you want to" NEWLINE "start a new game?" NEWLINE "(%s)", qx_pick_chosen);
	else			QX_Do_NewGame_Picked_ ();
}

static void QX_Pick_Leave (void)
{
	qx_pick_active = false;
	QX_Continue_Scan ();
	local_menu->cursor = qx_pick_saved_cursor;
	if (local_menu->cursor >= LOCAL_ITEMS_COUNT)
		local_menu->cursor = 0;
}

static void QX_NewGame_Selected (void)
{
	int def = QX_Pick_Build ();

	if (qx_pick_count <= 1) {			// nothing to choose: go
		if (qx_pick_count == 1)
			QX_Pick_Start (0);
		else if (sv.active)
			Mnu_Dialog_Modal_YesNo (Mnu_SinglePlayer_Do_NewGame_, NULL, "Are you sure you want to" NEWLINE "start a new game?");
		else
			Mnu_SinglePlayer_Do_NewGame_ ();
		return;
	}
	qx_pick_saved_cursor = local_menu->cursor;
	qx_pick_active = true;
	local_menu->cursor = def;
}

static void QX_Pick_Draw (void)
{
	int i, y = 48;
	const char *def = Game_NewGameMap ();

	M_PrintWhite (72, 36, "Choose where to start:");
	Hotspots_Add (72, y, 24 * 8, qx_pick_count * 8, qx_pick_count, hotspottype_button);
	for (i = 0; i < qx_pick_count; i++, y += 8) {
		const char *s = va("%s%s", qx_pick[i], !strcmp (qx_pick[i], def) ? "  (default)" : "");
		if (i == local_menu->cursor)	M_PrintWhite (80, y, s);
		else							M_Print (80, y, s);
	}
	// blinking cursor like the other text menus
	M_DrawCharacter (68, 48 + local_menu->cursor * 8, 12 + ((int)(realtime * 4) & 1));
	M_Print (72, y + 8, "Enter: start   Esc: back");
}



//
// Draw
//

LOCAL_EVENT (Draw) (void)
{
	qpic_t	*p;
	int spwidth;
	int y = 32;

	M_DrawTransPic (16, 4, Draw_CachePic ("gfx/qplaque.lmp"), NO_HOTSPOTS_0, USE_IMAGE_SIZE_NEG1, USE_IMAGE_SIZE_NEG1);

	p = Draw_CachePic ("gfx/ttl_sgl.lmp"); // "Single Player"
		M_DrawPicCentered (4, p);

	if (qx_pick_active) {
		QX_Pick_Draw ();
		return;
	}
	if (qx_me_active) {
		QX_Me_Draw ();
		return;
	}

	// Hotspots are numbered in draw order, so Continue comes first
	if (qx_has_continue) {
		M_DrawTransPic (72, y, Draw_CachePic ("gfx/qx_continue.lmp"), 1, USE_IMAGE_SIZE_NEG1, USE_IMAGE_SIZE_NEG1);
		y += Q_FAT_ROW_SIZE_20;
	}

	p = Draw_CachePic ("gfx/sp_menu.lmp"); // "New Game, Load, Save"
		spwidth = p->width;

	M_DrawTransPic (72, y, p, 3, USE_IMAGE_SIZE_NEG1, USE_IMAGE_SIZE_NEG1);

#ifdef SUPPORTS_LEVELS_MENU_HACK
	// Draw the additive demos.lmp if the menu is the standard Quake menu.
	if (normal_singleplayer_menu && !COM_CheckParm ("-no_levels"))
		M_DrawTransPic (72, y + Q_FAT_ROW_SIZE_20 * 3, Draw_CachePic ("gfx/levels.lmp"), 1, spwidth, USE_IMAGE_SIZE_NEG1);
#endif // SUPPORTS_LEVELS_MENU_HACK

	// QuadEXQ: QX TURBO ME, under Levels (in the Quake menu font when id1's art is there to build it from)
	if (QX_LEVELS_ROW && qx_has_turbo) {
		if (qx_turbo_lmp)	M_DrawTransPic (72, y + Q_FAT_ROW_SIZE_20 * 4, Draw_CachePic ("gfx/qx_turbo.lmp"), 1, USE_IMAGE_SIZE_NEG1, USE_IMAGE_SIZE_NEG1);
		else {
			Hotspots_Add (72, y + Q_FAT_ROW_SIZE_20 * 4, 24 * 8, Q_FAT_ROW_SIZE_20, 1, hotspottype_button);
			M_PrintWhite (72, y + Q_FAT_ROW_SIZE_20 * 4 + 6, "QX ME");
		}
	}

	// Baker: Interesting that we some bounds checking here.
	if (local_menu->cursor >= LOCAL_ITEMS_COUNT)
		local_menu->cursor = 0;

	{  // The spinning Q cursor on this screen has 6 animation frames.  gfx/menudot1.lmp to gfx/menudot6.lmp
		int q_cursor_animation_frame = (int)(realtime * 10) % 6;
		M_DrawTransPic (54, 32 + local_menu->cursor * Q_FAT_ROW_SIZE_20, Draw_CachePic_Sfmt ("gfx/menudot%d.lmp", q_cursor_animation_frame + 1 ), NO_HOTSPOTS_0, USE_IMAGE_SIZE_NEG1, USE_IMAGE_SIZE_NEG1);
	}

}

// QuadEXQ: QX ME -- a small list of modes, then the map (the progs read qx_me_mode)
static int	qx_me_mode_picked;
static const char *qx_me_names[] = { "TURBO", "MEGA", "CLASSIC" };
static const int qx_me_modes[] = { 1, 2, 0 };
static const char *qx_me_notes[] = {
	"Bosses bring the weapons. 10:00 to live.",
	"Coming soon.",
	"The endless horde. One life."
};
#define QX_ME_COUNT 3

static void QX_Do_Turbo_ (void);

static int	qx_me_lapask;		// TURBO picked, its first lap cleared once: LAP 1 or LAP 2?

static void QX_Me_Go (int mode, const char *name)
{
	qx_me_mode_picked = mode;
	qx_me_active = false;
	qx_me_lapask = false;
	if (sv.active)	Mnu_Dialog_Modal_YesNo (QX_Do_Turbo_, NULL, "Leave this game for" NEWLINE "QX ME %s?", name);
	else			QX_Do_Turbo_ ();
}

static void QX_Me_Leave (void)
{
	if (qx_me_lapask) {		// (back to the modes, on TURBO)
		qx_me_lapask = false;
		local_menu->cursor = 0;
		return;
	}
	qx_me_active = false;
	local_menu->cursor = qx_me_saved_cursor;
	if (local_menu->cursor >= LOCAL_ITEMS_COUNT)
		local_menu->cursor = 0;
}

static void QX_Me_Start (int which)
{
	if (qx_me_lapask) {		// TURBO: LAP 1 (mode 1) or LAP 2 (mode 3)
		if (which == 1)	QX_Me_Go (3, "TURBO LAP 2");
		else			QX_Me_Go (1, "TURBO");
		return;
	}
	if (qx_me_modes[which] == 2)
		return;		// MEGA: not yet
	if (qx_me_modes[which] == 1 && qx_me_turbo_lap2.value) {
		qx_me_lapask = true;	// (its first lap cleared once: from which lap?)
		local_menu->cursor = 0;
		return;
	}
	QX_Me_Go (qx_me_modes[which], qx_me_names[which]);
}

static void QX_Me_Draw (void)
{
	int i, y = 56;

	if (qx_turbo_lmp)	M_DrawTransPic (72, 28, Draw_CachePic ("gfx/qx_turbo.lmp"), NO_HOTSPOTS_0, USE_IMAGE_SIZE_NEG1, USE_IMAGE_SIZE_NEG1);
	else				M_PrintWhite (72, 36, "QX ME");
	if (qx_me_lapask) {
		static const char *laps[] = { "LAP 1", "LAP 2  (NON NOOB!)" };
		static const char *notes[] = { "From the top: 10:00 to live.", "PlayerSkill 100. The Quad for good." };
		M_PrintWhite (72, y, "TURBO");
		y += 12;
		Hotspots_Add (72, y, 24 * 8, 2 * 8, 2, hotspottype_button);
		for (i = 0; i < 2; i++, y += 8) {
			if (i == local_menu->cursor)	M_PrintWhite (80, y, laps[i]);
			else							M_Print (80, y, laps[i]);
		}
		M_DrawCharacter (68, 68 + local_menu->cursor * 8, 12 + ((int)(realtime * 4) & 1));
		M_Print (72, y + 8, notes[local_menu->cursor]);
		M_Print (72, y + 36, "Enter: start   Esc: back");
		return;
	}
	Hotspots_Add (72, y, 24 * 8, QX_ME_COUNT * 8, QX_ME_COUNT, hotspottype_button);
	for (i = 0; i < QX_ME_COUNT; i++, y += 8) {
		const char *s = qx_me_modes[i] == 2 ? "MEGA   (coming soon)" : qx_me_names[i];
		if (i == local_menu->cursor)	M_PrintWhite (80, y, s);
		else							M_Print (80, y, s);
	}
	M_DrawCharacter (68, 56 + local_menu->cursor * 8, 12 + ((int)(realtime * 4) & 1));
	M_Print (72, y + 8, qx_me_notes[local_menu->cursor]);
	if (qx_me_modes[local_menu->cursor] == 1 && qx_me_turbo_best.value > 0)
		M_Print (72, y + 20, va("Best %d  (%d:%02d)", (int)qx_me_turbo_best.value, (int)qx_me_turbo_besttime.value / 60, (int)qx_me_turbo_besttime.value % 60));
	else if (qx_me_modes[local_menu->cursor] == 0 && qx_turbo_best.value > 0)
		M_Print (72, y + 20, va("Best %d  (%d:%02d)", (int)qx_turbo_best.value, (int)qx_turbo_besttime.value / 60, (int)qx_turbo_besttime.value % 60));
	M_Print (72, y + 36, "Enter: start   Esc: back");
}

// QuadEXQ: QX ME -- straight to the horde field (the map and qx_me_mode run it)
static void QX_Do_Turbo_ (void)
{
	if (sv.active)
		CL_Disconnect ();
	SCR_BeginLoadingPlaque_Force_NoTransition ();
	Key_SetDest (key_game);
	console1.visible_pct = 0;
	Cbuf_AddTextLine ("maxplayers 1");
	Cbuf_AddTextLine ("deathmatch 0");
	Cbuf_AddTextLine ("coop 0");
	Cbuf_AddTextLine ("resetcvar sv_progs");
	Cbuf_AddTextLinef ("qx_me_mode %d", qx_me_mode_picked);
	Cbuf_AddTextLine ("map qxturbo");
}

void Mnu_SinglePlayer_Do_NewGame_ (void)
{
	if (sv.active)
		CL_Disconnect ();

	SCR_BeginLoadingPlaque_Force_NoTransition ();
	Key_SetDest (key_game);
	console1.visible_pct = 0;

	Cbuf_AddTextLine ("maxplayers 1");
	Cbuf_AddTextLine ("deathmatch 0"); //johnfitz
	Cbuf_AddTextLine ("coop 0"); //johnfitz
	Cbuf_AddTextLine ("resetcvar sv_progs"); //johnfitz

	Cbuf_AddTextLinef ("map %s", Game_NewGameMap ());
}

//
// Key
//

// Since key can be upper or lower case it isn't quite a scancode
LOCAL_EVENT (KeyPress) (key_scancode_e key, int hotspot)
{
	if (qx_pick_active) {
		switch (key) {
		default:				// Nothing
		case_break K_ESCAPE:	MENU_ROW_CHANGE_HARD_SOUND (); QX_Pick_Leave ();
		case_break K_DOWNARROW:	MENU_ROW_CHANGE_HARD_SOUND (); if (++local_menu->cursor >= qx_pick_count) local_menu->cursor = 0;
		case_break K_UPARROW:	MENU_ROW_CHANGE_HARD_SOUND (); if (--local_menu->cursor < 0) local_menu->cursor = qx_pick_count - 1;
		case_break K_ENTER:		QX_Pick_Start (local_menu->cursor);
		}
		return;
	}
	if (qx_me_active) {
		switch (key) {
		default:				// Nothing
		case_break K_ESCAPE:	MENU_ROW_CHANGE_HARD_SOUND (); QX_Me_Leave ();
		case_break K_DOWNARROW:	MENU_ROW_CHANGE_HARD_SOUND (); if (++local_menu->cursor >= (qx_me_lapask ? 2 : QX_ME_COUNT)) local_menu->cursor = 0;
		case_break K_UPARROW:	MENU_ROW_CHANGE_HARD_SOUND (); if (--local_menu->cursor < 0) local_menu->cursor = (qx_me_lapask ? 2 : QX_ME_COUNT) - 1;
		case_break K_ENTER:		QX_Me_Start (local_menu->cursor);
		}
		return;
	}

	switch (key) {
	default:				// Nothing
	case_break K_ESCAPE:	Mnu_Main_Enter_f (NULL);
	case_break K_DOWNARROW:	MENU_ROW_CHANGE_HARD_SOUND(); if (++local_menu->cursor >= LOCAL_ITEMS_COUNT) local_menu->cursor = 0;
	case_break K_UPARROW:	MENU_ROW_CHANGE_HARD_SOUND(); if (--local_menu->cursor < 0) local_menu->cursor = LOCAL_ITEMS_COUNT - 1;

	case_break K_ENTER:			
		// Enter for what hotspot?
		switch (QX_Item (local_menu->cursor)) {
		default:					// Nothing
		case_break opt_continue_0:	if (sv.active)	Mnu_Dialog_Modal_YesNo (QX_Do_Continue_, NULL, "Load the last autosave?" NEWLINE "Unsaved progress will be lost.");
									else			QX_Do_Continue_ ();
		case_break opt_new_game_1:	QX_NewGame_Selected ();		// QuadEXQ: may offer a list of start maps
		case_break opt_load_2:		Mnu_Load_Enter_f (NULL);
		case_break opt_save_3:		Mnu_Save_Enter_f (NULL); // Remember this might get "blocked" if not running a single player game
		case_break opt_levels_4:	Mnu_Levels_Enter_f (NULL);
		case_break opt_turbo_5:		qx_me_saved_cursor = local_menu->cursor;	// QuadEXQ: pick the QX ME mode first
									qx_me_active = true;
									local_menu->cursor = 0;
		} // end switch (item)
	} // end switch (key)
}


//
// Enter
//

LOCAL_EVENT (Enter_f) (lparse_t *unused)
{
	qx_pick_active = false;
	qx_me_active = false;
	qx_me_lapask = false;
	QX_Continue_Scan ();	// a new autosave may exist since last time
	Key_SetDest (key_menu); Menu_SetDest (LOCAL_MENU_STATE);
}


//
// InitOnce
//

LOCAL_EVENT (InitOnce) (menux_t *self)
{
	self->cursor_solid_count = COUNT_FLUID_NEG1; // Can change upon gamedir change
}



//=============================================================================
/* QuadEXQ: QX ME BOSS MENU -- a boss down: the game stops (a menu is up), the
   weapon you got, three bonuses to pick from, your weapons so far.
   The progs: "qx_bonus <got> <b1> <b2> <b3>"; the pick -> qx_bonus_pick 1-3 */

#undef LOCAL_MENU_STATE
#undef LOCAL_EVENT
#undef LOCAL_ITEMS_COUNT
#define LOCAL_MENU_STATE		menu_state_QXBonus
#define LOCAL_EVENT(NAME)		void Mnu_ ## QXBonus ## _ ## NAME
#define	LOCAL_ITEMS_COUNT		3

static char qx_bonus_got[40];
static char qx_bonus_opt[3][40];

LOCAL_EVENT (Draw) (void)
{
	int i, y = 28;

	M_PrintWhite (160 - 9 * 4, y, "BOSS DOWN");
	y += 12;
	if (qx_bonus_got[0]) {
		char buf[64];
		c_snprintf1 (buf, "you get the %s", qx_bonus_got);
		M_Print (160 - (int)strlen (buf) * 4, y, buf);
		y += 12;
	}
	y += 4;
	M_PrintWhite (160 - 8 * 4, y, "PICK ONE");
	y += 12;
	Hotspots_Add (40, y, 240, LOCAL_ITEMS_COUNT * 10, LOCAL_ITEMS_COUNT, hotspottype_button);
	for (i = 0; i < LOCAL_ITEMS_COUNT; i++, y += 10) {
		if (i == local_menu->cursor)	M_PrintWhite (56, y, qx_bonus_opt[i]);
		else							M_Print (56, y, qx_bonus_opt[i]);
	}
	M_DrawCharacter (44, y - (LOCAL_ITEMS_COUNT - local_menu->cursor) * 10, 12 + ((int)(realtime * 4) & 1));

	if (Sbar_QX_CardRows () > 1)	// (your weapons, once there's something to show)
		Sbar_QX_DrawCardRows (y + 10);
}

LOCAL_EVENT (KeyPress) (key_scancode_e key, int hotspot)
{
	switch (key) {
	default:				// Nothing (no Esc: pick one)
	case_break K_DOWNARROW:	MENU_ROW_CHANGE_HARD_SOUND (); if (++local_menu->cursor >= LOCAL_ITEMS_COUNT) local_menu->cursor = 0;
	case_break K_UPARROW:	MENU_ROW_CHANGE_HARD_SOUND (); if (--local_menu->cursor < 0) local_menu->cursor = LOCAL_ITEMS_COUNT - 1;
	case_break K_ENTER:
		Cvar_SetValueQuick (&qx_bonus_pick, local_menu->cursor + 1);
		sMenu.entersound = true;
		M_Exit ();
		Key_SetDest (key_game);
	}
}

LOCAL_EVENT (Enter_f) (lparse_t *line)
{
	int i;

	if (!sv.active || !line || line->count < 5)
		return;
	c_strlcpy (qx_bonus_got, line->args[1]);
	for (i = 0; i < 3; i++)
		c_strlcpy (qx_bonus_opt[i], line->args[2 + i]);
	Key_SetDest (key_menu); Menu_SetDest (LOCAL_MENU_STATE);
	local_menu->cursor = 0;
}

LOCAL_EVENT (InitOnce) (menux_t *self)
{
	self->cursor_solid_count = LOCAL_ITEMS_COUNT;
}
