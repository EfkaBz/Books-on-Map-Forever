-- Books on map (Forever): data of the guides (levels, dangers, order of the books for each race)
-- Levels and enemies: https://www.warcrafttavern.com/forever/guides/library-books/, https://www.zockify.com/forever/library-books/,
-- https://foreverchanges.pro/library-books. The hardcore levels are the addon's own advice: about 3 above the enemies.
local _, ns = ...

-- lv = level in normal mode, hc = level advised in hardcore mode, danger = 0 to 3 (skulls), enemies = their level,
-- town = faction whose guards stand there, zone = faction the zone belongs to, tips = keys of ns.TIPS
ns.BOOK_INFO = {
  theocritus = { lv = 8, hc = 10, danger = 0, zone = "Alliance" },
  antonidas = { lv = 1, hc = 1, danger = 0, town = "Alliance" },
  rumi = { lv = 5, hc = 10, danger = 0, town = "Alliance" },
  envoutements = { lv = 15, hc = 18, danger = 1, enemies = "14-15", zone = "Alliance" },
  runes = { lv = 20, hc = 25, danger = 3, enemies = "19-20", zone = "Alliance", tips = { "elite", "cave" } },
  goaz = { lv = 23, hc = 28, danger = 1 },
  anatomie = { lv = 27, hc = 31, danger = 3, enemies = "27-28", tips = { "cave" } },
  dalaran = { lv = 18, hc = 21, danger = 2, enemies = "17-18", zone = "Horde" },
  ataeric = { lv = 12, hc = 12, danger = 0, town = "Horde" },
  abecedaire = { lv = 5, hc = 5, danger = 0, town = "Horde" },
  narthalas = { lv = 20, hc = 24, danger = 1, enemies = "19-21", zone = "Alliance" },
  arcaniques = { lv = 15, hc = 19, danger = 1, zone = "Horde" },
  baxtan = { lv = 10, hc = 12, danger = 0, tips = { "safe" } },
  reveurs = { lv = 18, hc = 21, danger = 2, tips = { "cave", "dungeon" } },
  fureur = { lv = 18, hc = 21, danger = 1, enemies = "16-18" },
  tazo = { lv = 1, hc = 1, danger = 0, town = "Horde" },
  basilics = { lv = 40, hc = 44, danger = 1, enemies = "40-41", tips = { "mine" } },
  geomancie = { lv = 30, hc = 34, danger = 1 },
  defensive = { lv = 38, hc = 42, danger = 2, enemies = "35-40" },
  rwl = { lv = 36, hc = 39, danger = 2, enemies = "35-36" },
  weblies = { lv = 34, hc = 37, danger = 1, enemies = "32-34" },
  demons = { lv = 32, hc = 35, danger = 2, enemies = "30-32" },
  mummies = { lv = 38, hc = 40, danger = 0, tips = { "safe" } },
  luddite = { lv = 38, hc = 42, danger = 1 },
  sanguine = { lv = 42, hc = 46, danger = 1, tips = { "swim", "dungeon" } },
  tidesages = { lv = 45, hc = 48, danger = 2, enemies = "44-45" },
  etiquette = { lv = 46, hc = 49, danger = 1, enemies = "45-46" },
  stonewrought = { lv = 54, hc = 57, danger = 2, tips = { "dungeon" } },
  venomous = { lv = 45, hc = 48, danger = 2, enemies = "44-45" },
  mindmetal = { lv = 46, hc = 49, danger = 1, enemies = "45-46" },
  conjurer = { lv = 50, hc = 54, danger = 0, tips = { "safe" } },
  magma = { lv = 54, hc = 58, danger = 2, tips = { "dungeon" } },
  kalimdor = { lv = 55, hc = 58, danger = 2, enemies = "52-55", tips = { "rep", "cave" } },
  undeadpotatoes = { lv = 52, hc = 55, danger = 1, enemies = "50-52" },
  knightlady = { lv = 55, hc = 58, danger = 1, enemies = "54-55" },
  scourge = { lv = 57, hc = 60, danger = 3, enemies = "54-55", tips = { "patrol", "dungeon" } },
  studylight = { lv = 55, hc = 58, danger = 0, tips = { "safe" } },
  kaboom = { lv = 55, hc = 58, danger = 0, tips = { "safe" } },
  necromancy = { lv = 52, hc = 55, danger = 2, enemies = "50-52", tips = { "dungeon" } },
}

ns.TIPS = {
  enemies = "Enemies around: level %s.",
  elite = "Elite enemies: don't go alone.",
  cave = "In a cave: enemies come back behind you.",
  dungeon = "Next to a dungeon: don't go through its portal.",
  town = "Guards of the other faction on site.",
  zone = "Zone of the other faction: avoid its towns.",
  patrol = "An elite patrol passes by: wait until it leaves.",
  swim = "You have to swim there.",
  rep = "The furbolgs attack you unless Timbermaw Hold is friendly.",
  mine = "The book is outside: don't enter the mine.",
  safe = "No enemy next to the book.",
}

-- after the first books (ordered by race), the same path for everyone; the levels are the headers
ns.GUIDE_STAGES = {
  { "20-30", { "goaz", "anatomie" } },
  { "30-40", { "geomancie", "demons", "weblies", "rwl", "defensive", "mummies", "luddite" } },
  { "40-50", { "basilics", "sanguine", "venomous", "tidesages", "mindmetal", "etiquette" } },
  { "50-60", { "conjurer", "undeadpotatoes", "necromancy", "stonewrought", "magma", "kalimdor", "kaboom", "studylight",
    "knightlady", "scourge" } },
}

-- the three books to leave aside in hardcore mode: 35 are enough for every reward
ns.GUIDE_SKIP = {
  Alliance = { "abecedaire", "ataeric", "tazo" },
  Horde = { "rumi", "theocritus", "antonidas" },
}

ns.GUIDE_FACTIONS = {
  Alliance = { races = { "Human", "Dwarf", "NightElf", "Gnome", "Skyborne" }, emblem = "charcreatetest-logo-alliance",
    color = { 0.25, 0.52, 1 }, library = { 1453, 49.0, 86.3, "Garion Wendell" },
    hand = "Hand the books in to Garion Wendell, at the top of the mage tower in Stormwind.",
    first = { "theocritus", "envoutements", "rumi", "antonidas", "runes", "narthalas", "fureur", "arcaniques", "baxtan",
      "reveurs", "dalaran", "abecedaire", "ataeric", "tazo" } },
  Horde = { races = { "Orc", "Scourge", "Tauren", "Troll", "Skyborne" }, emblem = "charcreatetest-logo-horde",
    color = { 0.95, 0.2, 0.12 }, library = { 1458, 74.0, 32.5, "Owen Thadd" },
    hand = "Hand the books in to Owen Thadd, in the Magic Quarter of the Undercity.",
    first = { "tazo", "arcaniques", "baxtan", "reveurs", "fureur", "abecedaire", "ataeric", "dalaran", "narthalas",
      "runes", "rumi", "envoutements", "theocritus", "antonidas" } },
}

local EAST_IRONFORGE = { "antonidas", "rumi", "runes", "theocritus", "envoutements", "narthalas", "fureur", "arcaniques",
  "baxtan", "reveurs", "dalaran", "abecedaire", "ataeric", "tazo" }
local BARRENS = { "reveurs", "baxtan", "arcaniques", "fureur", "tazo", "abecedaire", "ataeric", "dalaran", "narthalas",
  "runes", "rumi", "envoutements", "theocritus", "antonidas" }

-- name, icon (raceicon128-<icon>-male), art (charactercreate-startingzone-<art>), racial (spell), what it does, start;
-- first = order of the first books (default: the one of the faction)
ns.GUIDE_RACES = {
  Human = { name = "Human", icon = "human", art = "human", racial = 20600,
    help = "Shows hidden enemies before they reach you.",
    start = "You start in Elwynn Forest: the Tower of Azora holds your first book. Go on to Westfall, then take the Deeprun Tram to Ironforge." },
  Dwarf = { name = "Dwarf", icon = "dwarf", art = "dwarf", racial = 20594, first = EAST_IRONFORGE,
    help = "Removes poison, disease and bleeding.",
    start = "You start in Dun Morogh, next door to Ironforge and its book. Loch Modan is right behind, then take the Deeprun Tram to Elwynn Forest." },
  Gnome = { name = "Gnome", icon = "gnome", art = "gnome", racial = 20589, first = EAST_IRONFORGE,
    help = "Frees you from what slows you down: keep it to run away.",
    start = "You start in Dun Morogh: Ironforge first, then Loch Modan, where the Thelsamar inn keeps the works of Rumi of Gnomeregan." },
  NightElf = { name = "Night Elf", icon = "nightelf", art = "nightelf", racial = 20580,
    first = { "narthalas", "antonidas", "rumi", "runes", "theocritus", "envoutements", "fureur", "arcaniques", "baxtan",
      "reveurs", "dalaran", "abecedaire", "ataeric", "tazo" },
    help = "Hides you while an enemy passes by.",
    start = "You start in Teldrassil: your first book is in Darkshore, in the ruins of Mathystra. Then sail from Auberdine to the Eastern Kingdoms: Ironforge and Loch Modan come next." },
  Orc = { name = "Orc", icon = "orc", art = "orc", racial = 20572,
    help = "Ends a hard fight sooner.",
    start = "You start in Durotar: Ta'zo's tablet is in Orgrimmar, in the Valley of Spirits. Go through the Barrens, then take the zeppelin to Tirisfal Glades." },
  Troll = { name = "Troll", icon = "troll", art = "troll", racial = 20554,
    help = "Speeds up your attacks and spells: keep it for a second enemy.",
    start = "You start in Durotar, a short walk from Orgrimmar and its tablet. The Barrens hold three more books; after that, the zeppelin takes you to Tirisfal Glades." },
  Tauren = { name = "Tauren", icon = "tauren", art = "tauren", racial = 20549, first = BARRENS,
    help = "Stuns the enemies around you: flee or heal.",
    start = "You start in Mulgore, next to the Barrens: three books wait there, and a fourth in the Stonetalon Mountains. Orgrimmar and the zeppelin come next." },
  Scourge = { name = "Undead", icon = "undead", art = "undead", racial = 7744,
    first = { "abecedaire", "ataeric", "dalaran", "tazo", "arcaniques", "baxtan", "reveurs", "fureur", "narthalas", "runes",
      "rumi", "envoutements", "theocritus", "antonidas" },
    help = "Breaks fear, sleep and charm.",
    start = "You start in Tirisfal Glades: your first book is in Brill, and the librarian lives nearby, in the Undercity. Silverpine Forest holds the next two." },
  SkyborneAlliance = { name = "Skyborne", icon = "skyborne", racial = 1259416, first = EAST_IRONFORGE,
    help = "Lets you glide down from the heights.",
    start = "You start on Zephras Isle, which has no book. The skycutter of Valanaar lands in Dalaran, in the Alterac Mountains: the lands around are for levels 30 and up, so head for Ironforge first." },
  SkyborneHorde = { name = "Skyborne", icon = "skyborne", racial = 1259416, first = BARRENS,
    help = "Lets you glide down from the heights.",
    start = "You start on Zephras Isle, which has no book. The skycutter of Valanaar lands in Mulgore, near Thunder Bluff: the three books of the Barrens are close." },
}

-- advice of the faction page
ns.GUIDE_RULES = {
  normal = {
    "Start with the books of your own zones, then change continent only once: each crossing takes time.",
    "No level is known to be required to pick up a book: in an enemy city, death only costs the way back.",
    "On a PvP realm, go to the contested zones at quiet hours or with a friend.",
    "The rewards have a level: 10 books from level 1, 20 from level 20, 25 from level 35, 35 from level 50.",
  },
  hardcore = {
    "One life: no book is worth it. Turn back at the first doubt.",
    "35 books are enough for every reward: leave aside the 3 that are the most exposed to the other faction.",
    "Come at the advised level: about 3 levels above the enemies around the book.",
    "The guards of the other faction attack on sight, even if you never turned PvP on.",
    "Hand your books in each time you pass by the library, and keep your hearthstone ready.",
  },
}
