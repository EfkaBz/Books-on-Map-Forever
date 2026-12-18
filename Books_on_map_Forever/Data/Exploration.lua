-- Books on map (Forever): areas to discover in each zone (exploration companion)
-- Generated from the WoW Forever client tables (wago.tools, build 1.60.1.71427: WorldMapOverlay, UiMapXMapArt, UiMap)
-- [uiMapID] = { {width, height, offsetX, offsetY, x, y, areaID, ...}, ... }: size and offsets match
-- C_MapExplorationInfo.GetExploredMapTextures (0 x 0: an area without map art, checked by its areaIDs at x, y);
-- x/y (0-100) = middle of the area on the zone map, areaIDs = C_Map.GetAreaInfo names
local _, ns = ...

ns.EXPLORATION = {
  [1411] = { -- Durotar
    { 512, 256, 244, 0, 46.9, 5.2, 1637 }, -- Orgrimmar
    { 128, 128, 464, 33, 53.6, 12.0, 817 }, -- Skull Rock
    { 256, 256, 327, 60, 40.7, 24.3, 369 }, -- Thunder Ridge
    { 256, 256, 427, 78, 52.4, 24.7, 370 }, -- Drygulch Ravine
    { 256, 256, 301, 189, 41.2, 43.4, 816 }, -- Razormane Grounds
    { 256, 256, 432, 170, 54.6, 42.7, 362 }, -- Razor Hill
    { 256, 256, 462, 286, 57.6, 56.1, 372 }, -- Tiragarde Keep
    { 256, 256, 355, 320, 44.4, 67.0, 363 }, -- Valley of Trials
    { 256, 256, 474, 384, 56.1, 73.0, 367 }, -- Sen'jin Village
    { 256, 128, 413, 476, 48.9, 79.3, 366 }, -- Kolkar Crag
    { 256, 241, 549, 427, 65.4, 84.6, 368 }, -- Echo Isles
  },
  [1412] = { -- Mulgore
    { 303, 225, 218, 0, 36.9, 16.8, 17045 }, -- Skywatcher Plateau
    { 190, 183, 416, 50, 50.6, 20.5, 819 }, -- Windfury Ridge
    { 159, 157, 339, 71, 42.6, 24.3, 398 }, -- Wildmane Water Well
    { 180, 181, 496, 119, 57.8, 31.6, 225 }, -- Red Rocks
    { 284, 204, 250, 131, 39.4, 36.2, 1638 }, -- Thunder Bluff
    { 220, 214, 419, 170, 49.5, 39.8, 820 }, -- The Golden Plains
    { 151, 158, 369, 266, 44.4, 50.0, 397 }, -- Thunderhorn Water Well
    { 194, 164, 270, 265, 32.6, 50.7, 404 }, -- Bael'dun Digsite
    { 227, 214, 509, 279, 59.2, 52.1, 360 }, -- The Venture Co. Mine
    { 143, 139, 451, 289, 52.0, 52.6, 224 }, -- Ravaged Caravan
    { 238, 206, 357, 328, 47.0, 62.4, 222 }, -- Bloodhoof Village
    { 171, 231, 262, 349, 34.1, 68.5, 818 }, -- Palemane Rock
    { 253, 151, 494, 381, 60.4, 68.1, 821 }, -- The Rolling Plains
    { 121, 136, 458, 389, 51.9, 68.9, 396 }, -- Winterhoof Water Well
    { 0, 0, 0, 0, 61.4, 80.8, 358 }, -- Brambleblade Ravine
    { 462, 210, 277, 448, 46.7, 82.9, 220 }, -- Red Cloud Mesa
  },
  [1413] = { -- The Barrens
    { 128, 128, 412, 0, 47.9, 6.7, 1703 }, -- The Mor'shan Rampart
    { 256, 128, 456, 0, 55.4, 7.5, 382 }, -- The Sludge Fen
    { 128, 128, 555, 0, 61.9, 6.7, 381 }, -- Boulder Lode Mine
    { 256, 256, 317, 29, 39.7, 14.6, 383 }, -- The Dry Hills
    { 128, 128, 419, 63, 48.4, 18.3, 384 }, -- Dreadmist Peak
    { 128, 128, 492, 63, 55.6, 19.1, 1704 }, -- Grol'dom Farm
    { 128, 256, 564, 52, 61.1, 21.3, 379 }, -- Far Watch Post
    { 128, 128, 384, 115, 45.4, 23.6, 386 }, -- The Forgotten Pools
    { 128, 128, 306, 130, 37.4, 28.4, 1702 }, -- Honor's Stand
    { 256, 256, 431, 118, 51.6, 28.4, 380 }, -- The Crossroads
    { 256, 128, 498, 119, 56.9, 28.4, 1699 }, -- Thorn Hill
    { 128, 128, 556, 189, 62.6, 37.4, 392 }, -- Ratchet
    { 256, 256, 365, 177, 46.7, 38.9, 387 }, -- Lushwater Oasis
    { 256, 128, 481, 211, 55.6, 42.7, 388 }, -- The Stagnant Oasis
    { 128, 128, 581, 247, 63.6, 45.3, 391 }, -- The Merchant Coast
    { 256, 256, 340, 234, 43.2, 48.3, 1700 }, -- Agama'gor
    { 128, 128, 507, 294, 55.9, 51.3, 1697 }, -- Raptor Grounds
    { 256, 128, 527, 307, 61.1, 55.4, 385 }, -- Northwatch Hold
    { 128, 256, 442, 298, 50.6, 58.4, 1698 }, -- Bramblescar
    { 256, 128, 365, 350, 45.7, 61.0, 378 }, -- Camp Taurajo
    { 256, 256, 355, 402, 46.2, 70.7, 390 }, -- Field of Giants
    { 256, 128, 335, 462, 41.7, 79.0, 1701 }, -- Blackthorn Ridge
    { 128, 128, 431, 479, 47.7, 83.8, 359 }, -- Bael Modan
    { 128, 128, 341, 537, 40.9, 88.3, 1717 }, -- Razorfen Kraul
    { 256, 115, 407, 553, 48.9, 91.7, 1316 }, -- Razorfen Downs
  },
  [1416] = { -- Alterac Mountains
    { 288, 256, 276, 0, 40.4, 17.2, 1682 }, -- Dandred's Fold
    { 256, 256, 462, 77, 56.4, 27.3, 284 }, -- The Uplands
    { 256, 288, 196, 131, 28.2, 37.8, 1681 }, -- Misty Shore
    { 288, 256, 334, 162, 48.4, 41.9, 282, 283 }, -- Crushridge Hold / Slaughter Hollow
    { 384, 320, 549, 105, 63.4, 45.3, 280 }, -- Strahnbrad
    { 256, 256, 270, 197, 39.9, 53.5, 281 }, -- Ruins of Alterac
    { 256, 256, 406, 279, 50.1, 58.8, 1357 }, -- Gallows' Corner
    { 426, 461, 0, 207, 15.2, 65.9, 279 }, -- Dalaran
    { 376, 384, 626, 253, 82.1, 66.6, 1684, 3486 }, -- Chillwind Point / Ravenholdt Manor
    { 256, 256, 317, 372, 39.7, 69.2, 1683 }, -- Growless Cave
    { 256, 320, 462, 307, 58.4, 68.9, 1678 }, -- Sofera's Naze
    { 256, 288, 399, 380, 48.2, 83.8, 1679 }, -- Corrahn's Dagger
    { 454, 221, 0, 447, 20.5, 85.0, 278 }, -- Lordamere Internment Camp
    { 256, 190, 225, 478, 30.7, 85.7, 1677 }, -- Gavin's Naze
    { 256, 197, 314, 471, 38.9, 90.2, 1680 }, -- The Headland
  },
  [1417] = { -- Arathi Highlands
    { 256, 256, 138, 54, 22.2, 25.4, 334 }, -- Circle of West Binding
    { 256, 256, 192, 90, 31.7, 31.4, 313 }, -- Northfold Manor
    { 256, 256, 558, 112, 63.6, 34.1, 333 }, -- Circle of East Binding
    { 256, 256, 656, 119, 75.1, 36.7, 321 }, -- Hammerfall
    { 256, 256, 87, 138, 17.7, 37.8, 1857 }, -- Thoradin's Wall
    { 256, 256, 472, 165, 55.1, 39.7, 315 }, -- Dabyrie's Farmstead
    { 256, 256, 232, 145, 37.7, 41.5, 1858 }, -- Boulder'gor
    { 256, 256, 370, 186, 45.9, 47.2, 320 }, -- Refuge Pointe
    { 256, 256, 419, 293, 52.6, 52.8, 336 }, -- Circle of Outer Binding
    { 256, 256, 531, 276, 61.4, 56.5, 314 }, -- Go'Shek Farm
    { 256, 256, 108, 287, 22.7, 62.1, 324 }, -- Stromgarde Keep
    { 256, 256, 286, 310, 36.7, 61.8, 335 }, -- Circle of Inner Binding
    { 256, 256, 559, 333, 66.6, 67.0, 317 }, -- Witherbark Village
    { 256, 256, 432, 362, 54.1, 73.7, 316 }, -- Boulderfist Hall
    { 256, 244, 171, 424, 30.9, 79.7, 327 }, -- Faldir's Cove
    { 256, 256, 355, 412, 45.9, 83.1, 880 }, -- Thandol Span
  },
  [1418] = { -- Badlands
    { 256, 256, 389, 7, 49.2, 16.5, 1897 }, -- The Maker's Terrace
    { 256, 256, 551, 48, 66.1, 22.5, 341 }, -- Camp Kosh
    { 256, 256, 325, 148, 42.9, 33.3, 338 }, -- Angor Fortress
    { 256, 256, 445, 121, 56.6, 36.3, 346 }, -- Hammertoe's Digsite
    { 256, 256, 498, 209, 62.6, 46.0, 1898 }, -- Dustwind Gulch
    { 256, 256, 0, 148, 8.7, 47.5, 340 }, -- Kargath
    { 384, 512, 611, 110, 78.3, 50.9, 339 }, -- Lethlor Ravine
    { 288, 288, 159, 199, 30.4, 51.6, 1878 }, -- The Dustbowl
    { 256, 256, 349, 256, 46.4, 56.9, 1877 }, -- Valley of Fangs
    { 256, 256, 17, 310, 15.7, 61.8, 337 }, -- Apocryphan's Rest
    { 256, 288, 501, 341, 61.4, 72.6, 342 }, -- Camp Boff
    { 288, 279, 345, 389, 47.2, 74.1, 345 }, -- Agmond's End
    { 288, 256, 148, 384, 30.7, 75.2, 1879 }, -- Mirage Flats
    { 256, 240, 12, 428, 13.2, 81.6, 344 }, -- Camp Cagg
  },
  [1419] = { -- Blasted Lands
    { 256, 256, 361, 15, 43.2, 14.2, 1437 }, -- Dreadmaul Hold
    { 256, 256, 472, 9, 55.9, 13.8, 1457 }, -- Garrison Armory
    { 256, 256, 559, 30, 64.4, 18.3, 1438 }, -- Nethergarde Keep
    { 256, 256, 405, 123, 48.7, 29.9, 2517 }, -- Rise of the Defiler
    { 256, 256, 310, 133, 39.7, 31.8, 1441 }, -- Altar of Storms
    { 256, 256, 501, 140, 62.9, 33.3, 1440 }, -- Serpent's Coil
    { 256, 256, 361, 195, 50.4, 44.2, 1439 }, -- Dreadmaul Post
    { 288, 256, 453, 259, 58.4, 56.5, 72 }, -- The Dark Portal
    { 384, 490, 212, 178, 37.9, 62.5, 73 }, -- The Tainted Scar
  },
  [1420] = { -- Tirisfal Glades
    { 256, 256, 689, 104, 77.8, 32.9, 459 }, -- Scarlet Watch Post
    { 256, 256, 335, 139, 45.2, 36.4, 157 }, -- Agamand Mills
    { 256, 256, 497, 145, 57.8, 38.2, 164 }, -- Garren's Haunt
    { 256, 256, 746, 125, 87.2, 37.9, 161, 160 }, -- Terrace of Repose / Whispering Gardens
    { 256, 288, 584, 139, 68.3, 42.1, 162 }, -- Brightwater Lake
    { 256, 256, 239, 250, 36.0, 49.5, 156 }, -- Solliden Farmstead
    { 245, 256, 757, 205, 87.2, 48.5, 812 }, -- Venomweb Vale
    { 256, 128, 395, 277, 48.0, 51.3, 810 }, -- Stillwater Pond
    { 256, 128, 694, 289, 77.9, 51.4, 167 }, -- Crusader Outpost
    { 128, 256, 537, 299, 59.6, 55.2, 159 }, -- Brill
    { 256, 128, 474, 327, 53.7, 60.0, 166 }, -- Cold Hearth Manor
    { 335, 424, 4, 198, 17.1, 61.4, 16616 }, -- Whispering Forest
    { 256, 256, 630, 326, 72.8, 61.7, 165 }, -- Balnir Farmstead
    { 256, 256, 227, 328, 34.4, 63.9, 154 }, -- Deathknell
    { 256, 256, 363, 349, 47.3, 66.3, 811 }, -- Nightmare Vale
    { 256, 256, 698, 362, 83.6, 69.6, 152 }, -- The Bulwark
    { 320, 256, 463, 361, 62.2, 73.2, 153 }, -- Ruins of Lordaeron
  },
  [1421] = { -- Silverpine Forest
    { 256, 256, 465, 0, 56.6, 10.5, 238 }, -- Malden's Orchard
    { 256, 256, 286, 37, 37.4, 15.7, 226 }, -- The Skittering Dark
    { 256, 256, 402, 65, 46.4, 21.7, 240 }, -- The Dead Field
    { 256, 256, 459, 13, 54.1, 22.8, 927 }, -- The Shining Strand
    { 256, 128, 323, 128, 40.4, 28.4, 928 }, -- North Tide's Hollow
    { 256, 256, 593, 74, 71.9, 28.8, 172 }, -- Fenris Isle
    { 256, 256, 457, 144, 55.4, 36.3, 237 }, -- The Decrepit Ferry
    { 256, 256, 352, 168, 44.7, 40.8, 228 }, -- The Sepulcher
    { 256, 256, 470, 261, 56.1, 48.3, 213 }, -- Deep Elem Mine
    { 256, 256, 382, 252, 46.9, 53.9, 229 }, -- Olsen's Farthing
    { 256, 256, 494, 262, 63.4, 62.9, 233 }, -- Ambermill
    { 256, 256, 364, 359, 44.2, 66.2, 236 }, -- Shadowfang Keep
    { 256, 251, 491, 417, 58.9, 72.2, 231 }, -- Beren's Peril
    { 256, 128, 391, 446, 44.9, 73.7, 204 }, -- Pyrewood Village
    { 256, 222, 379, 446, 46.4, 86.1, 230 }, -- The Greymane Wall
  },
  [1422] = { -- Western Plaguelands
    { 384, 288, 307, 16, 47.2, 18.0, 190 }, -- Hearthglen
    { 256, 256, 382, 164, 47.4, 36.3, 192 }, -- Northridge Lumber Camp
    { 256, 384, 590, 86, 67.6, 38.5, 2620 }, -- Thondroril River
    { 256, 256, 566, 198, 65.1, 42.3, 198 }, -- The Weeping Cave
    { 256, 256, 381, 265, 46.4, 52.8, 200 }, -- Dalson's Tears
    { 256, 128, 300, 311, 37.4, 55.8, 199 }, -- Felstone Field
    { 256, 256, 520, 250, 62.9, 57.3, 201 }, -- Gahrron's Withering
    { 256, 256, 137, 293, 26.4, 58.0, 813 }, -- The Bulwark
    { 256, 256, 451, 323, 53.4, 65.5, 202 }, -- The Writhing Haunt
    { 288, 256, 260, 355, 43.7, 69.2, 193 }, -- Ruins of Andorhal
    { 384, 288, 504, 343, 68.4, 73.7, 2297 }, -- Darrowmere Lake
    { 256, 256, 600, 412, 68.9, 75.2, 2298 }, -- Caer Darrow
    { 320, 206, 355, 462, 51.6, 79.3, 197 }, -- Sorrow Hill
  },
  [1423] = { -- Eastern Plaguelands
    { 419, 174, 18, 0, 31.2, 15.3, 2279 }, -- Stratholme
    { 309, 172, 485, 0, 73.1, 14.6, 2273 }, -- Zul'Mashar
    { 256, 160, 341, 0, 52.9, 16.5, 2276 }, -- Quel'Lithien Lodge
    { 258, 237, 386, 34, 57.9, 28.4, 2275 }, -- Northpass Tower
    { 228, 313, 11, 19, 17.7, 32.2, 2627 }, -- Terrordale
    { 227, 234, 544, 62, 70.6, 31.8, 2272 }, -- Northdale
    { 361, 289, 125, 28, 36.4, 33.7, 2277 }, -- Plaguewood
    { 393, 349, 609, 0, 84.3, 41.5, 2270 }, -- The Noxious Glade
    { 253, 254, 352, 136, 51.9, 49.8, 2624 }, -- Blackwood Lake
    { 193, 200, 508, 160, 67.9, 49.8, 2271 }, -- Eastwall Tower
    { 273, 244, 203, 186, 40.4, 52.0, 2258 }, -- The Fungal Vale
    { 180, 217, 644, 256, 82.1, 58.4, 2268 }, -- Light's Hope Chapel
    { 230, 462, 0, 112, 7.7, 60.3, 2619 }, -- Thondroril River
    { 235, 323, 331, 299, 74.1, 62.5, 2622 }, -- Pestilent Scar
    { 324, 466, 678, 202, 83.8, 65.1, 16335 }, -- New Avalon
    { 207, 255, 534, 247, 52.6, 66.6, 2623 }, -- The Infectis Scar
    { 226, 216, 417, 259, 59.6, 70.4, 2264 }, -- Corin's Crossing
    { 239, 283, 86, 221, 26.7, 73.4, 2260 }, -- The Marris Stead
    { 242, 206, 218, 313, 38.7, 75.6, 2263 }, -- Crown Guard Tower
    { 260, 283, 409, 353, 62.6, 80.1, 2621 }, -- Lake Mereldar
    { 286, 289, 542, 366, 84.8, 83.1, 2266 }, -- Tyr's Hand
    { 231, 259, 111, 399, 28.4, 84.6, 2261 }, -- The Undercroft
    { 231, 231, 213, 405, 39.9, 89.8, 2262 }, -- Darrowshire
  },
  [1424] = { -- Hillsbrad Foothills
    { 256, 320, 509, 0, 61.1, 25.8, 272 }, -- Tarren Mill
    { 256, 256, 414, 154, 50.9, 33.7, 1056 }, -- Darrow Hill
    { 384, 384, 605, 75, 76.8, 40.8, 275 }, -- Durnholde Keep
    { 320, 288, 198, 155, 34.9, 44.9, 286 }, -- Hillsbrad Fields
    { 288, 256, 2, 192, 15.5, 46.0, 285 }, -- Southpoint Tower
    { 256, 320, 398, 196, 49.7, 55.4, 271 }, -- Southshore
    { 256, 256, 541, 236, 63.9, 55.4, 289 }, -- Nethander Stead
    { 256, 256, 175, 275, 26.2, 57.3, 288 }, -- Azurelode Mine
    { 288, 256, 208, 368, 35.7, 68.1, 295 }, -- Western Strand
    { 256, 288, 637, 294, 72.1, 71.5, 290 }, -- Dun Garok
    { 256, 320, 524, 339, 61.9, 74.5, 294 }, -- Eastern Strand
    { 129, 128, 108, 482, 17.2, 79.7, 896 }, -- Purgation Isle
  },
  [1425] = { -- The Hinterlands
    { 288, 288, 509, 19, 64.1, 25.4, 356 }, -- Seradane
    { 256, 256, 374, 164, 49.7, 37.1, 1884 }, -- Agol'watha
    { 256, 256, 158, 149, 22.7, 38.2, 1882 }, -- Plaguemist Ravine
    { 256, 256, 237, 185, 31.4, 43.0, 350 }, -- Quel'Danil Lodge
    { 256, 256, 512, 232, 59.1, 43.0, 351 }, -- Skulk Rock
    { 256, 256, 13, 245, 14.7, 50.5, 348 }, -- Aerie Peak
    { 288, 256, 571, 239, 70.1, 50.5, 1917 }, -- Shaol'watha
    { 256, 256, 408, 260, 50.1, 53.5, 1886 }, -- The Creeping Ruin
    { 256, 256, 319, 302, 40.2, 58.4, 1883 }, -- Valorwind Lake
    { 256, 256, 171, 306, 28.2, 61.8, 1885 }, -- Hiri'watha
    { 256, 256, 373, 365, 48.7, 66.2, 355 }, -- The Altar of Zul
    { 256, 320, 693, 303, 79.3, 68.9, 307 }, -- The Overlook Cliffs
    { 256, 288, 505, 333, 62.4, 69.6, 354 }, -- Jintha'Alor
    { 256, 256, 240, 387, 34.7, 71.5, 353 }, -- Shadra'Alor
  },
  [1426] = { -- Dun Morogh
    { 256, 256, 166, 184, 24.2, 38.2, 133 }, -- Gnomeregan
    { 128, 256, 759, 173, 82.8, 37.8, 808 }, -- North Gate Outpost
    { 128, 256, 281, 167, 34.9, 38.5, 211 }, -- Iceflow Lake
    { 128, 256, 347, 163, 40.9, 40.0, 802 }, -- Shimmer Ridge
    { 128, 256, 502, 221, 57.4, 42.7, 138 }, -- Misty Pine Refuge
    { 320, 256, 397, 163, 55.6, 43.6, 1537, 809 }, -- Ironforge / Gates of Ironforge
    { 128, 128, 252, 249, 30.4, 46.0, 137 }, -- Brewnall Village
    { 128, 128, 573, 280, 63.4, 50.5, 803 }, -- Amberstill Ranch
    { 128, 128, 792, 279, 85.3, 50.9, 806 }, -- South Gate Outpost
    { 128, 128, 217, 287, 28.2, 51.6, 135 }, -- Frostmane Hold
    { 256, 128, 274, 296, 35.9, 53.1, 801 }, -- Chill Breeze Valley
    { 256, 256, 694, 273, 76.8, 54.3, 212 }, -- Helm's Bed Lake
    { 256, 128, 522, 322, 59.9, 57.3, 804 }, -- The Tundrid Hills
    { 256, 256, 314, 311, 40.9, 58.0, 136 }, -- The Grizzled Den
    { 256, 256, 608, 291, 68.6, 57.6, 134 }, -- Gol'Bolar Quarry
    { 256, 256, 386, 294, 51.3, 63.2, 131 }, -- Kharanos
    { 256, 128, 295, 385, 34.9, 68.1, 800 }, -- Coldridge Pass
    { 256, 256, 155, 403, 26.4, 75.2, 132, 77 }, -- Coldridge Valley / Anvilmar
  },
  [1427] = { -- Searing Gorge
    { 512, 384, 422, 8, 67.4, 29.2, 1959 }, -- Dustfire Valley
    { 512, 512, 85, 30, 27.9, 33.7, 1442 }, -- Firewatch Ridge
    { 512, 384, 250, 170, 46.2, 49.4, 246 }, -- The Cauldron
    { 320, 256, 494, 300, 64.9, 58.8, 247 }, -- Grimesilt Dig Site
    { 288, 256, 77, 366, 23.0, 73.4, 1957 }, -- Blackchar Cave
    { 320, 256, 545, 407, 69.4, 76.3, 1958 }, -- Tanner Camp
    { 384, 280, 247, 388, 44.9, 84.2, 1444 }, -- The Sea of Cinders
  },
  [1428] = { -- Burning Steppes
    { 256, 256, 36, 109, 15.7, 32.2, 255 }, -- Altar of Storms
    { 256, 288, 173, 101, 29.9, 31.8, 254 }, -- Blackrock Mountain
    { 288, 288, 513, 99, 65.1, 34.4, 250 }, -- Ruins of Thaurissan
    { 256, 288, 334, 114, 43.7, 35.2, 252 }, -- Blackrock Stronghold
    { 280, 384, 722, 46, 88.6, 35.9, 2420 }, -- Terror Wing Path
    { 256, 256, 707, 168, 81.3, 41.5, 249 }, -- Dreadmaul Rock
    { 320, 288, 377, 285, 50.1, 56.5, 253 }, -- The Pillar of Ash
    { 512, 320, 56, 258, 27.9, 65.5, 2421 }, -- Draco'dar
    { 294, 288, 708, 311, 88.6, 64.7, 2418 }, -- Morgan's Vigil
    { 288, 320, 589, 279, 75.1, 68.5, 2417 }, -- Blackrock Pass
  },
  [1429] = { -- Elwynn Forest
    { 512, 512, 0, 0, 24.2, 35.6, 1519, 1617, 80 }, -- Stormwind City / Valley of Heroes / Stormwind Mountains
    { 256, 256, 381, 147, 51.1, 42.3, 9 }, -- Northshire Valley
    { 320, 256, 587, 190, 75.1, 49.8, 86 }, -- Stone Cairn Lake
    { 256, 256, 422, 332, 52.6, 64.0, 18 }, -- Crystal Lake
    { 256, 256, 250, 270, 41.2, 64.7, 87 }, -- Goldshire
    { 256, 256, 704, 330, 83.6, 66.2, 88 }, -- Eastvale Logging Camp
    { 256, 256, 551, 292, 67.6, 66.6, 91 }, -- Tower of Azora
    { 256, 249, 577, 419, 67.4, 79.3, 62 }, -- Brackwell Pumpkin Patch
    { 306, 233, 696, 435, 85.1, 80.5, 798 }, -- Ridgepoint Tower
    { 256, 341, 124, 327, 25.0, 81.6, 60 }, -- Forest's Edge
    { 256, 237, 425, 431, 53.6, 83.1, 797 }, -- Jerod's Landing
    { 256, 240, 238, 428, 38.4, 84.2, 57 }, -- Fargodeep Mine
  },
  [1430] = { -- Deadwind Pass
    { 384, 384, 249, 76, 45.2, 35.9, 2697 }, -- Deadman's Crossing
    { 288, 288, 426, 299, 58.6, 64.7, 2561 }, -- The Vice
    { 320, 256, 269, 337, 42.7, 68.9, 2562 }, -- Karazhan
  },
  [1431] = { -- Duskwood
    { 913, 256, 89, 31, 54.6, 21.3, 799 }, -- The Darkened Bank
    { 256, 256, 653, 120, 74.4, 33.7, 1098 }, -- Manor Mistmantle
    { 384, 512, 298, 79, 47.7, 40.4, 856 }, -- Twilight Grove
    { 256, 384, 504, 117, 62.6, 40.8, 242 }, -- Brightwood Grove
    { 384, 320, 85, 149, 20.2, 41.9, 492 }, -- Raven Hill Cemetery
    { 256, 384, 19, 132, 10.0, 44.5, 1097 }, -- The Hushed Bank
    { 320, 288, 631, 162, 77.1, 44.9, 42 }, -- Darkshire
    { 256, 256, 102, 302, 20.7, 56.1, 94 }, -- Raven Hill
    { 288, 256, 55, 342, 21.7, 69.2, 536 }, -- Addle's Stead
    { 256, 256, 690, 353, 80.1, 70.0, 121 }, -- Tranquil Gardens Cemetery
    { 256, 288, 243, 348, 36.2, 73.4, 93 }, -- Vul'Gol Ogre Mound
    { 256, 256, 390, 382, 49.2, 73.4, 245 }, -- The Yorgen Farmstead
    { 256, 256, 539, 369, 64.1, 73.0, 241 }, -- The Rotting Orchard
  },
  [1432] = { -- Loch Modan
    { 320, 256, 339, 11, 47.9, 12.7, 146 }, -- Stonewrought Dam
    { 256, 320, 125, 12, 22.5, 15.3, 838 }, -- North Gate Pass
    { 256, 320, 229, 11, 34.4, 21.7, 149 }, -- Silver Stream Mine
    { 320, 256, 542, 48, 70.9, 25.1, 143 }, -- Mo'grosh Stronghold
    { 320, 512, 352, 87, 50.1, 42.3, 556 }, -- The Loch
    { 256, 256, 217, 203, 34.9, 46.0, 144 }, -- Thelsamar
    { 384, 320, 546, 199, 83.1, 62.9, 147 }, -- The Farstrider Lodge
    { 384, 256, 482, 321, 69.4, 65.5, 142 }, -- Ironband's Excavation Site
    { 320, 358, 309, 310, 45.2, 68.9, 936 }, -- Grizzlepaw Ridge
    { 256, 256, 109, 370, 20.5, 73.7, 924 }, -- Valley of Kings
    { 256, 320, 215, 348, 34.9, 77.8, 923 }, -- Stonesplinter Valley
  },
  [1433] = { -- Redridge Mountains
    { 465, 281, 202, 0, 34.1, 14.7, 996, 998 }, -- Render's Camp / Render's Rock
    { 399, 331, 50, 0, 23.4, 28.7, 95, 98 }, -- Redridge Canyons / Rethban Caverns
    { 427, 422, 548, 0, 71.1, 42.0, 1000, 96 }, -- Galardell Valley / Tower of Ilgalar
    { 266, 321, 334, 92, 47.9, 42.7, 97 }, -- Alther's Mill
    { 430, 218, 0, 187, 21.4, 45.3, 69 }, -- Lakeshire
    { 287, 442, 436, 88, 62.3, 56.9, 70, 999 }, -- Stonewatch / Stonewatch Tower
    { 635, 306, 0, 223, 42.0, 59.8, 68 }, -- Lake Everstill
    { 464, 329, 538, 266, 73.2, 67.2, 71 }, -- Stonewatch Falls
    { 331, 384, 0, 260, 11.9, 73.3, 1002 }, -- Three Corners
    { 462, 324, 118, 324, 37.3, 76.9, 1001 }, -- Lakeridge Highway
    { 506, 299, 410, 347, 70.4, 79.1, 997 }, -- Render's Valley
  },
  [1434] = { -- Stranglethorn Vale
    { 256, 128, 284, 0, 37.4, 5.6, 99 }, -- Rebel Camp
    { 256, 256, 388, 0, 45.4, 9.4, 101 }, -- Kurzen's Compound
    { 128, 256, 196, 3, 25.9, 12.4, 102 }, -- Ruins of Zul'Kunda
    { 256, 128, 269, 26, 34.2, 13.1, 100 }, -- Nesingwary's Expedition
    { 128, 128, 156, 42, 21.2, 15.0, 122 }, -- Zuuldaia Ruins
    { 128, 128, 331, 59, 40.4, 18.7, 37 }, -- Lake Nazferiti
    { 256, 256, 483, 8, 59.9, 18.7, 19 }, -- Zul'Gurub
    { 128, 128, 241, 92, 29.4, 19.8, 123 }, -- Bal'lal Ruins
    { 128, 128, 387, 64, 44.2, 19.8, 1740 }, -- Venture Co. Base Camp
    { 128, 128, 299, 88, 34.4, 21.0, 125 }, -- Kal'ai Ruins
    { 128, 128, 260, 132, 31.7, 27.3, 117 }, -- Grom'gol Base Camp
    { 256, 256, 152, 90, 24.2, 27.7, 104 }, -- The Vile Reef
    { 128, 128, 311, 131, 36.9, 29.6, 129 }, -- Mizjah Ruins
    { 128, 256, 432, 94, 49.4, 29.9, 105 }, -- Mosh'Ogg Ogre Mound
    { 128, 256, 371, 129, 41.7, 31.1, 127 }, -- Balia'mah Ruins
    { 128, 128, 364, 231, 40.7, 41.2, 128 }, -- Ziata'jai Ruins
    { 256, 128, 394, 212, 46.7, 42.3, 103 }, -- Ruins of Zul'Mamwe
    { 256, 256, 235, 189, 29.4, 44.2, 1741 }, -- Gurubashi Arena
    { 128, 128, 345, 276, 40.9, 50.5, 310 }, -- Crystalvein Mine
    { 128, 128, 306, 301, 35.7, 51.6, 477 }, -- Ruins of Jubuwal
    { 256, 256, 194, 284, 26.9, 53.5, 1739 }, -- Bloodsail Compound
    { 128, 128, 350, 335, 39.7, 59.1, 311 }, -- Ruins of Aboraz
    { 128, 128, 211, 359, 25.7, 62.5, 1738 }, -- Nek'mani Wellspring
    { 128, 128, 280, 368, 33.7, 64.4, 1737 }, -- Mistvale Valley
    { 256, 128, 203, 433, 26.2, 74.1, 35 }, -- Booty Bay
    { 256, 246, 229, 422, 32.4, 79.3, 43 }, -- Wild Shore
    { 128, 128, 314, 493, 38.9, 82.3, 297 }, -- Jaguero Isle
  },
  [1435] = { -- Swamp of Sorrows
    { 384, 320, 492, 0, 65.1, 22.5, 76 }, -- Fallow Sanctuary
    { 320, 256, 286, 110, 43.9, 34.8, 1798 }, -- The Shifting Mire
    { 256, 320, 0, 140, 13.2, 35.9, 116 }, -- Misty Valley
    { 256, 256, 171, 145, 27.7, 35.9, 657 }, -- The Harborage
    { 256, 384, 724, 120, 83.8, 46.4, 1778 }, -- Sorrowmurk
    { 288, 256, 129, 236, 24.5, 52.4, 1780 }, -- Splinterspear Junction
    { 320, 288, 565, 218, 71.1, 52.8, 74 }, -- Pool of Tears
    { 256, 668, 746, 0, 88.3, 52.8, 300 }, -- Misty Reed Strand
    { 384, 320, 279, 237, 47.7, 55.0, 75 }, -- Stonard
    { 256, 256, 0, 262, 15.0, 62.9, 1777 }, -- Itharius's Cave
    { 384, 256, 552, 378, 70.4, 79.0, 1797 }, -- Stagalbog
  },
  [1436] = { -- Westfall
    { 256, 256, 488, 0, 56.6, 17.6, 916 }, -- The Jansen Stead
    { 256, 256, 387, 11, 50.9, 21.3, 109 }, -- Furlbrow's Pumpkin Farm
    { 256, 256, 307, 29, 44.7, 24.3, 111 }, -- Jangolode Mine
    { 256, 256, 459, 105, 55.4, 32.6, 107 }, -- Saldean's Farm
    { 256, 256, 328, 148, 44.9, 36.3, 918 }, -- The Molsen Farm
    { 256, 256, 220, 102, 31.4, 41.5, 113 }, -- Gold Coast Quarry
    { 256, 256, 442, 241, 55.9, 49.8, 108 }, -- Sentinel Hill
    { 320, 256, 204, 260, 38.2, 52.4, 219 }, -- Alexston Farmstead
    { 256, 256, 524, 252, 62.4, 61.4, 917 }, -- The Dead Acre
    { 256, 256, 317, 331, 44.2, 65.5, 20 }, -- Moonbrook
    { 256, 256, 208, 375, 31.2, 69.6, 921 }, -- Demont's Place
    { 288, 256, 523, 377, 63.4, 72.6, 922 }, -- The Dust Plains
    { 256, 250, 339, 418, 46.9, 79.0, 920 }, -- The Dagger Hills
    { 288, 201, 205, 467, 31.9, 86.1, 115 }, -- Westfall Lighthouse
  },
  [1437] = { -- Wetlands
    { 256, 256, 401, 21, 49.4, 16.8, 205 }, -- Dun Modr
    { 256, 256, 237, 41, 34.2, 24.3, 1023 }, -- Saltspray Glen
    { 320, 256, 92, 82, 23.2, 28.4, 1024 }, -- Sundown Marsh
    { 256, 256, 349, 115, 44.7, 31.1, 309 }, -- Ironbeard's Tomb
    { 256, 256, 507, 115, 60.6, 32.6, 1016 }, -- Direforge Hill
    { 256, 256, 89, 142, 19.2, 36.3, 1022 }, -- Bluegill Marsh
    { 256, 256, 456, 125, 53.6, 36.7, 1025 }, -- The Green Belt
    { 256, 256, 628, 176, 72.1, 38.2, 1017 }, -- Raptor Ridge
    { 256, 256, 347, 218, 47.4, 48.3, 1036 }, -- Angerfang Encampment
    { 256, 256, 77, 245, 20.0, 49.0, 1018 }, -- Black Channel Marsh
    { 256, 256, 247, 205, 35.9, 49.0, 118 }, -- Whelgar's Excavation Site
    { 256, 256, 527, 264, 61.9, 54.6, 1020 }, -- Mosshide Fen
    { 256, 128, 13, 314, 10.2, 56.9, 150 }, -- Menethil Harbor
    { 384, 384, 611, 230, 80.1, 63.2, 1037 }, -- Grim Batol
    { 256, 256, 470, 371, 56.4, 68.9, 1021 }, -- Thelgen Rock
  },
  [1438] = { -- Teldrassil
    { 256, 256, 272, 127, 37.9, 36.3, 264 }, -- The Oracle Glade
    { 256, 256, 377, 93, 46.9, 35.6, 266 }, -- Wellspring Lake
    { 256, 256, 491, 153, 59.6, 40.0, 188 }, -- Shadowglen
    { 256, 256, 382, 281, 46.4, 57.3, 736 }, -- Ban'ethil Hollow
    { 256, 128, 462, 323, 55.1, 56.9, 186 }, -- Dolanaar
    { 320, 256, 101, 247, 27.4, 57.6, 1657, 1660, 1662 }, -- Darnassus / Warrior's Terrace / Tradesmen's Terrace
    { 256, 256, 561, 292, 65.6, 57.6, 260 }, -- Starbreeze Village
    { 128, 256, 335, 313, 40.4, 63.6, 478 }, -- Pools of Arlithrien
    { 256, 256, 436, 380, 57.6, 71.1, 259 }, -- Lake Al'Ameth
    { 256, 128, 368, 443, 43.9, 74.9, 261 }, -- Gnarlpine Hold
    { 128, 120, 494, 548, 55.6, 90.9, 702 }, -- Rut'theran Village
  },
  [1439] = { -- Darkshore
    { 256, 256, 510, 0, 58.6, 16.5, 443 }, -- Ruins of Mathystra
    { 256, 256, 468, 85, 56.4, 26.2, 444 }, -- Tower of Althalaxx
    { 256, 256, 375, 94, 53.6, 33.3, 456 }, -- Cliffspring River
    { 256, 256, 365, 181, 44.9, 36.3, 446 }, -- Bashal'Aran
    { 256, 256, 318, 162, 39.2, 43.8, 442 }, -- Auberdine
    { 256, 256, 324, 306, 42.7, 57.6, 447 }, -- Ameth'Aran
    { 256, 256, 305, 412, 42.9, 77.1, 448 }, -- Grove of the Ancients
    { 256, 183, 229, 485, 34.9, 85.3, 450 }, -- Remtravel's Excavation
    { 256, 160, 329, 508, 41.4, 88.7, 449 }, -- The Master's Glaive
  },
  [1440] = { -- Ashenvale
    { 256, 256, 19, 28, 13.0, 22.1, 414 }, -- The Zoram Strand
    { 256, 320, 205, 38, 29.2, 25.8, 413 }, -- Maestra's Post
    { 146, 256, 856, 151, 93.8, 36.3, 438 }, -- Bough Shadow
    { 256, 256, 203, 158, 36.9, 36.7, 2301 }, -- Thistlefur Village
    { 256, 256, 463, 141, 56.1, 37.1, 419 }, -- The Howling Vale
    { 128, 256, 131, 137, 20.5, 40.4, 441 }, -- Lake Falathim
    { 256, 256, 392, 218, 46.4, 46.8, 424 }, -- Iris Lake
    { 288, 256, 694, 225, 81.8, 48.3, 430 }, -- Satyrnaar
    { 256, 256, 272, 251, 37.2, 51.6, 415 }, -- Astranaar
    { 256, 256, 520, 238, 60.9, 51.6, 426 }, -- Raynewood Retreat
    { 256, 256, 104, 259, 22.2, 52.8, 416 }, -- The Shrine of Aessina
    { 256, 256, 597, 258, 71.6, 59.1, 428 }, -- Night Run
    { 206, 256, 796, 311, 91.1, 59.1, 437 }, -- Warsong Lumber Camp
    { 256, 256, 189, 324, 26.7, 63.6, 417 }, -- Fire Scar Shrine
    { 256, 256, 260, 373, 33.4, 67.4, 418 }, -- The Ruins of Stardust
    { 288, 256, 356, 347, 49.4, 73.4, 421 }, -- Mystral Lake
    { 256, 256, 713, 344, 83.1, 77.5, 434 }, -- Felfire Hill
    { 256, 242, 547, 426, 69.1, 82.0, 422 }, -- Fallen Sky Lake
  },
  [1441] = { -- Thousand Needles
    { 320, 320, 0, 0, 16.2, 17.6, 480 }, -- Camp E'thok
    { 256, 256, 205, 70, 32.2, 22.5, 485 }, -- The Great Lift
    { 256, 256, 31, 155, 13.5, 34.1, 482 }, -- Highperch
    { 256, 256, 259, 131, 34.9, 36.3, 2097 }, -- Darkcloud Pinnacle
    { 256, 256, 391, 192, 47.9, 41.2, 481 }, -- Splithoof Crag
    { 256, 256, 179, 200, 30.7, 47.5, 483 }, -- The Screeching Canyon
    { 256, 256, 357, 264, 46.2, 52.8, 484 }, -- Freewind Post
    { 256, 256, 492, 250, 62.4, 55.0, 2303 }, -- Windbreak Canyon
    { 320, 368, 610, 300, 78.3, 73.0, 439 }, -- The Shimmering Flats
  },
  [1442] = { -- Stonetalon Mountains
    { 288, 256, 247, 0, 37.2, 13.5, 467 }, -- Stonetalon Peak
    { 256, 256, 390, 145, 49.2, 40.8, 464 }, -- Mirkfallon Lake
    { 320, 288, 553, 197, 69.9, 50.5, 461 }, -- Windshear Crag
    { 256, 256, 389, 320, 46.4, 58.4, 460 }, -- Sun Rock Retreat
    { 256, 384, 210, 234, 31.9, 67.0, 465 }, -- The Charred Vale
    { 288, 384, 457, 282, 60.4, 68.5, 1076 }, -- Webwinder Path
    { 128, 128, 475, 433, 54.4, 74.9, 2541 }, -- Sishir Canyon
    { 256, 128, 668, 515, 75.6, 86.8, 2537 }, -- Grimtotem Post
    { 256, 97, 718, 571, 77.3, 92.4, 2538 }, -- Camp Aparaje
    { 256, 107, 572, 561, 64.9, 92.8, 2540 }, -- Boulderslide Ravine
    { 128, 86, 663, 582, 72.9, 94.7, 2539 }, -- Malaka'jin
  },
  [1443] = { -- Desolace
    { 128, 128, 241, 6, 28.9, 8.2, 2406 }, -- Ranazjar Isle
    { 256, 256, 554, 0, 64.9, 9.4, 608 }, -- Nijel's Point
    { 256, 256, 431, 0, 54.4, 12.4, 2404 }, -- Tethris Aran
    { 360, 328, 598, 10, 75.8, 22.8, 603 }, -- Sargeron
    { 256, 256, 447, 102, 54.4, 28.1, 599 }, -- Thunder Axe Fortress
    { 256, 256, 311, 61, 40.9, 30.7, 2405 }, -- Ethel Rethor
    { 256, 256, 555, 181, 64.4, 40.4, 2407 }, -- Kormek's Hut
    { 256, 256, 607, 215, 74.4, 48.7, 609 }, -- Kolkar Village
    { 256, 288, 212, 215, 33.2, 52.0, 607 }, -- Valley of Spears
    { 288, 256, 387, 244, 50.6, 58.0, 596 }, -- Kodo Graveyard
    { 256, 256, 167, 389, 25.4, 70.4, 2408 }, -- Shadowprey Village
    { 256, 288, 590, 365, 71.1, 73.0, 604 }, -- Magram Village
    { 288, 288, 399, 380, 53.4, 79.3, 602 }, -- Mannoroc Coven
    { 256, 224, 690, 444, 80.3, 79.3, 2198 }, -- Shadowbreak Ravine
    { 256, 242, 293, 426, 38.4, 89.1, 606 }, -- Gelkis Village
  },
  [1444] = { -- Feralas
    { 256, 128, 454, 0, 51.4, 10.1, 1111 }, -- Dream Bough
    { 256, 256, 305, 0, 39.7, 10.9, 1114 }, -- Ruins of Ravenwind
    { 128, 128, 493, 70, 54.6, 16.8, 1113 }, -- Oneiros
    { 288, 256, 319, 75, 47.2, 25.4, 1119 }, -- The Twin Colossals
    { 256, 256, 690, 141, 77.3, 31.1, 1103 }, -- Gordunni Outpost
    { 128, 256, 623, 167, 67.9, 40.4, 1100 }, -- Grimtotem Compound
    { 256, 256, 454, 201, 58.9, 41.9, 2577 }, -- Dire Maul
    { 256, 256, 689, 233, 75.3, 42.3, 1099 }, -- Camp Mojache
    { 251, 256, 751, 198, 86.1, 43.0, 1137 }, -- Lower Wilds
    { 256, 256, 208, 234, 30.2, 50.1, 1120 }, -- Sardor Isle
    { 128, 128, 486, 329, 54.4, 56.9, 1105 }, -- Feral Scar Vale
    { 256, 256, 618, 298, 72.9, 61.0, 1101 }, -- The Writhing Deep
    { 256, 320, 404, 256, 46.4, 62.1, 1108 }, -- The Forgotten Coast
    { 256, 256, 540, 320, 61.4, 67.0, 2522 }, -- Ruins of Isildien
    { 128, 256, 478, 386, 53.6, 71.1, 1106 }, -- Frayfeather Highlands
    { 256, 293, 192, 375, 29.7, 79.0, 1121 }, -- Isle of Dread
  },
  [1445] = { -- Dustwallow Marsh
    { 256, 256, 660, 21, 75.6, 17.6, 2079 }, -- Alcaz Island
    { 288, 288, 230, 0, 36.9, 22.8, 496, 499, 507 }, -- Brackenwall Village / Darkmist Cavern / Bluefen
    { 256, 320, 422, 0, 53.9, 22.8, 502, 518, 504, 516 }, -- Witch Hill / Dreadmurk Shore / North Point Tower / Dustwallow Bay
    { 512, 256, 239, 189, 44.4, 48.7, 2302, 501, 517 }, -- The Quagmire / Beezil's Wreck / Tidefury Cove
    { 256, 256, 534, 224, 68.1, 51.3, 513, 503 }, -- Theramore Isle / Sentry Point
    { 256, 256, 257, 313, 36.9, 61.4, 509, 508, 498, 510 }, -- The Den of Flame / Stonemaul Ruins / Bloodfen Burrow / The Dragonmurk
    { 288, 256, 367, 381, 52.6, 75.2, 511, 517 }, -- Wyrmbog / Tidefury Cove
  },
  [1446] = { -- Tanaris
    { 256, 256, 254, 0, 37.4, 12.7, 978 }, -- Zul'Farrak
    { 256, 256, 592, 75, 66.9, 21.3, 977 }, -- Steamwheedle Port
    { 128, 256, 533, 104, 59.9, 24.7, 1937 }, -- Noonshade Ruins
    { 256, 256, 421, 91, 51.1, 27.3, 976 }, -- Gadgetzan
    { 256, 256, 299, 100, 39.9, 28.4, 979 }, -- Sandsorrow Watch
    { 128, 256, 611, 147, 66.9, 33.3, 986 }, -- Zalashji's Den
    { 256, 256, 509, 168, 59.6, 37.8, 985 }, -- Waterspring Field
    { 256, 256, 363, 194, 45.7, 42.7, 1939 }, -- Abyssal Sands
    { 256, 256, 252, 199, 34.7, 45.7, 982 }, -- The Noxious Lair
    { 128, 256, 473, 234, 53.1, 45.7, 1938 }, -- Broken Pillar
    { 256, 256, 629, 220, 71.6, 47.2, 1336 }, -- Lost Rigger Cove
    { 256, 256, 561, 256, 64.1, 49.4, 2300 }, -- Caverns of Time
    { 256, 256, 325, 289, 41.9, 56.1, 983 }, -- Dunemaul Compound
    { 256, 256, 499, 293, 62.4, 59.5, 1940 }, -- Southbreak Shore
    { 256, 256, 203, 286, 30.7, 62.5, 980 }, -- Thistleshrub Valley
    { 256, 256, 395, 346, 46.7, 65.1, 984 }, -- Eastmoon Ruins
    { 256, 256, 323, 359, 40.2, 71.5, 992 }, -- Southmoon Ruins
    { 256, 256, 449, 372, 54.4, 70.7, 981 }, -- The Gaping Chasm
    { 256, 234, 291, 434, 36.9, 80.5, 990 }, -- Valley of the Watchers
    { 256, 157, 445, 511, 54.9, 91.7, 987 }, -- Land's End Beach
  },
  [1447] = { -- Azshara
    { 576, 256, 366, 0, 63.9, 11.2, 1230 }, -- Jagged Reef
    { 256, 256, 478, 44, 57.9, 18.0, 1219 }, -- Legashi Encampment
    { 256, 256, 644, 40, 76.6, 19.5, 2497 }, -- Bitter Reaches
    { 256, 256, 422, 95, 46.9, 28.4, 1225 }, -- Ursolan
    { 256, 256, 499, 119, 60.9, 28.8, 1220 }, -- Thalassian Base Camp
    { 128, 256, 818, 107, 88.3, 30.3, 1229 }, -- Tower of Eldara
    { 256, 288, 250, 106, 37.7, 37.4, 1769 }, -- Timbermaw Hold
    { 256, 256, 681, 153, 76.6, 41.2, 1226 }, -- Temple of Arkkoran
    { 256, 256, 404, 194, 45.7, 46.0, 1228 }, -- The Shattered Strand
    { 256, 256, 84, 229, 21.5, 50.5, 1237 }, -- Valormok
    { 288, 288, 238, 221, 36.7, 54.3, 1221 }, -- Ruins of Eldarath
    { 288, 320, 479, 201, 58.9, 54.6, 1227 }, -- Bay of Storms
    { 256, 256, 77, 331, 20.7, 60.3, 1236 }, -- Haldarr Encampment
    { 256, 256, 191, 369, 29.4, 71.5, 1233 }, -- Forlorn Ridge
    { 384, 256, 389, 353, 58.4, 71.9, 1231 }, -- Southridge Beach
    { 256, 246, 35, 422, 17.5, 74.9, 1235 }, -- Shadowsong Shrine
    { 320, 239, 296, 429, 43.2, 80.1, 1234 }, -- Lake Mennar
    { 256, 128, 552, 499, 70.6, 85.0, 1232 }, -- Ravencrest Monument
    { 512, 128, 396, 540, 58.1, 91.7, 1256 }, -- The Ruined Reaches
  },
  [1448] = { -- Felwood
    { 256, 256, 483, 0, 63.4, 10.9, 1762 }, -- Felpaw Village
    { 256, 256, 330, 29, 41.2, 18.0, 2618 }, -- Jadefire Run
    { 256, 256, 420, 54, 50.1, 23.6, 1767 }, -- Irontree Woods
    { 256, 256, 548, 90, 62.1, 24.3, 1998 }, -- Talonbranch Glade 
    { 256, 256, 307, 123, 42.2, 35.2, 1766 }, -- Shatter Scar Vale
    { 256, 256, 292, 263, 42.4, 48.7, 1765 }, -- Bloodvenom Falls
    { 256, 128, 271, 331, 36.4, 59.9, 1763 }, -- Jaedenar
    { 256, 256, 297, 381, 37.9, 69.2, 2481 }, -- Ruins of Constellas
    { 256, 239, 405, 429, 51.6, 79.7, 2479 }, -- Emerald Sanctuary
    { 256, 203, 332, 465, 41.2, 82.7, 2480 }, -- Jadefire Glen
    { 256, 159, 496, 509, 57.6, 87.9, 2478 }, -- Morlos'Aran
    { 256, 135, 408, 533, 49.2, 91.3, 1761 }, -- Deadwood Village
  },
  [1449] = { -- Un'Goro Crater
    { 576, 288, 160, 6, 50.6, 20.6, 538 }, -- Lakkari Tar Pits
    { 288, 288, 582, 67, 72.4, 34.8, 1943 }, -- Ironstone Plateau
    { 320, 384, 121, 151, 30.2, 50.1, 543 }, -- Golakka Hot Springs
    { 320, 288, 367, 178, 50.4, 49.8, 537 }, -- Fire Plume Ridge
    { 320, 384, 560, 240, 69.6, 63.2, 1942 }, -- The Marshlands
    { 384, 288, 158, 368, 37.2, 74.1, 539 }, -- Terror Run
    { 384, 288, 367, 380, 51.6, 80.1, 540 }, -- The Slithering Scar
  },
  [1450] = { -- Moonglade
    { 576, 512, 244, 89, 53.1, 51.6, 493, 656, 2362, 2361 }, -- Moonglade / Lake Elune'ara / Shrine of Remulos / Nighthaven
  },
  [1451] = { -- Silithus
    { 320, 288, 103, 23, 23.2, 17.6, 2740 }, -- The Crystal Vale
    { 512, 320, 264, 11, 44.9, 24.3, 2742 }, -- Hive'Ashi
    { 320, 256, 343, 196, 50.2, 48.5, 2739 }, -- Twilight Base Camp
    { 384, 384, 499, 64, 62.4, 53.1, 2738 }, -- Southwind Village
    { 384, 512, 96, 143, 24.7, 58.4, 2743 }, -- Hive'Zora
    { 512, 384, 244, 284, 57.1, 80.5, 2744 }, -- Hive'Regal
    { 288, 256, 115, 412, 28.9, 95.1, 2737 }, -- The Scarab Wall
  },
  [1452] = { -- Winterspring
    { 256, 256, 368, 7, 49.4, 12.7, 2241 }, -- Frostsaber Rock
    { 256, 256, 555, 27, 64.6, 17.2, 2242 }, -- The Hidden Grove
    { 256, 256, 392, 137, 49.7, 28.4, 2253 }, -- Starfall Village
    { 256, 256, 222, 172, 33.4, 36.7, 2246 }, -- Frostfire Hot Springs
    { 256, 128, 617, 158, 68.4, 36.7, 2244 }, -- Winterfall Village
    { 256, 256, 509, 107, 60.9, 37.8, 2255 }, -- Everlook
    { 256, 128, 229, 243, 40.2, 43.4, 2243 }, -- Timbermaw Post
    { 256, 256, 401, 198, 53.1, 43.4, 2251 }, -- Lake Kel'Theril
    { 128, 256, 611, 242, 68.1, 45.7, 2247 }, -- Ice Thistle Hills
    { 256, 256, 493, 258, 58.4, 58.0, 2245 }, -- Mazthoril
    { 256, 256, 593, 340, 65.4, 61.8, 2250 }, -- Owl Wing Thicket
    { 256, 256, 523, 376, 61.9, 68.5, 2249 }, -- Frostwhisper Gorge
    { 256, 227, 447, 441, 57.9, 83.1, 2256, 16005 }, -- Darkwhisper Gorge / Darkwhisper Gorge
  },
  [2482] = { -- Mount Hyjal
    { 390, 395, 612, 69, 78.4, 35.2, 16849 }, -- Summit of Eternity
    { 361, 334, 379, 79, 54.4, 37.3, 16866 }, -- Dae'gun
    { 321, 362, 195, 110, 33.8, 42.3, 17145 }, -- Cradle of Tranquility
    { 258, 338, 0, 197, 13.9, 49.9, 16848 }, -- Elderwild
    { 218, 247, 138, 213, 24.2, 52.7, 16868 }, -- Mourning's Rest
    { 254, 214, 380, 285, 50.6, 59.1, 16867 }, -- Shrine of Aviana
    { 430, 305, 42, 363, 28.8, 70.6, 17144 }, -- Malorne's Retreat
    { 502, 340, 488, 328, 70.6, 73.0, 16853 }, -- Tainted Foothills
    { 307, 287, 313, 381, 46.2, 76.8, 17050 }, -- Felblood Scar
  },
  [2521] = { -- Zephras Isle
    { 0, 0, 0, 0, 48.8, 18.6, 17678, 16635 }, -- Thendal Standing Stones / Thendal Village
    { 0, 0, 0, 0, 42.8, 22.0, 16635 }, -- Thendal Village
    { 237, 265, 475, 14, 58.0, 28.3, 16833 }, -- Ruins of Ban'aethal
    { 325, 267, 250, 22, 41.1, 29.6, 16622 }, -- Thendal Grove
    { 194, 150, 381, 169, 45.8, 38.8, 17676 }, -- Windsong Standing Stones
    { 290, 217, 494, 122, 60.3, 38.8, 16631 }, -- Shadowgale Forest
    { 302, 257, 248, 192, 44.5, 44.6, 16624 }, -- Shen'dar Village
    { 207, 206, 398, 230, 51.8, 47.3, 16625 }, -- Windsong Lake
    { 207, 185, 526, 252, 62.3, 50.3, 16629 }, -- Shrine of Akir
    { 227, 239, 652, 222, 71.1, 49.6, 16630 }, -- Rohashi Spires
    { 141, 147, 415, 289, 49.9, 54.9, 16636 }, -- Falaath Village
    { 0, 0, 0, 0, 49.2, 62.0, 16623 }, -- Shen'dar Highlands
    { 198, 152, 298, 351, 40.6, 64.0, 17674 }, -- West Pylon Watchtower
    { 0, 0, 0, 0, 60.0, 66.6, 16626 }, -- Gustberry Lowlands
    { 209, 191, 600, 357, 70.0, 67.1, 17675 }, -- East Pylon Watchtower
    { 158, 141, 457, 339, 48.1, 69.1, 17677 }, -- Overlook Standing Stones
    { 302, 336, 479, 332, 62.7, 78.7, 16638, 16628 }, -- Valanaar / Valanaar Skydocks
    { 146, 180, 460, 453, 54.0, 81.2, 17684 }, -- Fairweather Stables
    { 212, 271, 350, 372, 46.8, 82.0, 16663 }, -- Windfield Orchard
  },
  [2548] = { -- Riverglades
    { 277, 291, 493, 0, 65.7, 16.4, 16726 }, -- Bolder'ok
    { 334, 313, 309, 0, 44.4, 26.5, 17780 }, -- Krol'dok Stronghold
    { 323, 318, 633, 52, 76.2, 34.2, 16731 }, -- Windstead
    { 343, 314, 125, 98, 27.5, 43.9, 16685 }, -- Twilight's Shroud
    { 0, 0, 0, 0, 52.3, 45.5, 16734 }, -- Elbrim's Farm
    { 213, 200, 504, 215, 58.7, 46.0, 16743 }, -- Rog'mar
    { 230, 274, 371, 215, 46.1, 51.3, 16723 }, -- Sunnyglade
    { 261, 310, 625, 266, 76.5, 51.8, 16727 }, -- Powderfuse Port
    { 182, 210, 292, 291, 38.1, 61.0, 16736 }, -- Turner's Logging Camp
    { 382, 302, 25, 320, 27.3, 62.6, 16737 }, -- Bristle Hills
    { 220, 186, 499, 330, 60.0, 64.3, 16729 }, -- Terral's Watch
    { 228, 195, 444, 413, 54.2, 77.6, 16725 }, -- Wheeler's Grange
    { 338, 261, 292, 407, 44.8, 81.0, 16735 }, -- Meadowsbrook
    { 241, 241, 544, 427, 64.8, 82.9, 16724 }, -- Farholde Keep
  },
  [2652] = { -- Shen'dralas
    { 620, 344, 81, 0, 39.0, 25.7, 2657 }, -- Valley of Bones
    { 334, 415, 583, 0, 74.9, 31.1, 16677 }, -- Bristleback Retreat
    { 316, 301, 150, 178, 30.7, 49.2, 16678 }, -- Evenshade's Overlook
    { 257, 229, 495, 255, 62.2, 55.3, 16675 }, -- Magram Front
    { 327, 488, 339, 180, 50.1, 63.5, 16651 }, -- Shen'dralas
    { 317, 331, 570, 323, 72.7, 73.1, 16742 }, -- Forlorn Gardens
    { 344, 306, 125, 362, 29.6, 77.1, 16676 }, -- Outcast Hideaway
  },
}
