<p align="center">
  <img src="screenshots/logo.png" alt="Books on Map Forever" width="320">
</p>

<h1 align="center">Books on map (Forever)</h1>

<p align="center">
  <strong>Every library book of WoW Forever on your map, with a route, a guide for every race and a hardcore mode.</strong><br>
  <em>Tous les livres de la bibliothèque de WoW Forever sur votre carte, avec une route, un guide par race et un mode hardcore.</em>
</p>

<p align="center">
  <a href="#english">English</a> · <a href="#français">Français</a> · <a href="https://www.curseforge.com/wow/addons/books-on-map-forever">CurseForge</a> · <a href="https://discord.com/invite/2WXxyC84NJ">Discord</a>
</p>

<p align="center">
  <img src="screenshots/books_on_map_animated.gif" alt="Books on Map Forever" width="900">
</p>

## English

Books on map shows every library book on your world map and minimap, checks them off as you collect them, and tracks your progress toward the library rewards. It is also an exploration companion: it lists the areas you haven't discovered yet in every zone and guides you there.

**Version 3.0.0** brings an all-new interface, a hardcore mode, a guide for every race and an animated first launch.

### Features

- **New interface:** one window with a menu, your books as cards, a progress ring, your next reward, and a search by book or place. It always opens on your books, and Escape closes it.
- **Hardcore mode:** detected on a hardcore realm or chosen in the settings, with its own colors, one to three skulls on the dangerous books, an advised level for each one and a safer order.
- **Race guides:** Alliance, Horde and every race, Skyborne included, in normal and in hardcore mode.
- **First launch:** choose your faction and your mode in an animated window, once for each new character.
- **Map and minimap:** every book at its exact location.
- **Automatic detection:** books in your bags and books handed in to the library are checked off automatically.
- **Optimized route:** a tracker with an arrow and the distance to your next missing book, with optional Shortest Path guidance or TomTom waypoints.
- **Group mode:** see which books your group members still need, if they use the addon too.
- **Rewards:** follow your progress toward the necklace (10 books), the ring (20 books), the bow, crest or light (25 books), and the necklace or shield (35 books).
- **Collection alerts:** a notification for each book found, and a bigger one with a completion sound at each reward goal.
- **Nearby alert:** a notification with a ping when a missing book is within 50 yards. You can turn it off in the settings.
- **Filters:** hide collected books, or show only the sets for your level.
- **Exploration companion:** an Exploration tab lists every zone, sorted by continent, with the areas you haven't discovered yet and your progress. 576 areas across 44 zones, including Mount Hyjal, Riverglades, Shen'dralas and Zephras Isle.
- **Built-in exploration guide:** Explore my zone or Nearest area opens a window with an arrow and the distance to the next area. It moves on by itself as you discover areas. No other addon needed.
- **Areas on the map:** an option marks every undiscovered area on the map (off by default). The guide's next area always shows in gold.
- **Discovery alerts:** a card for each new area and for each zone fully explored.
- **History, characters and guild:** the date of each book with a progress curve, the books of every character on your account, and a leaderboard of your guildmates who use the addon.
- **Chat links:** book names become clickable links for players who have the addon.
- **Two themes:** the addon's own animated look, or the game's Forever interface.
- **Gamepad and key bindings:** browse the windows with a gamepad, and bind keys to the main actions.
- **Ten languages:** English, French, German, Spanish, Italian, Portuguese, Russian, Korean, Simplified Chinese and Traditional Chinese. The addon follows your game language, or you can pick another one in the menu at the top of the window.
- **Modules:** Exploration, Group, Guild, History and Characters can each be turned off.
- **One unconfirmed book:** The Liminal and the Arcane is listed apart with a warning, because it may not be lootable. It doesn't count in the 39 books.
- **Data broker support:** works with Titan Panel, ChocolateBar, ElvUI, Bazooka and similar addons.

### Screenshots

<p align="center">
  <img src="screenshots/01_banner.jpg" alt="Books on Map Forever" width="900"><br><br>
  <img src="screenshots/02_book_tracker.jpg" alt="Book tracker" width="900"><br><br>
  <img src="screenshots/03_map_and_route.jpg" alt="Map and route" width="900"><br><br>
  <img src="screenshots/04_hardcore.jpg" alt="Hardcore mode" width="900"><br><br>
  <img src="screenshots/05_race_guides.jpg" alt="Race guides" width="900"><br><br>
  <img src="screenshots/06_rewards.jpg" alt="Rewards" width="900"><br><br>
  <img src="screenshots/07_exploration.jpg" alt="Exploration" width="900"><br><br>
  <img src="screenshots/08_group_and_guild.jpg" alt="Group and guild" width="900"><br><br>
  <img src="screenshots/09_first_launch.jpg" alt="First launch" width="900"><br><br>
  <img src="screenshots/10_two_themes.jpg" alt="Two themes" width="900">
</p>

### Installation

Copy the `Books_on_map_Forever` folder into `Interface\AddOns`, then restart the game.

### Mouse controls

| Where | Action | Result |
|---|---|---|
| Map or minimap icon | Click | Open the actions of that book |
| Map or minimap icon | Shift-click | Mark the book as collected |
| Map or minimap icon | Right-click | Guide with Shortest Path, or add a TomTom waypoint |
| Book list | Click | Open the map at the book's location |
| Book list | Right-click | Guide with Shortest Path, or add a TomTom waypoint |
| Exploration tab, zone | Click | Open the map of that zone |
| Exploration tab, zone | Right-click | Guide through every undiscovered area of the zone |
| Undiscovered area on the map | Right-click | Guide to that area |
| Minimap button | Left-click | Open the book list |
| Minimap button | Right-click | Show or hide the map icons |

### Commands

You can use `/bom` or `/books`.

| Command | What it does |
|---|---|
| `/bom` | Open the book list and options |
| `/bom list` | Print every book with its location |
| `/bom next` | Show the nearest missing book |
| `/bom route` | Turn the optimized route on or off |
| `/bom route list` | Print the route in chat |
| `/bom route guide` | Send the route to Shortest Path, or to TomTom if Shortest Path is not available |
| `/bom route tomtom` | Send the route to TomTom |
| `/bom recalc` | Recalculate the route, starting on the book closest to you (usable in macros) |
| `/bom share [group\|guild\|say] [missing]` | Share your progress in chat, and optionally your missing books |
| `/bom done N` / `/bom undo N` | Mark book number N as collected or not collected |
| `/bom toggle` | Show or hide the map icons |
| `/bom minimap` | Show or hide the minimap button |
| `/bom explore` | Open the Exploration tab |
| `/bom explore next` | Guide to the nearest undiscovered area |
| `/bom explore guide` | Guide through every undiscovered area of your zone |
| `/bom explore reset` | Forget the areas counted as discovered by mistake (flown over before 2.5.2) |
| `/bom history`, `alts`, `guild`, `group`, `rewards` | Open that tab |
| `/bom guide` | Open the race guides |
| `/bom settings` | Open the settings |
| `/bom intro` | Play the introduction again |
| `/bom new` | Show what's new in this version |
| `/bom welcome` | Open the welcome page again |
| `/bom version [on\|off]` | Show your version, or turn the new version message on or off |
| `/bom test` | Preview the reward goal and nearby alerts |
| `/bom bug` | Get the link to report a bug on Discord |
| `/bom reset` | Reset your list |

### Optional addons

- [Shortest Path Forever](https://github.com/cjber/shortest-path-forever) guides you to your books, using the fastest way there. It is used first when installed. The exploration guide doesn't need it.
- [TomTom](https://www.curseforge.com/wow/addons/tomtom) adds waypoints.
- [OpenMap](https://github.com/openmap-world/openmap) gives you one seamless world map. The book icons stay visible on top of it.

Books on map works without them.

### Language feedback

Spotted a wrong or awkward translation? Leave a comment on CurseForge or come tell us on [Discord](https://discord.com/invite/2WXxyC84NJ).

### Copyright

Copyright (c) 2026 Daeler. All rights reserved. The libraries in the `Libs` folder belong to their respective authors.

---

## Français

Books on map affiche tous les livres de la bibliothèque sur la carte du monde et la minimap, les coche quand vous les ramassez et suit votre progression vers les récompenses de la bibliothèque. C'est aussi un compagnon d'exploration : il liste les sous-zones pas encore découvertes de chaque zone et vous y guide.

**La version 3.0.0** apporte une toute nouvelle interface, un mode hardcore, un guide pour chaque race et un premier lancement animé.

Les captures d'écran sont [plus haut](#screenshots).

### Fonctionnalités

- **Nouvelle interface :** une seule fenêtre avec un menu, vos livres en cartes, un anneau de progression, votre prochaine récompense et une recherche par livre ou par lieu. Elle s'ouvre toujours sur vos livres, et Échap la ferme.
- **Mode hardcore :** détecté sur un royaume hardcore ou choisi dans les réglages, avec ses propres couleurs, un à trois crânes sur les livres dangereux, un niveau conseillé pour chacun et un ordre plus sûr.
- **Guides par race :** Alliance, Horde et chaque race, Skyborne compris, en normal et en hardcore.
- **Premier lancement :** choisissez votre faction et votre mode dans une fenêtre animée, une fois pour chaque nouveau personnage.
- **Carte et minimap :** chaque livre à son emplacement exact.
- **Détection automatique :** les livres dans vos sacs et ceux rendus à la bibliothèque sont cochés tout seuls.
- **Route optimisée :** un suivi avec une flèche et la distance jusqu'au prochain livre manquant, avec un guidage Shortest Path ou des points TomTom en option.
- **Mode groupe :** voyez les livres qui manquent aux membres de votre groupe, s'ils utilisent aussi l'addon.
- **Récompenses :** suivez votre progression vers le collier (10 livres), l'anneau (20 livres), l'arc, l'écu ou la lueur (25 livres), et le collier ou le bouclier (35 livres).
- **Alertes de collection :** une notification par livre trouvé, et une plus grande avec un son de complétion à chaque palier de récompense.
- **Alerte de proximité :** une notification avec un ping quand un livre manquant est à moins de 50 mètres. Vous pouvez la désactiver dans les réglages.
- **Filtres :** masquez les livres ramassés ou affichez seulement les séries de votre niveau.
- **Compagnon d'exploration :** un onglet Exploration liste chaque zone, par continent, avec les sous-zones pas encore découvertes et votre progression. 576 sous-zones dans 44 zones, dont le Mont Hyjal, Riverglades, Shen'dralas et Zephras Isle.
- **Guidage d'exploration intégré :** Explorer ma zone ou Sous-zone la plus proche ouvre une fenêtre avec une flèche et la distance jusqu'à la prochaine sous-zone. Il passe tout seul à la suivante à chaque découverte. Aucun autre addon nécessaire.
- **Sous-zones sur la carte :** une option marque toutes les sous-zones non découvertes sur la carte (désactivée par défaut). La prochaine étape du guidage s'affiche toujours en doré.
- **Alertes de découverte :** une carte pour chaque nouvelle sous-zone et pour chaque zone entièrement explorée.
- **Historique, personnages et guilde :** la date de chaque livre avec une courbe de progression, les livres de tous les personnages du compte, et un classement des membres de la guilde qui utilisent l'addon.
- **Liens dans le chat :** les noms de livres deviennent des liens cliquables pour les joueurs qui ont l'addon.
- **Deux thèmes :** l'interface animée de l'addon, ou l'interface Forever du jeu.
- **Manette et raccourcis :** parcourez les fenêtres à la manette et associez des touches aux actions principales.
- **Dix langues :** anglais, français, allemand, espagnol, italien, portugais, russe, coréen, chinois simplifié et chinois traditionnel. L'addon suit la langue de votre jeu, ou vous pouvez en choisir une autre dans le menu en haut de la fenêtre.
- **Modules :** Exploration, Groupe, Guilde, Historique et Personnages se désactivent un par un.
- **Un livre non confirmé :** « Le liminal et l’arcane » est listé à part avec un avertissement, car il n'est peut-être pas ramassable. Il ne compte pas dans les 39 livres.
- **Compatible Data Broker :** fonctionne avec Titan Panel, ChocolateBar, ElvUI, Bazooka et les addons similaires.

### Installation

Copiez le dossier `Books_on_map_Forever` dans `Interface\AddOns`, puis relancez le jeu.

### Commandes à la souris

| Où | Action | Résultat |
|---|---|---|
| Icône sur la carte ou la minimap | Clic | Ouvrir les actions de ce livre |
| Icône sur la carte ou la minimap | Maj+clic | Marquer le livre comme ramassé |
| Icône sur la carte ou la minimap | Clic droit | Guider avec Shortest Path, ou ajouter un point TomTom |
| Liste des livres | Clic | Ouvrir la carte à l'emplacement du livre |
| Liste des livres | Clic droit | Guider avec Shortest Path, ou ajouter un point TomTom |
| Onglet Exploration, zone | Clic | Ouvrir la carte de cette zone |
| Onglet Exploration, zone | Clic droit | Guider à travers toutes les sous-zones non découvertes de la zone |
| Sous-zone non découverte sur la carte | Clic droit | Guider jusqu'à cette sous-zone |
| Bouton de la minimap | Clic gauche | Ouvrir la liste des livres |
| Bouton de la minimap | Clic droit | Afficher ou masquer les icônes de la carte |

### Commandes

Vous pouvez utiliser `/bom` ou `/books`.

| Commande | Effet |
|---|---|
| `/bom` | Ouvrir la liste des livres et les options |
| `/bom list` | Afficher tous les livres avec leur emplacement |
| `/bom next` | Afficher le livre manquant le plus proche |
| `/bom route` | Activer ou désactiver la route optimisée |
| `/bom route list` | Afficher la route dans le chat |
| `/bom route guide` | Envoyer la route à Shortest Path, ou à TomTom si Shortest Path n'est pas disponible |
| `/bom route tomtom` | Envoyer la route à TomTom |
| `/bom recalc` | Recalculer la route en commençant par le livre le plus proche (utilisable dans une macro) |
| `/bom share [group\|guild\|say] [missing]` | Partager votre progression dans le chat, et éventuellement vos livres manquants |
| `/bom done N` / `/bom undo N` | Marquer le livre numéro N comme ramassé ou non ramassé |
| `/bom toggle` | Afficher ou masquer les icônes de la carte |
| `/bom minimap` | Afficher ou masquer le bouton de la minimap |
| `/bom explore` | Ouvrir l'onglet Exploration |
| `/bom explore next` | Guider jusqu'à la sous-zone non découverte la plus proche |
| `/bom explore guide` | Guider à travers toutes les sous-zones non découvertes de votre zone |
| `/bom explore reset` | Oublier les sous-zones comptées comme découvertes par erreur (survolées avant la 2.5.2) |
| `/bom history`, `alts`, `guild`, `group`, `rewards` | Ouvrir cet onglet |
| `/bom guide` | Ouvrir les guides par race |
| `/bom settings` | Ouvrir les réglages |
| `/bom intro` | Revoir l'introduction |
| `/bom new` | Voir les nouveautés de cette version |
| `/bom welcome` (ou `/bom bvn`) | Rouvrir la page d'accueil |
| `/bom version [on\|off]` | Afficher votre version, ou activer ou couper le message de nouvelle version |
| `/bom test` | Prévisualiser les alertes de palier et de proximité |
| `/bom bug` | Obtenir le lien pour signaler un bug sur Discord |
| `/bom reset` | Réinitialiser votre liste |

### Addons optionnels

- [Shortest Path Forever](https://github.com/cjber/shortest-path-forever) vous guide jusqu'à vos livres par le chemin le plus rapide. Il est utilisé en priorité s'il est installé. Le guidage d'exploration n'en a pas besoin.
- [TomTom](https://www.curseforge.com/wow/addons/tomtom) ajoute les points de passage.
- [OpenMap](https://github.com/openmap-world/openmap) offre une carte du monde d'un seul tenant. Les icônes des livres restent visibles par-dessus.

Books on map fonctionne sans eux.

### Retours sur les langues

Une traduction vous semble fausse ou maladroite ? Laissez un commentaire sur CurseForge ou passez sur le [Discord](https://discord.com/invite/2WXxyC84NJ).

### Droits d'auteur

Copyright (c) 2026 Daeler. Tous droits réservés. Les bibliothèques du dossier `Libs` appartiennent à leurs auteurs respectifs.
