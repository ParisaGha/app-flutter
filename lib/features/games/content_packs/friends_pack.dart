/// Paid content pack "Freunde & Insider" (entitlement `friends_pack`).
///
/// Adds 40 extra prompts to every game. The screens mix them into the
/// normal decks when `PartyStore.hasFriendsPack` is `true`.
library;

import 'package:prove_it/features/games/bomb/data/bomb_category_bank.dart';
import 'package:prove_it/features/games/imposter/data/imposter_word_bank.dart';

const friendsWords = <ImposterWord>[
  ('Insiderwitz', 'Inside joke', 'Abkürzung', 'Shortcut'),
  ('Gruppenchat', 'Group chat', 'Echo', 'Echo'),
  ('Sprachnachricht', 'Voice message', 'Umweg', 'Detour'),
  ('Einladung', 'Invitation', 'Tür', 'Door'),
  ('Mitternachtssnack', 'Midnight snack', 'Reserve', 'Reserve'),
  ('Überraschungsparty', 'Surprise party', 'Timing', 'Timing'),
  ('Sofakissen', 'Couch cushion', 'Landung', 'Landing'),
  ('Lichterkette', 'String lights', 'Muster', 'Pattern'),
  ('Disco-Kugel', 'Disco ball', 'Streuung', 'Scatter'),
  ('Fotobox', 'Photo booth', 'Moment', 'Moment'),
  ('Playlist', 'Playlist', 'Reihenfolge', 'Sequence'),
  ('Gästeliste', 'Guest list', 'Filter', 'Filter'),
  ('Kaffeedate', 'Coffee date', 'Pause', 'Break'),
  ('Gemeinschaftsküche', 'Shared kitchen', 'Kreuzung', 'Crossroads'),
  ('Mitfahrgelegenheit', 'Carpool', 'Etappe', 'Leg'),
  ('Gruppenfoto', 'Group photo', 'Abstand', 'Distance'),
  ('Wanderkarte', 'Hiking map', 'Plan B', 'Plan B'),
  ('Karaokeabend', 'Karaoke night', 'Mut', 'Courage'),
  ('Sitzordnung', 'Seating plan', 'Nachbarschaft', 'Neighborhood'),
  ('Maskenball', 'Masquerade ball', 'Wechsel', 'Switch'),
  ('Hausparty', 'House party', 'Grenze', 'Boundary'),
  ('Wichteln', 'Secret Santa', 'Zufall', 'Chance'),
  ('Schallplattenspieler', 'Record player', 'Kreis', 'Circle'),
  ('Essenslieferung', 'Food delivery', 'Wartezeit', 'Delay'),
  ('Mitbringsel', 'Host gift', 'Geste', 'Gesture'),
  ('Handyladestation', 'Phone charging station', 'Nachschub', 'Supply'),
  ('Noch-eine-Runde', 'One more round', 'Verlängerung', 'Extension'),
  ('Abschiedsfoto', 'Farewell photo', 'Schlussstrich', 'Closing line'),
  ('Klappstuhl', 'Folding chair', 'Reserve', 'Backup'),
  ('Kühlbox', 'Cooler', 'Transport', 'Transit'),
  ('Zugticket', 'Train ticket', 'Fenster', 'Window'),
  ('Stadtführung', 'City tour', 'Spur', 'Trail'),
  ('Zeitkapsel', 'Time capsule', 'Frist', 'Deadline'),
  ('Freundschaftsarmband', 'Friendship bracelet', 'Verbindung', 'Connection'),
  ('Korbdecke', 'Picnic blanket', 'Insel', 'Island'),
  ('Kostümkiste', 'Costume box', 'Verwandlung', 'Transformation'),
  ('Kartenstapel', 'Stack of cards', 'Ordnung', 'Order'),
  ('Sitzsack', 'Beanbag', 'Gewicht', 'Weight'),
  ('Luftmatratze', 'Air mattress', 'Höhe', 'Height'),
  ('Filmplakat', 'Movie poster', 'Versprechen', 'Promise'),
];

const friendsCategories = <BombCategory>[
  ('Ausreden fürs Zuspätkommen zur Party', 'Excuses for being late to a party'),
  (
    'Dinge, die bei einem WG-Abend auf dem Tisch landen',
    'Things that end up on the table on a shared-flat night',
  ),
  (
    'Mitbringsel für einen spontanen Spieleabend',
    'Things to bring to a spontaneous game night',
  ),
  ('Themen für eine Kostümparty', 'Costume party themes'),
  ('Spitznamen für einen Gruppenchat', 'Nicknames for a group chat'),
  (
    'Dinge, die in einem chaotischen Gruppenchat passieren',
    'Things that happen in a chaotic group chat',
  ),
  ('Kleinigkeiten für ein Wichtelgeschenk', 'Small Secret Santa gifts'),
  ('Gründe, warum niemand gehen will', 'Reasons nobody wants to leave'),
  (
    'Dinge, die bei einem Filmabend schiefgehen können',
    'Things that can go wrong on a movie night',
  ),
  (
    'Aktivitäten für sechs Freunde an einem freien Abend',
    'Things six friends can do on a free evening',
  ),
  (
    'Gründe für eine spontane Gruppenreise',
    'Reasons to take a spontaneous group trip',
  ),
  (
    'Dinge, die ein guter Gastgeber bereitstellt',
    'Things a good host provides',
  ),
  (
    'Dinge für eine improvisierte Fotobox',
    'Things for an improvised photo booth',
  ),
  (
    'Absprachen vor einem gemeinsamen Urlaub',
    'Things to agree on before a group vacation',
  ),
  (
    'Dinge, die man für einen Freund aufbewahrt',
    'Things you keep for a friend',
  ),
  (
    'Mögliche Namen für ein gemeinsames Quizteam',
    'Possible names for a pub quiz team',
  ),
  ('Gemeinsame Aktivitäten im Sommer', 'Activities to do together in summer'),
  (
    'Dinge, die Freunde vor einer Überraschung geheim halten',
    'Things friends keep secret before a surprise',
  ),
  ('Snacks, die sich gut teilen lassen', 'Snacks that are easy to share'),
  ('Kleine Aufgaben für einen Spieleabend', 'Small tasks for game night'),
  (
    'Gründe, jemanden in eine Gruppe einzuladen',
    'Reasons to invite someone to a group',
  ),
  ('Orte für ein Treffen nach Feierabend', 'Places to meet after work'),
  (
    'Dinge, die man bei Freunden versehentlich liegen lässt',
    'Things accidentally left at a friend\'s house',
  ),
  ('Dinge bei einem Karaokeabend', 'Things at a karaoke night'),
  ('Reaktionen auf einen überraschenden Sieg', 'Reactions to a surprising win'),
  (
    'Dinge, die jemand für die ganze Gruppe organisiert',
    'Things someone organizes for the whole group',
  ),
  (
    'Ungewöhnliche Zutaten für gemeinsame Pizza',
    'Unusual toppings for a shared pizza',
  ),
  (
    'Dinge für einen Regentag mit Freunden',
    'Things to do with friends on a rainy day',
  ),
  (
    'Dinge, wegen denen eine Gruppe lachen muss',
    'Things that make a group laugh',
  ),
  (
    'Arten, einer Freundin oder einem Freund Danke zu sagen',
    'Ways to thank a friend',
  ),
  (
    'Orte, an denen ein Gruppenfoto entstehen könnte',
    'Places to take a group photo',
  ),
  ('Gründe, ein Treffen zu verschieben', 'Reasons to postpone a get-together'),
  (
    'Gegenstände für eine spontane Schnitzeljagd',
    'Objects for an improvised scavenger hunt',
  ),
  ('Ideen für eine gemeinsame Tradition', 'Ideas for a shared tradition'),
  (
    'Kleinigkeiten, die einen Spieleabend gemütlicher machen',
    'Small things that make a game night cozier',
  ),
  (
    'Mögliche Preise für ein privates Turnier',
    'Possible prizes for a friendly tournament',
  ),
  (
    'Gegenstände, die in einer WG ständig wandern',
    'Objects that keep moving around a shared flat',
  ),
  ('Fragen für ein Kennenlernspiel', 'Questions for an icebreaker game'),
  (
    'Themen für einen selbst erfundenen Feiertag',
    'Themes for a made-up holiday',
  ),
  (
    'Dinge, die man bei einem gemeinsamen Frühstück aufteilt',
    'Things to split at a shared breakfast',
  ),
];

const friendsQuestions = <(String, String)>[
  (
    'Was ist der beste Name für unseren Gruppenchat?',
    'What\'s the best name for our group chat?',
  ),
  (
    'Was wäre unsere erste gemeinsame Tradition?',
    'What would be our first shared tradition?',
  ),
  (
    'Welche Kleinigkeit rettet jeden Spieleabend?',
    'What little thing saves every game night?',
  ),
  (
    'Welchen Snack würdest du für alle bestellen?',
    'What snack would you order for everyone?',
  ),
  (
    'Was ist die beste Ausrede für eine verschwundene Pizza?',
    'What\'s the best excuse for a disappearing pizza?',
  ),
  (
    'Welches Lied sollte unser Gruppenfoto vertonen?',
    'What song should play over our group photo?',
  ),
  (
    'Welcher Gegenstand gehört in unsere Zeitkapsel?',
    'What object belongs in our time capsule?',
  ),
  (
    'Wenn wir ein Café eröffnen, wie heißt es?',
    'What would we call a café we opened together?',
  ),
  (
    'Was wäre das Motto unserer Kostümparty?',
    'What would be the theme of our costume party?',
  ),
  (
    'Welches Geräusch macht eine gute Siegesfanfare?',
    'What sound makes a good victory fanfare?',
  ),
  (
    'Welche spontane Idee könnte zum jährlichen Treffen werden?',
    'What spontaneous idea could become an annual get-together?',
  ),
  (
    'Welche harmlose Regel würdest du für unseren Gruppenchat einführen?',
    'What harmless rule would you introduce for our group chat?',
  ),
  (
    'Womit würdest du eine langweilige Zugfahrt für alle retten?',
    'How would you make a boring train ride fun for everyone?',
  ),
  (
    'Was wäre das erste Foto im gemeinsamen Album?',
    'What would be the first photo in our shared album?',
  ),
  (
    'Welche kleine Überraschung würdest du für die Gruppe planen?',
    'What little surprise would you plan for the group?',
  ),
  (
    'Welches Lied würdest du beim Karaoke beginnen?',
    'What song would you open with at karaoke?',
  ),
  (
    'Welche Farbe hätte unser Gruppentrikot?',
    'What color would our group jersey be?',
  ),
  (
    'Welche Aufgabe würdest du bei einem gemeinsamen Ausflug übernehmen?',
    'What job would you take on during a group trip?',
  ),
  (
    'Wie sollte ein Pokal für unseren Spieleabend aussehen?',
    'What should our game-night trophy look like?',
  ),
  (
    'Welche ungewöhnliche Sache würdest du als Mitbringsel kaufen?',
    'What unusual thing would you buy as a gift for the host?',
  ),
  (
    'Was wäre ein lustiger Name für unser Quizteam?',
    'What would be a funny name for our quiz team?',
  ),
  (
    'Was sollte jemand unbedingt vor dem nächsten Treffen besorgen?',
    'What should someone definitely bring to the next get-together?',
  ),
  (
    'Welche harmlose Aussage klingt in unserer Gruppe wie eine Drohung?',
    'What harmless phrase sounds like a threat in our group?',
  ),
  (
    'Welcher Gegenstand könnte das Maskottchen unserer Gruppe sein?',
    'What object could be our group\'s mascot?',
  ),
  (
    'Was würdest du nach Mitternacht noch für alle kochen?',
    'What would you cook for everyone after midnight?',
  ),
  (
    'Welcher Film passt zur Stimmung dieser Gruppe?',
    'What movie matches this group\'s energy?',
  ),
  (
    'Welche Challenge würdest du beim nächsten Spieleabend vorschlagen?',
    'What challenge would you suggest for the next game night?',
  ),
  (
    'Was würdest du als Motto auf unsere Einladung schreiben?',
    'What motto would you write on our invitation?',
  ),
  (
    'Welche Geschichte aus unserer Gruppe verdient einen Filmtitel?',
    'What story from our group deserves a movie title?',
  ),
  (
    'Welche unerwartete Teamaufgabe würden wir gut meistern?',
    'What unexpected team challenge would we handle well?',
  ),
  (
    'Welche spontane Freizeitidee passt zu uns bei Regen?',
    'What spontaneous rainy-day activity suits us?',
  ),
  (
    'Welche Kleinigkeit würde ein gemeinsames Picknick sofort verbessern?',
    'What little thing would instantly improve a group picnic?',
  ),
  (
    'Was wäre unser erstes gemeinsames Souvenir?',
    'What would be our first shared souvenir?',
  ),
  (
    'Welche Sache sollte bei einem Treffen jeder einmal ausprobieren?',
    'What should everyone try once at a get-together?',
  ),
  (
    'Was würdest du in eine Notfallbox für Spieleabende legen?',
    'What would you put in a game-night emergency kit?',
  ),
  (
    'Welche Ansage sollte jede Runde beginnen?',
    'What announcement should start every round?',
  ),
  (
    'Welches Geräusch verrät, dass der Abend besonders gut läuft?',
    'What sound gives away that the night is going well?',
  ),
  (
    'Womit würdest du jemanden überraschen, der immer alle einlädt?',
    'How would you surprise the person who always invites everyone?',
  ),
  (
    'Welche erfundene Auszeichnung sollte unsere Gruppe verleihen?',
    'What made-up award should our group hand out?',
  ),
  (
    'Was ist das schönste Zeichen dafür, dass ein Spieleabend gelungen ist?',
    'What\'s the best sign that a game night went well?',
  ),
];
