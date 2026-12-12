==============================================================================
  QuadEXQ  v1.60
  "The harder you fight, the slower the world gets.
   The better you play, the smarter they get."
==============================================================================

QuadEXQ is a single-player overhaul of the Quake mod "EXQ" that rebuilds how
the game plays. It runs best with its own engine, QX.exe (a Mark V
fork), which adds the HUD, music switching, checkpoints and more.

  - One difficulty setting: PlayerSkill. The better you play, the tougher
    and smarter the enemies get.
  - Bullet time: when your adrenaline builds up, the world slows down.
  - Every map has a boss. The exit stays sealed until the boss is dead.
  - Enemies that dodge, knights with jetpacks, enemies that come back, and
    elite squads.
  - Every weapon sits on a damage-per-second ladder and grows with
    PlayerSkill.
  - A score and a play report for every map you clear.
  - Die, and you're back at the last safe checkpoint, not the start of the
    map.
  - Beat the game once and every map gets a replay at the real speed, and
    your fastest run on it comes back as a ghost to race.


------------------------------------------------------------------------------
 Contents
------------------------------------------------------------------------------
  1. Installing and running
  2. Single Player menu (Continue, QX ME)
  3. PlayerSkill - how difficulty works
  4. Adrenaline and bullet time
  5. Map bosses (the exit condition)
  6. Enemies
  7. Weapons
  8. Movement, healing and ammo
  9. Score and map report
 10. QuadEXQ engine features
 11. Console commands and settings
 12. Known issues and notes
 13. Version history
 14. Credits


==============================================================================
 1. Installing and running
==============================================================================

  Lay out your Quake folder like this:

    Quake\
      id1\               <- the original Quake data (pak0.pak / pak1.pak)
      QuadEXQ\           <- this mod
        progs.dat
        maps\towersp.bsp       <- a Rune Hunter arena (included)
        (pak0.pak holds QX Abyss 01-36, maps qxa01-qxa36: the arenas
         where your runes are at stake)
        (the EXQ data: pak / progs / sound, etc.)
        music\track01.mp3       <- boss music (included)
        music\track02.mp3 ...   <- map music (optional: your own or
                                   Quake's; a QuadEXQ soundtrack for
                                   track02-11 is on the way)
        music\track12.mp3       <- "Quad EXQ Theme", the end map's
                                   music (included)
        music\track13.mp3       <- QX ME TURBO, lap 2 on (included)
        music\track14.mp3       <- QX ME TURBO's theme (included)
        music\track15.mp3       <- QX ME CLASSIC's theme (included)
        music\track16.mp3       <- the Jet Knight Stalker's theme: TURBO's
                                   final duel (included)
        music\track17.mp3       <- "JKS March": the last Stalker
                                   (included)
        progs\v_cgexq.mdl       <- EXQ's chaingun (TURBO LAP 3, included)
        sound\player\taunt.wav  <- auto-melee shout (optional)
        demos\             <- your replays, fastest clears and ghosts
                              (QX.exe makes it)
      QX.exe             <- the QuadEXQ engine (recommended)

  Run:
    QX.exe -game QuadEXQ
    (included bat file in QuadEXQ directory. Just double click to run)

  * Other Mark V or QuakeSpasm-family engines can run the mod too. These
    features need the QuadEXQ engine (section 10):
      - the HUD and the intermission report card
      - CONTINUE / start-map choice in the Single Player menu
      - death checkpoints and safe autosaves
      - keeping PlayerSkill between launches
      - the play log file
      - the replay, the ghost and the fastest clears
  * Single player only. Some systems switch off in coop and deathmatch.


==============================================================================
 2. Single Player menu (Continue, QX ME)
==============================================================================

  The main menu is the stock one. With the QuadEXQ engine, SINGLE PLAYER
  opens this:

    CONTINUE      resume from the latest autosave (qx_continue.sav)
    NEW GAME      start over (go to the start map)
    LOAD / SAVE
    LEVELS        level select
    QX ME         the horde modes: TURBO, CLASSIC (MEGA coming soon)

  CONTINUE is drawn in the real Quake menu font, put together at startup
  from your own id1 menu pictures.

  NEW GAME lists the maps you can start on:
    - start.bsp
    - every map in the mod folder with "start" in its name (bbstart, ...)
  The default choice is start (or whatever newgame_map is set to). With
  only one candidate, the game starts right away. Esc goes back.

  CONTINUE only appears once an autosave exists. Until then, NEW GAME is
  at the top. Choosing CONTINUE or NEW GAME during a game asks you to
  confirm.

  QX ME (QX Mega Edition) -- pick a mode:

    TURBO     ten minutes to live; the bosses bring the weapons; three
              laps, then the final duel
    MEGA      coming soon
    CLASSIC   the endless horde (v1.40's QX TURBO ME)

  Both on one big field floating over the abyss, with a horde that never
  stops coming in through slipgates. One life: when you die the run is
  over -- the run's card (score, time, kills, and every weapon's time,
  damage, kills and DPS) and FIRE to go again. A clock at the top of the
  screen, your kills under it. No checkpoints, no Rune Hunter calls, and
  your own PlayerSkill is left alone.

  TURBO
    The clock counts down from 10:00. No weapons on the field, no ammo to
    find -- you never run out -- and no Megahealth. You start with the axe
    and the shotgun (and no knights till you have the nailgun).
      - Every minute a BOSS comes through a slipgate, with two scouts.
        Each boss you kill hands you the next weapon: SSG, NG, SNG, GL,
        RL, LG, then the Golden Left Hand.
      - A boss down, the game stops: pick one of three bonuses (max health,
        damage, regen, lifesteal, red armor, megahealth, adrenaline, a
        Quad), with your weapons' stats so far.
      - 8:00: the Jet Knight Stalker, as a boss. In pieces, it leaves you
        the Quad for good.
      - 9:00: the BFG fiend. Killed, it leaves you the BFG -- and nothing
        else. (TURBO's BFG fires fast and throws a bolt at everything in
        sight.)
      - 9:30: FINAL RUSH. Every kind of monster, as many as fast as it
        goes. Delta Team shows up (no reason).
      - 10:00: RUN CLEARED. The whole field in pieces, and in comes the
        Cyber Delta -- the real one -- then another every 30 seconds,
        each tougher, and a Stalker every two (the horde stays away).
        The clock runs on into the red.
      - A Cyber Delta down: LAP 2 (the clock back to 10:00, your weapons
        gone, your bonuses and the Quad for good kept, PlayerSkill 100),
        KEEP GOING, or END THE RUN.
      - QUAD CHALLENGE: with the Quad for good (and from LAP 2 on, always)
        a Quad you pick up calls a Jet Knight Stalker in. Hold out 20
        seconds for a bonus; put it down for a LOTUS (a killing blow
        leaves you at 1, once).
      - The horde's blood soaks away, the cluster bombs in the air are
        capped, and one of the horde landing on another telefrags it.

    LAP 2 (NON NOOB!)
      - Clear the first lap once and TURBO asks: LAP 1 or LAP 2. Starting
        on LAP 2: PlayerSkill 100, the Quad for good, five bonuses to pick
        and a jetpack.
      - The Cyber Deltas and the Stalkers both come for you -- till five
        of the Delta's rockets land in Stalkers. "IT'S PAIN! CYBER DELTA
        SHALL DIE!" -- and every Stalker turns on the Cyber Delta.

    LAP 3
      - The arms are EXQ's last ones: the nailgun fires green phase bolts,
        the super nailgun is EXQ's chaingun, and every rocket comes with
        four homing ones.
      - Every monster you kill answers with a bolt of lightning that
        strikes where you stood a moment ago: keep moving.
      - No Delta Team at 9:30. The BFG yours, the Banes come thick.
      - 10:00: THE FINAL DUEL. The axe, the left hand and a jetpack against
        the Stalker unleashed -- it dodges your rockets, swats everything
        back and fakes a fall. Ram one with the jetpack to knock it down,
        then finish it with the left hand. Five of them; the last one
        (with its own march) takes three jet slams and gets up three
        times. Win, and you've won TURBO -- MEGA will be open for you
        (when it comes), and the True JKS trophy is yours.
      - Your own blast throws you (rocket jumps) but doesn't hurt you.
        PlayerSkill is held at 50 (100 from lap 2).
      - The best score and the longest run: qx_me_turbo_best,
        qx_me_turbo_besttime.

  CLASSIC
    The horde as it was: more of them, faster, and worse ones as the clock
    runs, from dogs and grunts to Shamblers. Weapons, armor, megahealth and
    the Quad on the field, back as in deathmatch. Every kill scores, more
    the longer you last. The best: qx_turbo_best, qx_turbo_besttime.

  (TURBO's menu, clock and card need the QuadEXQ engine. Elsewhere,
  "map qxturbo" plays CLASSIC.)


==============================================================================
 3. PlayerSkill - how difficulty works
==============================================================================

  There is only one difficulty: PlayerSkill, from 0 to 100.
  The Easy / Normal / Hard / Nightmare choice (menu or start map) only sets
  your starting PlayerSkill:

    Easy 0 / Normal 20 / Hard 40 / Nightmare 60

  Raised by:
    - kills: +1, big monsters +2, elites +5, bosses +5
    - staying alive: +1 every 20 seconds
    The higher it is, the slower it rises: you gain (100 - PlayerSkill)%
    of each amount, never less than 5%.

  Lowered by:
    - dying: -20
    - taking enemy damage: -5 per 100 damage. Your own explosions, lava and
      falling don't count.

  As PlayerSkill rises (it takes effect in steps of 5):
    enemy health      x (1 + PlayerSkill/100)
    enemy damage      x (1 + 0.5 x PlayerSkill/100)
    enemy speed       x (1 + 0.5 x PlayerSkill/100)
    more dodging, more jet knights, more revenants and more elites
    YOUR damage       x (1 + PlayerSkill/100)   <- grows as fast as enemy health

    -> Enemies take the same time to kill at any PlayerSkill.
       What changes is how dangerous they are.

  Quake's own skill also follows PlayerSkill: PlayerSkill / 32, so
  0-31 Easy, 32-63 Normal, 64-95 Hard, 96+ Nightmare. It is set when a map
  loads (and worked out again after a death), and it decides EXQ's monster
  swaps too: the higher it is, the more Shamblers turn into Juggernauts
  or Vores, Ogres into QUTF Ogres, Zombies into Mummies, and so on.

  Milestones:
    above 50   the Super Nailgun fires homing nails
    at 100     every enemy becomes an elite, including the ones already
               on the map

  Saving:
    QuadEXQ engine: PlayerSkill is stored in your config, so it carries
                    over to the next launch.
    other engines:  it lasts until you quit.
    Stepping on a difficulty pad in the start map resets PlayerSkill to that
    difficulty's starting value.


==============================================================================
 4. Adrenaline and bullet time
==============================================================================

  The adrenaline gauge reads 100% to 300% (400% during Quad Damage).

  Fills when:
    - you take enemy damage: about +18% per 30 damage
    - you kill something: +40% per kill
    - you just SEE a Shambler, a Vore, a BFG fiend or the Cyber Delta: it
      climbs while one is in sight, and never stays under 200%

  Drains:
    - 2 seconds after the last hit you took: -10% per second
    - with no enemies around: -20% per second
    It never drops below 140%.

  Bullet time:
    Above 150% the WORLD slows down:
      200% -> 0.8x / 250% -> 0.7x / 300% -> 0.5x / Quad Damage -> 0.4x
    You still move, shoot and reload at normal speed. Your projectiles are
    part of the world, so they fly slowly too. With the QuadEXQ engine, the
    sound pitch also drops as the world slows.

    Bullet time ends at once when you die or reach the intermission.


==============================================================================
 5. Map bosses (the exit condition)
==============================================================================

  Two seconds after a map starts, one enemy is picked as the BOSS. Big
  monsters are picked first.

    - It sparkles. When you first see it: "!!! BOSS !!!"
    - It is always an elite, with double health on top of that.
      Like every enemy, it gets stronger with PlayerSkill.
    - The exit stays sealed while the boss is alive.
    - It leads a squad of 3, with two "scouts" of the same kind:
        - They follow the boss around.
        - When the boss spots a target, the whole squad goes after it.
        - They split left and right to flank you, and fire together
          whenever the boss fires.
        - When the boss dies, the scouts go berserk: faster, and glowing.
    - When the boss spots you, the music switches to the boss theme
      (track01). Killing it switches back to the map's own track. Rune
      Hunter duels always play the boss theme.
    - Killing it triggers an autosave (QuadEXQ engine).

  * There is no sealed exit on maps with Chthon or Shub-Niggurath, or on
    maps with no suitable boss.
  * THE RUNE HUNTER: come back to the start map holding 1 to 3 runes and
    a rival who looks just like you calls you out -- every time. (With all
    4 runes the way to the end map is open, and it leaves you alone.)
    Three seconds later you are both taken to an arena for a deathmatch
    duel, first to 10 frags, and back to start when it's over, win or
    lose.
      - The duel for your runes (and a revenge match, below) is fought in
        QuadEXQ's own arenas: QX Abyss 01-36 (qxa01-qxa36, in pak0.pak),
        decks hanging over a 3900-unit drop -- off the edge and you go to
        bits at the bottom. Two levels, joined by teleporters, with the
        megahealth on the small deck and the Quad in the middle.
      - QX Abyss 01-06 are open from the start; each time you beat the game
        six more open up (all 36 after five). From 07 on they vary: the
        small deck may hang under the arena instead of over it, the arena
        may be turned, and some have traps --
          a crusher over the Quad: take it and it comes down (0.4 s).
          presses over the walkways by the pit: a floor switch beside the
          pit (step on it or shoot it) brings them down on whoever is
          under them.
        Caught under either: one hit, in pieces.
      - Practice duels and arena challenges are fought on the maps you
        have: picked at random from every map with "dm"
        in its name (DM1-DM6 from registered Quake, custom DM maps in your
        folders) or named "d" + a number (D1, D12 ...), plus Q1Edge and
        Towersp (The Tower of Nightmare, by Bob Kabura, included in
        maps\). Maps you don't have are skipped.
        (Needs the QuadEXQ engine's qx_arena command; with other engines
        the arena is one of DM1-DM6 or Towersp.)
      - "Welcome to EXQ Arena!!" greets you when you arrive, and a moment
        later the arena's map name and title (e.g. dm6 / The Dark Zone).
      - Hold Tab for the duel scoreboard, and the HUD compass points at
        the hunter with its distance, like the boss compass. (QuadEXQ
        engine.)
      - !!! YOU WIN !!! or YOU LOSE shows when it's over.
      - Each hunter wears its own colors (QuadEXQ engine): GuroFighter
        purple, G white, K4B blue, Tres red.
      - The arena's own items respawn like in deathmatch, and its
        monsters stay out of it. The exits stay shut.
      - Who comes depends on your PlayerSkill: GuroFighter (0-49),
        G or K4B (50-99, a coin toss each duel) or Tres (100), the
        strongest.
          G      also fires super nailgun bursts (nails led at you).
          K4B    mostly swaps the rockets for the grenade launcher and lobs
                 lead shots that land where you're running to, often (a
                 rocket now and then), and fires the super shotgun twice
                 in a row from further out.
          Tres   uses a thunderbolt at mid range (no auto-aim: it aims
                 where you were a moment ago, so keep strafing) and jumps
                 around on a jetpack. He can't be locked by your auto-aim
                 or homing nails: you have to aim at him yourself.
      - Like a deathmatch bot it grabs health and armor: hurt, it runs
        for the nearest one it can see (shooting on the way), and it takes
        any it walks over. Deny it the megahealth and the red armor!
      - It goes for the Quad too. On Quad it does x4 damage and moves and
        fires 2.5 x as fast (glowing blue) for 30 seconds.
      - The Quad shows up a minute into the duel. Take it -- you or the
        hunter -- and the Jet Knight Stalker crashes the duel out of a
        slipgate. It goes for both of you, whoever has the Quad first,
        and takes the Quad off whoever it cuts. The hunter fights it while
        it's after the hunter. Killed by it, you give the hunter a frag
        (and the other way round).
      - It moves like an elite, uses the riot gun (both barrels, like
        yours) up close and rockets at range, and better hunters aim
        tighter and lead their rockets. It fires like a player: whenever
        it has a clear shot, far off too, and the better hunters reload
        faster (Tres as fast as you).
      - Go up or down a level and it takes the nearest teleporter after
        you.
      - Tres fires the Cyber Delta's green rockets -- too heavy to swat
        back -- and his jetpack is maxed out: he dodges all the time, at
        once when you fire, and never off an edge or into lava.
      - You get an arena kit for the duel: super shotgun, nailgun and
        ammo. Every time you frag the hunter it drops its rocket launcher.
        The kit goes back when the duel ends.
      - Practice duels on start.bsp (impulse 152) bring back the map's own deathmatch
        layout, which single player never loads: all six DM spawn spots,
        every weapon, armor, health and ammo box, the Quad Damage, and the
        DM walls and teleporters. Items come back 20 seconds after they
        are taken (the Quad after 60), and both of you respawn on a
        random spot away from the other.
      - On other maps (practice duels) items go on the spawn spots
        instead (up to 8: armor, health and weapons).
      - Weapons you pick up are gone again when the duel ends; your own
        inventory comes back.
      - Your adrenaline never drops below 200% during the duel, hits pump
        it twice as fast, and frags pump it too.
      - Both of you respawn on the spot during the duel (no PlayerSkill
        penalty; you get 100 health and some ammo back).
      - The exits are locked until it is over.
      - Win: 1000 points. A PERFECT 10 - 0 is worth the hunter: Tres
        10000, K4B / G 5000, GuroFighter 2000. The score is the
        arena map's own (its own line in the stats), not added to the map
        you came from.
        Lose: it takes the rune you got last and runs,
        and you are back in the start map.
      - Coming back from the duel itself doesn't call the next one.
      - !! REVENGE MATCH !!: while the hunter holds one of your runes,
        each death has a 20% chance of a revenge match instead of the
        checkpoint. You go to a QX Abyss arena with nothing to lose; win
        and the rune is yours again.
        Not in the episode of the stolen rune, though: playing it again,
        you are winning the rune back the long way (and its sigil takes it
        off the hunter). Lose a rune and you're told so: play another
        episode for a chance at revenge. Either way you come back to where you died
        (the last safe spot you stood on), with 100 health and 3 seconds
        of safety. (QuadEXQ engine.)
      - !! ARENA CHALLENGE !!: when it holds none of your runes, each death
        still has a 20% chance of a challenge instead: nothing to lose,
        and a win lets you keep the weapons you had in the arena (with
        some ammo); the arena scores 1000 (PERFECT 2000-10000). Back to where
        you died afterwards, like a revenge match.
      - Either call is yours to take: FIRE to go, JUMP for not now (the
        checkpoint as usual).
      - !! DELTA TEAM !!: win a revenge match or an arena challenge and,
        back on the map, three allies come to help for the rest of that
        map. They fight like the Rune Hunter (Delta 1 super nailgun,
        Delta 2 rockets, Delta 3 thunderbolt, all super shotgun up
        close), follow you around, never hurt you and can't be hurt by
        you. No armor. A fallen member is back next to you 6 seconds later,
        but after 3 losses in all the team pulls out (Delta Labs calls).
      - Arenas need at least two deathmatch spawn spots; maps with fewer
        are never picked.
  * Chthon: hit him with the lightning trap. While he is stunned (and for a
    moment when he attacks) your normal weapons hurt him too.


==============================================================================
 6. Enemies
==============================================================================

  Dodging      Enemies sidestep shots flying at them, and sidestep when you
               aim at them while firing. They won't jump into pits or lava.
  Jet knights  Some knights, and half the Death Knights (Lord, Bane and
               Super ones too), charge at you with a jetpack. A hit does
               heavy damage and knocks you back. They drop their jetpack
               when killed (section 8).
  Revenants    A few seconds after you kill one, it teleports back to where
               it started and comes straight for you. It returns at most
               twice.
               Three seconds before it returns, you get a warning: a dark
               purple ball, lightning and sparks at the spot, and "The
               slipgate is raging..." with
               the direction (ahead / on your left / on your right /
               BEHIND YOU / far away). Then: "REINFORCEMENTS!"
  Liquids      Enemies now take damage in slime and lava (they never did in
               stock Quake). Damage is a share of their full health: lava
               20% per second fully under, slime 5% per second. A boss that
               falls into lava burns. Fish, eels, Chthon and Shub are immune.
  Elites       Glowing pale-blue enemies with 2.5x health. They move faster,
               hit harder, dodge often and fire often. They circle-strafe
               and bunny-hop. An elite ogre looks like the TyrantOgre.

  Vores        When a Vore splits, the health it has left is shared
               half-and-half with the new one. One Vore can split at most
               twice (in EXQ it never stopped).
               About one Vore in four is a VORE LORD: blood red, half again
               as tough, and with a Golden Left Hand of its own -- your
               rockets, grenades and nails that get close are swatted
               straight back at you. The Thunderbolt is a beam -- it can't
               swat that, nor the Thunderbolt's plasma. (The red needs the QuadEXQ engine; on another
               engine a Vore Lord just glows.)
  Spike mines  The homing mines some Wizards fire can be shot down: any
               hit makes them blow up early.
  Jet Knight Stalker (rare)
               A fallen hero: a knight as big as a Death Knight, in battered
               gold, a torn cape, dead skin showing through, one eye blue
               and one blood red -- and undead. Pick up a Quad and, now and
               then (half the time), a slipgate rages nearby and out it
               comes, for your Quad. (At PlayerSkill 50 or more it crashes
               the Cyber Delta fight too.)
                 - A long wind-up -- it stops, raises the sword, crimson
                   sparks fly off it -- then it moves three times as fast.
                   While it winds up it swats nothing: your window.
                 - Its jetpack is maxed out: fire out of both tanks, and a
                   charge every second or two.
                 - Out of sword's reach, its left hand's lightning grabs
                   you and drags you in. Run against it, or break its
                   line of sight.
                 - Any hit, and it's back to full health. Only one blow
                   that takes all of it at once ends it -- in pieces (3000
                   points). A Quad rocket at close range will do -- and so
                   does the BFG's ball, square on. (Its lightning only
                   knocks it down.)
                 - A big hit, or 400 damage in all, knocks it down. It
                   gets back up.
                 - Its Golden Left Hand swats your rockets and grenades
                   back -- and those you can't send back again.
                 - Its sword or its jet charge takes your Quad: it hits
                   four times as hard until the Quad runs out.
                 - Delta Team is its bane: one of their rockets and it's in
                   pieces, and it can't swat theirs.
                 - Lava is where its curse mends it: nothing hurts it in
                   there, it gets straight back up, and its lightning is
                   keener and holds on -- dragging you down into the lava
                   with it. Get it out, or break its line of sight.
                 - It drops a golden backpack: your Golden Left Hand swats
                   for you all the rest of that map, adrenaline or not.
               impulse 159 calls it (a test: no records for that map).

  Almost every enemy drops an ammo backpack. Elites drop double, bosses
  triple.


==============================================================================
 7. Weapons
==============================================================================

  Aiming:
    Only the Super Nailgun and the Lightning Gun auto-aim. Every other weapon
    fires exactly where you point, with a little spread while you run or
    are in the air. (The Rune Hunter Tres is the one target auto-aim
    won't lock onto.)

  Balance:
    EXQ's "owning weapon X makes weapon Y stronger" bonuses are almost all
    gone. Each higher slot is stronger than the one below.

    Single-target DPS at PlayerSkill 0:

      1 Blaster          43    no ammo; the Enforcer's laser
      2 Shotgun          69
      3 Super Shotgun   149
      4 Nailgun         110
      5 Super Nailgun   120    auto-aim, double nail speed, homing above 50
      6 Grenade L.      140    + splash damage
      7 Rocket L.       305    fast rockets (1500 units/s)
      8 Lightning       300    auto-aim. Above PlayerSkill 50 with adrenaline
                               at 300% it also throws a plasma volley every
                               second, for free (the old Ion cannon)
        (the Ion cannon and the BFG are not weapons any more; the BFG turns
         up somewhere special)

    Every weapon's damage grows with PlayerSkill (section 3).

  Slot 1: Axe <-> Blaster
    Even with no ammo left, you always have the Blaster.

  Slot 6: Grenade Launcher upgrades (only these two)
    - With the Rocket Launcher: each blast throws 6 small cluster bomblets.
      They can't hurt you.
    - With the Lightning Gun and at least 3 cells: each blast also sets off
      a chain of lightning that jumps from enemy to enemy, 80 -> 60 -> 40
      -> 20 damage, up to 350 units per jump.
      The launcher and grenades turn into the blue lightning-grenade models
      while this is ready, so you can tell at a glance.

  Your own rockets and grenades do 1/4 of their blast damage to you
  (stock Quake already halves it; QuadEXQ halves it again).

  Armored enemies (Armor Knight, Lord, Bane, Super Hell Knight) take half
  damage from bullets and double damage from nails and super nails.


==============================================================================
 8. Movement, healing and ammo
==============================================================================

  Jetpack:
    Pick up the glowing backpack a jet knight drops to unlock it.
    Jump again in mid-air to fire a burst. Every jetpack you find is one
    more stage, 9 in all:
      1-3  one more burst per jump, up to 3 before you land -- at half
           power (yellow on the HUD)
      4-6  bursts 1, 2, 3 go up to full power (orange); full ones fire first
      7-9  bursts 1, 2, 3 go red. No more power than orange -- just red
    A Jet Knight Stalker's jetpack is three stages at once.
    Picking one up at stage 9 gives +5 rockets. You keep the jetpack on
    later maps, and from one episode to the next. But lightning that hits
    you with no armor left fries a stage (at most one every 2 seconds).
    Dropped jetpacks vanish after 120 seconds.

  Auto melee:
    When an enemy is right in front of you, you hit it automatically: the
    axe if it is on your right, the Golden Left Hand if it is on your left
    -- even with the axe in hand (your left hand is free). The left hand is
    a glowing punch that throws you at the enemy, and it hits harder the
    higher your adrenaline and the faster you move. You can't shoot during
    the swing.
    At 300% adrenaline or more (or with Quad), enemy shots that come
    close from IN FRONT of you -- rockets, grenades, nails, magic -- are
    swatted back at whoever fired them, and they count as yours. Shots
    from behind still hit you.

  Health regeneration:
    Go 5 seconds without firing or taking damage and you heal up to 60 HP:
    5 HP per second, or 10 per second below 20 HP.
    You don't heal while holding the Lightning Gun: instead, while you
    hold it without firing, it drinks your health to make cells (up to
    100 cells). It stops at 1 HP -- it won't kill you.

  Ammo:
    You can carry up to 200 cells (Quake: 100). Shells, nails and rockets
    keep the usual limits.

  Weapon pickups:
    Picking up a weapon doesn't switch to it -- you switch with your keys,
    like in any modern shooter. The Thunderbolt is the exception: grab it
    and it's in your hands, as Quake intended. (qx_autoswitch changes
    this; section 11.)


==============================================================================
 9. Score and map report
==============================================================================

  When you reach the exit, the map's report is printed to the console
  (press ~ to read it):

    === e1m3 CLEAR   SCORE 1840 ===
      - clear time, deaths, and PlayerSkill at the start -> at the end
      - kills (elites and scouts listed separately) and secrets
      - when the boss died, seconds spent in bullet time, and jet bursts
      - damage dealt and damage taken
      - for each weapon: time held, time firing, hits, damage, kills and
        DPS (damage per second spent firing)

  Intermission screen (QuadEXQ engine): the stock "kills x / total" is
  replaced by a report card:
    - SCORE in big numbers
    - time, kills, deaths, secrets, and PlayerSkill at the start -> at the end
    - when the boss died
    - a weapon table: time held, damage, kills, and DPS (damage per
      second spent firing, misses included)

  Score:
    kill 10 / scout 20 / elite 30 / boss +300
    secret 100 / death -200 / clear without dying +3000 x the no-death
    streak: the 2nd map in a row without dying is +6000, the 3rd +9000 ..
    (one death and it starts over; on other engines always +3000)
    a whole episode without dying (from its first map to the rune) +10000

  Loops and high scores (QuadEXQ engine):
    Beat Shub-Niggurath and the end text turns over page by page (FIRE
    turns it sooner). The last page asks ONE MORE TIME? -- FIRE takes you
    round again: the start map, no runes, a new game's guns. Your
    PlayerSkill, your no-death streak and the run's score come along.
    From loop 2 on, every monster shoots back as it dies -- unless you
    blow it to pieces (lasers at you:
    1 on loop 2, a fan of 3 on loop 3, 5 from loop 4 -- the Golden Left
    Hand swats them back), monsters run 10% faster a loop (up to +30%),
    and the Cyber Delta sprays lasers whenever it dodges.
    Every loop is worth more: each map's score (and an arena win's) counts
    1.4 times the last loop's -- loop 2 x1.4, loop 3 x1.96, loop 4 x2.74 ..
    Down the Cyber Delta without dying in THE ENDER and the whole run's
    score doubles (FLAWLESS).
    The run is everything from New Game on, over every loop; its score is
    the high score to beat. Every map also keeps its own best
    (quadexq_scores.txt). The map report says RUN SCORE / HIGH SCORE /
    map best, and NEW HIGH SCORE! or MAP BEST! in gold when you set one.
    The run's score and loop go with your savegames: load one and the run
    is as it stood then (saves from before v1.30 keep the current one).
    The high score stays, whatever you load.

  Fastest clear (QuadEXQ engine):
    Every map also keeps its fastest clear, by the map's own clock (the
    time the report shows; quadexq_times.txt). Beat it -- or clear the map
    for the first time -- and the report and the card say FASTEST CLEAR!
    in gold, with the old time, and the fanfare plays. The run becomes
    that map's ghost (section 10). Set 100 of them for Quad Done Quick.

  Cheats:
    god, noclip, fly, notarget, give, impulse 9 / 11 / 255, the test
    impulses 154-159, or changing the game's speed or physics in the
    console during a map (host_timescale, host_framerate, sv_gravity,
    sv_maxspeed, sv_friction ..), and that map sets no records: no map
    best, no fastest clear, no replay or ghost kept, no achievements, and
    its score doesn't go into the run. The report says CHEATS USED - NO
    RECORD. Starting the map again clears it; loading a save of the same
    map doesn't.
    And a Quad from impulse 255 taken out of the exit gets you a QUAD
    CHEATER -- and you go to bits, right there at the exit. (It isn't a
    death: the next map starts you whole.)

  Play log (QuadEXQ engine):
    quadexq_stats.txt in the QuadEXQ folder grows with every session. It
    records:
      - map starts
      - deaths: when, what killed you, and the weapon you were holding
      - boss kills
      - clear reports
    Please attach this file to test-play reports.

  * The numbers cover your current attempt at the map. After a death they
    go back to what they were at the checkpoint (or reset if the map
    restarts); only the death count carries over.


==============================================================================
 10. QuadEXQ engine features
==============================================================================

  QX.exe is a QuadEXQ build of the Mark V engine. With any other mod it
  behaves like plain Mark V.
  Source code (GPL v2): https://github.com/Bob-Kabra/QuadEXQ

  - HUD (bottom center):
      ADR   Adrenaline bar and %.
            - a tick mark at 150%
            - orange above 150%, red at max, gold during Quad Damage
            - "TIME x0.7" (or similar) while the world is slowed
      SKL   PlayerSkill bar ("MAX" at 100)
      JET   Jet bursts left: yellow = half power, orange = full power
      BOSS  Direction and distance to the boss (while it is alive)
  - Sound pitch drops during bullet time.
  - Bullet time takes you back to 1996: as the world slows down, the
    picture loses pixels and colours and the crosshair turns into the old
    "+". At the slowest (Quad) it is 640x480 in the Quake palette with
    point-sampled textures. Console and menus stay sharp.
  - MP3 and Ogg Vorbis music (music\trackXX.mp3 / .ogg, in a folder or
    a pak), with the boss theme switching in and out. A mod's own music
    comes before id1's. An .ogg is turned into a .wav in your temp folder
    the first time it plays (in the background: the game doesn't wait).
  - Checkpoints: when you die, you go back to the map's latest autosave
    instead of the start of the map. If there is no autosave yet, the map
    restarts, with at least 100 health. PlayerSkill keeps its death penalty
    (loading any save never undoes it).
  - Autosave:
      - when it happens: 10 seconds into a map, every 90 seconds after
        that, right after a boss dies, and when you open the menu or quit
        (so stopping right after a map change keeps the new map)
      - only when it is calm: 50+ health (half your max health if that is
        under 100), on the ground, out of liquids,
        not hit for 4 seconds, no bullet time, and no enemy in sight that
        is after you. Otherwise it waits, so a checkpoint never drops you
        into a hopeless spot.
      - it is written to qx_continue.sav, which the CONTINUE menu entry
        loads -- a file of its own, so saving over a load slot can't lose
        it -- and copied to load slot 20 (s19.sav) for the Load menu
      - "Autosaved 3:25" shows at the top left each time it saves
  - PlayerSkill saved in your config.
  - Runes work as in stock Quake: they live in your game and its saves.
    CONTINUE (or loading a save) keeps them, NEW GAME starts without them.
    Loading a save brings its runes back right away (stock Quake only did
    that at the next level change).
  - The play log, quadexq_stats.txt.
  - CONTINUE / NEW GAME in the Single Player menu.
  - The replay and the ghost -- unlocked once you've beaten the game
    (Shub-Niggurath down):
      - every map is recorded (its last try: a checkpoint starts it over).
        At the intermission, JUMP: watch the replay -- at the real speed,
        bullet time sped back up, before the next map. Hold SHIFT to see
        it slow, as you played it. JUMP in it switches to the chase
        camera, FIRE skips it. ARE YOU READY TO LAUGH?
      - a MAP BEST or a FASTEST CLEAR keeps its replay as a demo in the
        demos folder (QX_quadexq_<map>_0000.dem, qx_best_<map>.dem,
        qx_fast_<map>.dem). qx_replay_save keeps any replay you like.
        Any demo plays bullet time at the real speed (SHIFT: slow).
      - the ghost: your fastest clear of a map plays along the next time
        you're there, as a see-through you, by the map's clock.
      - the title screen's demo loop starts with your newest map bests,
        then the game's own (qx_titledemos).
    In other games (plain Quake, other mods): off, unless you turn it on
    for that game -- Options > QuadEXQ Settings > Replay & Ghost. There
    the engine times each clear itself (the intermission's time, as
    speedrunners count it): a faster one prints FASTEST CLEAR! in the
    console and keeps its replay and ghost (that game's demos folder,
    qx_times.txt).
  - Achievements get a fanfare.
  - Fixed a stock Mark V bug where the fire button could stay held after
    you let go (lost mouse-button events with fast mice).


==============================================================================
 11. Console commands and settings
==============================================================================

  impulse 150              status: PlayerSkill, enemy multipliers,
                           adrenaline, world speed, distance to the boss
  impulse 151              reset PlayerSkill to your difficulty's start value
  impulse 152              practice duel with the Rune Hunter, on any map,
                           right now. Nothing is won or lost. The hunter
                           follows your PlayerSkill (GuroFighter / G or K4B / Tres).
  impulse 153              practice duel in a random arena (any dm map,
                           Q1Edge, Towersp), then back to start. Nothing is won or
                           lost.
  impulse 154              revenge match test: the hunter "holds" your
                           episode 1 rune and your next death calls a
                           revenge match (win it and you get that rune).
  impulse 155              arena challenge test: your next death calls an
                           arena challenge.
  impulse 156              Delta team test: call them in now.
  impulse 158              THE ENDER test: the Cyber Delta goes down now,
                           and the ending goes on as if you'd won
  impulse 159              Jet Knight Stalker test: a raging slipgate near
                           you, and out it comes
  impulse 160              QX ME test: the clock 2 minutes on (that run
                           sets no record)
  impulse 161              the Stalker unleashed (TURBO LAP 3's) out of a
                           slipgate in front of you
  impulse 162              the Ogre QUTF's NUKE, 400 ahead of you
  impulse 163              every lava ball on the map, and why it's there
  impulse 164              TURBO: the final duel in 5 seconds (LAP 3)
  impulse 165              TURBO: LAP 3 now, with its 4, 5 and 7
  impulse 166              TURBO: LAP 3 at 9:00 with the BFG -- the Banes
                           (161-166 set no record for the run)

  QuadEXQ engine:
  scr_qxhud 0/1            show the HUD (default 1)
  snd_qxpitch 0-1          how far the pitch drops in slow motion
                           (default 0.7, 0 = off)
  snd_qxpitch_self 0/1     also lower the pitch of your own sounds (default 0)
  sv_autosave_slot 0-20    load slot the autosave is also copied to
                           (default 20, 0 = off: slot 20 is all yours;
                           CONTINUE doesn't need it)
  sv_autosave 0            turn autosave off completely
  autosave                 autosave right now
  qx_playerskill           saved PlayerSkill + 1 (-1 = nothing saved yet)
  qx_autoswitch 0/1/2      switch to a weapon you pick up: 0 = never,
                           1 = only the Thunderbolt (default), 2 = always
                           (stock Quake)
  qx_retro 0/1/2/4/5       bullet time 1996 look: 1 = software-style
                           shading (default), 2 = plain palette colours,
                           0 = off. 4 = ALWAYS 1996, in any game or mod
                           (plain Quake, Arcane Dimensions ..): 640x480,
                           the Quake palette. 5 = always, at your full
                           resolution (only the 256 colours). Also in
                           Options > Preferences > Retro 1996 and
                           Options > QuadEXQ Settings
  qx_checkpoints 0        plain Quake / other mods: restart the map on
                           death instead of loading the checkpoint
  qx_centerscale 0.5-4     size of the messages in the middle of the
                           screen and of the end text (default 1.5,
                           1 = stock)
  qx_centerreadtime <s>    a longer message stays up this much longer for
                           each line (default 0.6, 0 = stock)
  qx_replay 0/1            record every map and offer its replay at the
                           intermission (default 1; unlocked by beating
                           QuadEXQ)
  qx_ghost 0/1             your fastest run on the map plays along
                           (default 1)
  qx_replay_save           keep the last map's replay as a demo
                           (demos\QX_<game>_<map>_0000.dem)
  qx_titledemos 0-8        how many of your newest map bests lead the
                           title screen's demo loop (default 3, 0 = only
                           the game's own)
  qx_replay_mods 0/1       the replay and the ghost in another game
                           (default 0; kept per game; QuadEXQ itself
                           unlocks them by being beaten)
  qx_achievements          list the achievements (the ones still to find
                           about THE ENDER show as ???)
  qx_runstats              your stats over every game: kills and deaths
                           by monster, time, score, maps and episodes
                           cleared without dying, the best no-death streak,
                           the high score and this run's score and loop
                           (also written to quadexq_stats.txt)
  qx_runreset              start the stats over (the achievements, the high
                           score and the map bests stay)
  qx_hitchlog 30           stutters? log every frame over 30 ms and where
                           its time went (console, quadexq_hitch.txt).
                           0 = off (default)
  qx_worldbatch 1          draw the world's walls in batches (much faster
                           on big maps). 0 = the old way
  qx_modelbatch 1          draw monsters and items in one go each.
                           0 = the old way
  qx_lightmap_budget 256   flickering lights redo at most this many
                           surfaces a frame, so big maps don't stutter.
                           0 = no limit
  sv_protocol 999          network protocol (default 999, as QuakeSpasm:
                           big maps past +-4096; 666 = FitzQuake)
  crosshair 0-9            0 none, 1 Quake "+", 2 dot, 3 dot + arcs,
                           4 gap cross, 5 ring, 6 X, 7 chevron,
                           8 brackets, 9 scope
  crosshair_color 0-7      white, red, green, yellow, cyan, orange, pink,
                           blue
  crosshair_alpha 0.1-1    how solid the crosshair is (default 1)
  sndspeed 11025/22050/44100  sound mixing rate, after a restart (also in
                           Options > Preferences > Sound Quality)

  Options > QuadEXQ Settings has the QuadEXQ settings in one place: Retro
  1996, the QX HUD, weapon auto switch, checkpoints, message size and
  time, the replay and ghost in other games, and the crosshair (shape,
  colour, alpha, scale, with a preview), per-weapon crosshairs and the
  status bar scale.

  The crosshair, status bar (viewsize, scr_sbar*, scr_qxhud), the message
  size and time and the qx_ settings are also saved to qx_config.cfg in the game's own folder on
  quit, and read last at start: every mod keeps its own, whatever its
  autoexec.cfg says. A mod with none yet starts from id1's.
  newgame_map <map>        map that NEW GAME starts on (QuadEXQ ships
                           "newgame_map start" in autoexec.cfg; empty =
                           guess from the maps in the mod folder)


==============================================================================
 12. Known issues and notes
==============================================================================

  - Balance may still change in later updates.
  - The boss can end up somewhere hard to find. impulse 150 shows how far
    away it is, and the BOSS arrow on the HUD shows the direction.
  - Near PlayerSkill 100 the game is meant to be very hard.
  - Teleporters and jump pads push a little weaker during bullet time.
  - If a map places some monsters only on certain difficulties (for
    example, "not on Easy"), the menu difficulty still decides those.
  - Coop and deathmatch are not supported.
  - EXQ's daikon monster is left out of this release.
  - The final map (end) is very hard. Take it slowly.


==============================================================================
 13. Version history
==============================================================================

  v1.60
    - QX ME TURBO LAP 3 and THE FINAL DUEL: EXQ's last arms on LAP 3
      (green phase bolts, the chaingun, rockets with four homing ones),
      the Banes thick once the BFG is yours, then at 10:00 the axe and
      the left hand against five unleashed Stalkers -- jet into them to
      knock them down. The last one has its own march (track17), takes
      three jet slams and gets up three times. Win TURBO: MEGA unlocked
      and the True JKS trophy. The Stalker's theme (track16). No LAP 4.
    - LAP 2 (NON NOOB!): once the first lap is cleared, TURBO can start on
      LAP 2 -- PlayerSkill 100, the Quad for good, five bonuses and a
      jetpack.
    - Vengeance Lightning from loop 2 (and TURBO LAP 3): every monster you
      kill answers with a bolt where you stood.
    - LAP 2: the Stalkers turn on the Cyber Delta once five of its rockets
      land in them ("IT'S PAIN! CYBER DELTA SHALL DIE!").
    - QUAD CHALLENGE: a Quad calls a Stalker in -- hold out 20 s for a
      bonus, end it for a LOTUS (a killing blow leaves you at 1, once).
    - The jetpack has 9 stages now (7-9 red on the HUD, no more power);
      a Stalker's jetpack is three stages.
    - The Quad's rush wears off: 400% when you take it, easing to 300% as
      its last 30 s run out (the HUD gauge with it; the damage stays x4).
    - QX ME: KILLED BY on the run's card.
    - Fixes: the game no longer runs out of entities late in a long TURBO
      run (BFG / plasma chains piled up); lava balls no longer hang in the
      air; the Mega and Tank Enforcers die in the abyss and the lava (the
      abyss kills any monster now); the horde no longer jams at its
      spawn spots.
    - Lag: the plasma balls cast no light, at most 32 cluster bomblets
      fly at once, and the engine's bullet-time retro look is much
      lighter.

  v1.50
    - QX ME TURBO: ten minutes to live, a boss every minute and each one a
      weapon, a bonus to pick after it, the Stalker's Quad for good, the
      BFG fiend's BFG, the FINAL RUSH with Delta Team, the Cyber Delta at
      zero, and laps. Its own theme (track14, lap 2: track13).
    - QX ME is a menu now: TURBO, MEGA (coming soon), CLASSIC (v1.40's
      horde, with its own theme, track15).
    - The QX ME clock at the top, kills under it, the run's card when you
      die, and when you go down, something silly to read.
    - The axe, the left hand and a jump on its head get through the Mega
      Enforcer's and the Tank Enforcer's shields.
    - Auto melee and the left-hand swat: your weapon comes back even with
      the fire button held (you could be left shooting with the fist up).
    - Engine: four times the beams and particles -- a big horde no longer
      makes your Thunderbolt and rocket smoke vanish.

  v1.40
    - QX TURBO ME (QX ME in the Single Player menu): the endless horde on
      one big floating field, one life, score and best kept.
    - The Jet Knight Stalker in lava: unhurt, back up at once, and its
      lightning drags you down into the lava.
    - QMB effects: the Shambler's lightning thicker and brighter, Chthon's
      thickest; your own beam starts ahead of the gun. The Scrag's, Death
      Knight's and Enforcer's shots look as they always did (also when QMB
      is picked in the menu).
    - gl_zfix on by default: no more flicker where a door slides into a
      wall.
    - Falls: a trigger_hurt no longer lets you through for a second after
      hurting something else (a corpse first into the abyss), and you
      respawn standing still, not at the speed you died at.
    - The Thunderbolt's plasma is free, as meant, and once a second (it
      was taking cells, down below none); ammo never goes past what you
      can carry.

  v1.32
    - QX Abyss 07-36: thirty more arenas, open six at a time as you beat
      the game. The small deck under the arena or over it, turned or not,
      and traps: a crusher over the Quad (the hunter springs it too) and
      presses worked by floor switches.
    - A floor switch can be shot or stepped on; an item squashed by a mover
      gets its box back when it comes in again.

  v1.31
    - A score gone wild (below 0, or absurdly large -- an old test, a
      version change) is reset to 0 on the next map.

  v1.30
    - QX Abyss 01-06 (qxa01-qxa06, in pak0.pak): QuadEXQ's own arenas,
      made with a random arena generator. The duel for your runes and the
      revenge match are fought there; practice duels and arena challenges
      still go to the dm maps you have.
    - The Rune Hunters get tougher: the riot gun for all of them, firing
      whenever there's a clear shot, and they follow you through
      teleporters. Tres: the Cyber Delta's green rockets (no swatting
      them back), a maxed-out jetpack, and his skill goes with the name.
      Auto-aim and homing nails skip him.
    - In a duel the Quad shows up after a minute, and taking it (you or
      the hunter) brings the Jet Knight Stalker into the fight, after
      both of you, the Quad first.
    - Arena calls on death are yours to take: FIRE to go, JUMP for not now.
    - No revenge match in the episode of the stolen rune (its sigil takes
      the rune back off the hunter); after a loss, a hint to try another
      episode.
    - The run's score and loop go with your savegames.

  v1.20
    - The Jet Knight Stalker, the fallen hero: a new look (progs/jks.mdl:
      Death Knight size, battered gold, a torn cape, odd eyes, a jetpack
      on its back), a long wind-up and then three times as fast, a maxed
      jetpack, a left-hand lightning that drags you in. Down after 400
      damage in all. A BFG ball square on puts it in pieces (its lightning
      knocks it down). Delta Team is its bane. Its golden backpack gives you
      the Golden Left Hand for the rest of the map. Its swats can't be
      swatted back. It joins the Cyber Delta fight at PlayerSkill 50+.
    - The Golden Left Hand swats on its own from 300% adrenaline (was
      250%), or with Quad.
    - Body slams: speed x 0.05 (was 0.15), once per enemy per half second
      (with a Quad, a Fiend went to bits).
    - The play log names the Jet Knight Stalker when it kills you.

  v1.15
    - A new rare enemy: the Jet Knight Stalker. Pick up a Quad and it may
      come for it -- a knight in gold, with a jetpack, undead, swatting
      your rockets and grenades back and taking your Quad. Only one blow
      that takes all of it at once ends it (section 6).
    QuadEXQ engine:
    - Draws the Stalker in gold.

  v1.10
    - Beat the game once (Shub-Niggurath down) and the replay and the
      ghost are yours (QuadEXQ engine):
      - The replay: every map is recorded, and JUMP at the intermission
        plays it at the real speed -- bullet time sped back up -- before
        the next map. SHIFT: slow, as played. JUMP in it: the chase
        camera. FIRE: skip.
      - A MAP BEST or a FASTEST CLEAR keeps its replay as a demo, in the
        new demos folder; qx_replay_save keeps any. Every demo plays
        bullet time at the real speed.
      - The ghost: your fastest clear of the map plays along as a
        see-through you.
      - Your newest map bests open the title screen's demo loop, before
        the stock ones.
    - Fastest clear: every map keeps its fastest clear by the map's clock
      (quadexq_times.txt). FASTEST CLEAR! in gold on the report and the
      card.
    - A new achievement: Quad Done Quick -- set a map's fastest clear 100
      times (43 in all).
    - Achievements and fastest clears get a fanfare.
    - Cheats (god, noclip, give, impulse 9 / 255 .., or the game's speed
      and physics changed in the console) and the map sets no records and
      no achievements: CHEATS USED - NO RECORD.
    - QUAD CHEATER: take a Quad from impulse 255 out of the exit and find
      out.
    QuadEXQ engine:
    - The replay and the ghost work in plain Quake and other mods too, if
      you turn them on for that game (Options > QuadEXQ Settings > Replay
      & Ghost): the engine keeps that game's fastest clears itself, by the
      intermission's time. For the speedrunners.

  v1.04
    QuadEXQ engine:
    - Faster on big maps (Arcane Dimensions and the like): the world and
      the models are drawn in batches (qx_worldbatch, qx_modelbatch), and
      flickering lights are spread over a few frames (qx_lightmap_budget).
    - Music inside a pak plays (Arcane Dimensions has its music now).
    - Ogg Vorbis music (.ogg), as the 2021 re-release add-ons use, and a
      mod's own music comes before id1's. A long track is decoded in the
      background, so a map change never waits for it.
    - The 2021 re-release progs (Dimension of the Past / the Machine,
      Dawn of the Machine ..): their messages show as text (from
      localization/loc_english.txt) instead of "$qc_..", their ex_
      functions work, and their achievements no longer drop the game.
    - Checkpoints in the re-release add-ons: dying goes back to the
      checkpoint there too (they restart the map in their own way), and
      a game that starts you at 50 health still autosaves (the "calm"
      health is half your max health when that is under 100).
    - "Autosaved 3:25" shows at the top left each time the checkpoint is
      saved.
    - Fixed: the game could freeze on the loading screen when the music
      player didn't answer (it now gives up after 3 seconds).
    - Fixed: with -condebug, a crash once more than 25 files were open
      (Mark V's warning about it called itself forever).

  v1.03
    QuadEXQ engine:
    - The engine is QX.exe now (was quadexq.exe), with a new icon: a
      framed blue QX. Delete the old quadexq.exe if you like.
    - Options > QuadEXQ Settings: the QuadEXQ settings in one menu, saved
      per game in qx_config.cfg.
    - Crosshairs: ten shapes (crosshair 0-9), eight colours
      (crosshair_color) and alpha (crosshair_alpha), with a preview in
      the menu.
    - Sound Quality (11 / 22 / 44 kHz) in Options > Preferences.
    - Screenshots are named QX_<game>_0000.png (QX_quadexq_, QX_ad_,
      QX_id1_ ..), so you know which mod each one is from.
    - The Levels menu lists only maps Quake can load (no Half-Life or
      Quake 3 maps), and a Half-Life map's textures from an outside .wad
      show as a checkerboard instead of crashing.
    - The 2021 re-release progs (Dimension of the Past / Machine) no
      longer fill the screen with "campaign not found".

  v1.02a
    QuadEXQ engine:
    - Scourge of Armagon's start-up demo plays its music now: a demo's
      forced CD track ignores a space before the number (it read as
      track 98).
    - qx_config.cfg is kept per game (QuadEXQ/, ad/ ..): every mod its
      own crosshair, HUD and qx_ settings. A mod with none yet starts
      from id1's.

  v1.02
    Game:
    - The jetpack has 6 stages: 1-3 add half-power bursts (yellow), 4-6
      bring them to full power (orange). It stays with you from one
      episode to the next, but lightning with no armor left fries a stage.
    - impulse 158: in THE ENDER's fight, the Cyber Delta goes down now
      (a test, to see the ending).
    - Loop 2 on: every monster shoots back as it dies, unless gibbed (1,
      3, then 5 lasers), monsters run faster (+10% a loop, up to +30%), and the
      Cyber Delta sprays lasers as it dodges -- a nod to Chou Ren Sha 68k.
    - Down the Cyber Delta without a death in THE ENDER: the run's score x2.
    - Scores grow every loop: x1.4, x1.96, x2.74 ..
    - CONTINUE has a save file of its own, qx_continue.sav: saving over
      load slot 20 no longer loses it. (QuadEXQ engine)
    - qx_hitchlog <ms>: logs a stutter and where its time went.

  v1.01
    Game:
    - Round again: after the end text, ONE MORE TIME? takes you back to
      the start map for another loop -- no runes, a new game's guns, but
      your PlayerSkill, no-death streak and score carry on. A high score
      for the whole run, a best for every map, both on the map report.
      The end text's pages turn with FIRE, and the end map counts as a
      cleared map now.
    - No deaths, more score: each map in a row without dying is worth
      3000 more than the last (+3000, +6000, +9000 ..), and a whole
      episode without dying is +10000. The stats count the maps and
      episodes cleared without dying, and the best streak.
    - The raging slipgate's warning is a dark purple ball now.
    QuadEXQ engine:
    - The 1996 look (qx_retro): the colour of pain, powerups and water goes
      on like the software renderer's palette shift -- the Ring of Shadows
      no longer whites the view out.

  v1.00 (v0.96 beta was never released)
    Game:
    - The end map has a story of its own now. Play it to the end.
      The Cyber Delta there fires big green rockets of its own: too heavy
      for the Golden Left Hand to swat back (it tells you so), and its
      scouts get tougher with your PlayerSkill.
      (It needs maps/ender.bsp and music/track12.mp3, both in the zip.)
    - The Ion cannon and the BFG left the weapon slots. The Ion's plasma
      is the Thunderbolt's bonus now (PlayerSkill above 50 and 300%
      adrenaline); the BFG turns up somewhere special, as a big green ball.
    - The BFG fiend (demon2) and the Juggernaut fire the same green ball.
    - The sight of a Shambler, a Vore or a BFG fiend gets the adrenaline
      going; Shub-Niggurath in sight means 300% at once.
    - The Golden Left Hand only swats shots coming from in front of you.
    - Rune Hunters take the axe to you if you get right in their face
      while you're nearly dead.
    - The Vore Lord no longer swats plasma back.
    - The Cyberdemon has left the main game: Shamblers no longer turn into
      one (that roll gives a BFG fiend now).
    - BFG chain lightning never jumps to Delta Team.
    - Score: a clear without dying is +3000 (was +300). An arena win is
      scored as the arena map's own clear, not added to the map you came
      from; a PERFECT 10 - 0 is worth the hunter (Tres 10000, K4B / G
      5000, GuroFighter 2000).
    - Achievements (42, a few of them not exactly flattering) and stats:
      kills and deaths by monster, time and score, adding up over every
      game you play. qx_achievements and qx_runstats in the console.
      (QuadEXQ engine)
    - Other engines (the DarkPlaces family such as Zircon, QuakeSpasm-Spiked
      ..): no more zoomed-in view a second after the start, and where the
      engine can't slow the world down there is no bullet time.
    QuadEXQ engine:
    - Retro 1996 in Options > Preferences (qx_retro): off, in bullet time,
      or always -- the DOS Quake look.
    - Bigger messages in the middle of the screen (and the end text), and
      longer ones stay up longer: qx_centerscale, qx_centerreadtime.
    - Frame interpolation in the menu, one by one: model animation,
      movement and stairs. Effects get "QMB + Classic Bolt".
    - The BFG glows green: its ball, and the gun in your hands (a new
      high-resolution skin).
    - With the ADR / SKL bars on the HUD, the 150-250% adrenaline and
      PlayerSkill banners stay quiet; BULLET TIME still announces.

  v0.9 beta
    Game:
    - One Vore in four is a VORE LORD: blood red, half again as tough,
      and it swats your rockets, grenades and nails straight back at you.
    - Bullet time on a moving lift: you ride it smoothly (no shaking).
    QuadEXQ engine:
    - Plays Arcane Dimensions: bigger map limits (leafs, lightmaps), a
      512 MB default heap, protocol 999 (now the default) and the signon
      split into buffers like QuakeSpasm. Big maps such as ad_tears and
      ad_sepulcher load and play.
    - See-through waterfalls and walls no longer white out (their glowing
      pixels are lit like the rest).
    - qx_retro 4: always the 1996 look (640x480, the Quake palette) in any
      game or mod; qx_retro 5: the same at full resolution.
    - Crosshair, status bar and qx_ settings shared by every game
      (id1/qx_config.cfg).
    - The menu's Continue matches the other entries under mods with their
      own menu art.
    - A new exe icon: the QuadEXQ logo, glowing blue.

  v0.8 beta
    Game:
    - The Golden Left Hand: auto melee hits an enemy on your left with a
      glowing left-handed punch (the axe takes the right). It throws you
      at the enemy and hits harder with more adrenaline and speed. It
      works with the axe in hand too.
    - At 250% adrenaline or more (or on Quad), enemy rockets, grenades,
      nails and magic that come close are swatted back at whoever fired
      them.
    - The Rune Hunter calls on every visit to start with 1 to 3 runes
      (none with all 4). K4B fires a double-tap super shotgun, and every
      hunter goes for the Quad: x4 damage, 2.5 x as fast, glowing blue.
    - A death calls an arena fight 20% of the time (was 30%), and coming
      back from the arena makes that spot your checkpoint.
    - Half the Death Knights (Lord, Bane and Super ones too) charge with a
      jetpack, and drop it.
    - Carry up to 200 cells.
    - Picking up a weapon switches to it only for the Thunderbolt
      (qx_autoswitch: 0 never, 1 Thunderbolt, 2 always).
    - The Thunderbolt's health drain stops at 1 HP: no more self-destruct.
    - The eel's zap does 3/4 of the damage.
    QuadEXQ engine:
    - The left hand is drawn left-handed and glowing.
    - qx_autoswitch. The project file is QuadEXQ.cbp.

  v0.7.1 beta (v0.7 beta was never released)
    Game:
    - DELTA TEAM: win a revenge match or an arena challenge and three
      allies fight beside you for the rest of that map (SNG / RL / LG,
      no armor, back 6 s after going down). After 3 losses Delta Labs
      calls them back. Their kills show in the map report.
    - The Shambler no longer takes x2.5 from explosions.
    - Arrive in an arena and its map name and title are shown.
    - Arenas: maps named "d" + a number (D1, D12 ...) are candidates too.
    - Jetpack: each one you find adds a burst per jump (1, 2, then 3).
    - Fix: Delta team (and a won-back rune) could be lost on the way back
      from the arena.
    QuadEXQ engine:
    - Bullet time takes you back to 1996 (qx_retro): fewer pixels and
      colours as the world slows, the old "+" crosshair, and at the
      slowest 640x480 in the Quake palette with point-sampled textures.

  v0.6.1 beta
    Game:
    - After a revenge match or an arena challenge you come back to where
      you died (your last safe footing), not to the checkpoint, with 3
      seconds of safety.
    - Map report: auto melee swings count as the Axe.
    - The Enforcer laser uses Quake's own model again.
    QuadEXQ engine:
    - Opening the menu or quitting autosaves too, when it is safe, so
      stopping right after a map change keeps the new map.
    - Plain Quake and other mods get the safe autosave and CONTINUE too:
      the engine itself checks that it is calm before it saves.
    - ...and death checkpoints: when their progs restarts the map after a
      death, the engine loads the map's autosave instead
      (qx_checkpoints 0 turns this off).

  v0.6 beta
    Game:
    - The Rune Hunter: come back to start with 2+ runes and a rival calls
      you out to a first-to-10 duel (GuroFighter / G or K4B / Tres by
      PlayerSkill). Lose and it steals a rune.
    - EXQ Arena: duels are fought on a random map with "dm" in its name,
      plus Q1Edge and Towersp (maps you don't have, or with fewer than 2
      DM spawns, are skipped). Health, armor and weapons laid out as in DM.
    - Revenge match: while the hunter holds your rune, each death has a 30%
      chance to call a rematch. Win it back.
    - Arena challenge: with no rune at stake, each death has a 30% chance
      to call a challenge. Win and keep the arena weapons.
      10-0 is a PERFECT (2000-10000 points by hunter, the arena map's own
      score).
    - Hunters: G fires SNG bursts, K4B leads grenades and sometimes fires
      rockets, Tres uses the LG and a jetpack. They bunnyhop and pick up
      health and armor. No autoaim against them.
    - Quake skill now follows PlayerSkill (PlayerSkill / 32), so EXQ
      monster swaps happen again (the Cyberdemon only at Nightmare).
    - Boss music starts when the boss sees you.
    - Fixes: Cyberdemon crash, double-counted monsters, Blarg's endless
      leap, armor display after the arena, missing sounds.
    QuadEXQ engine:
    - qx_arena / qx_return, the duel scoreboard (Tab) and hunter compass.
    - Colored skins for the hunters.
    - Single Player menu: Continue / New Game / Load / Save / Levels, in
      the real Quake menu font.
    - crosshair 3: a dot with two translucent arcs (scr_crosshairscale 2
      is a good size).

  v0.5.1 beta
    - Runes are back to stock Quake rules: kept in savegames (CONTINUE),
      cleared by NEW GAME. The config copy from v0.5 is gone.
    - QuadEXQ engine: loading a save sets its runes at once, so a restart
      after loading can't bring back an older game's runes.

  v0.5 beta (first public release)
    Game:
    - Map bosses with scout squads, boss music, and a sealed exit until the
      boss dies.
    - Weapon balance reworked: a DPS ladder, and every weapon grows with
      PlayerSkill. Most "owning X boosts Y" bonuses removed.
    - Grenade Launcher: no more mid-air explosions, clusters cut from 30 to
      6, a weaker lightning chain, and blue lightning-grenade models while
      the chain is ready.
    - Rocket Launcher: faster rockets (1500) and direct hits of 120-140.
    - Super Nailgun: damage 16 -> 12, gentler homing; classic pickup model.
    - Lightning Gun: the same damage no matter how many cells you carry.
    - Your own explosions do 1/4 of their blast damage to you.
    - Nails and super nails do double damage to armored knights.
    - Adrenaline fills from taking hits and from kills, and drains when
      nothing is happening.
    - Health regeneration.
    - Enemies take damage in slime and lava.
    - Revenants are announced 3 seconds before they come back.
    - Vores split at most twice and share their health when they do.
    - Spike mines can be shot down.
    - Zombie backpacks carry 1 rocket.
    - The QuadUTF ogre's chainsaw no longer kills instantly below 50 health.
    - Chthon's health is no longer multiplied by PlayerSkill.
    - Map score, report card and the quadexq_stats.txt play log.
    - Fixed: the Nailgun sometimes not using ammo.
    QuadEXQ engine:
    - Death checkpoints, and autosaves only when it is safe.
    - CONTINUE / NEW GAME (with a start-map list) in the main menu.
    - Runes and PlayerSkill kept between launches.
    - Intermission report card.
    - Fixed the fire button sticking after you let go.

  Earlier (development builds)
    - PlayerSkill, bullet time, smarter enemies, jetpack, ammo drops, auto
      melee, modern aiming.
    - QuadEXQ engine: HUD, pitch-shifted slow motion, MP3 music, autosave,
      saved PlayerSkill.


==============================================================================
 14. Credits
==============================================================================

  QuadEXQ             Bob Kabura
  Base mod            EXQ - Bob Kabura
  Some weapon ideas   QuadUTF - Bob Kabura
  Music               Bob Kabura. All of QuadEXQ's music (the track01
                      boss theme, track12 "Quad EXQ Theme" for the end
                      map, the QX ME themes track13-15, and the coming
                      soundtrack) is made with Mureka, an AI music
                      generator.
  Mega Enforcer, Riot Gun and Thunderbolt models
                      Zerstorer - Nihilism Unlimited
  Bots                FrikBot - Ryan "Frika C" Smith
  Engine              Mark V - Baker and others (FitzQuake / QuakeSpasm lineage)
  Quake               id Software

  The engine is GPL v2, like Mark V. Its source code (and this mod's
  QuakeC source) is at:

    https://github.com/Bob-Kabra/QuadEXQ
