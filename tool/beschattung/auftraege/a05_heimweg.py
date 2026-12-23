from teile import *

NORA = look('#4a6d6a', hair='#2c1f18', build='slim', gender='w', kleidung='Petrolfarbene Jacke, dunkle Hose', merkmal='Kurze dunkle Haare')
ANTON = look('#6d5a44', hair='#e6e1d8', hat='fedora', build='tall', kleidung='Hellbrauner Mantel, karierter Schal', merkmal='Weißer Bart, Spazierstock', hut='#8a7352')
BERTA = look('#c0566a', hair='#a34a2c', hat='kopftuch', build='broad', gender='w', kleidung='Rosa Kittel, Strickjacke', hut='#e0c25a')
TILO = look('#a8562e', hair='#3b2a1e', hat='cap', build='slim', kleidung='Rostrote Jacke, dunkle Hose', hut='#c8a02c')
HEDWIG = look('#8a94c4', hair='#ded8cc', hat='bun', build='small', outfit='dress', gender='w', kleidung='Hellblaues Kleid, weiße Schürze', merkmal='Weißes Haar, zum Knoten gesteckt')

AUFTRAG = dict(
    id='heimweg', nr=5,
    titel='Der Heimweg // The way home',
    untertitel='Ein alter Herr wird jeden Abend verfolgt. Von mehreren. // An old gentleman is followed every evening. By several people.',
    wetter='clear', zeit='abend',
    leute=[MARLIES, dict(id='nora', name='Nora Feld', look=NORA), dict(id='anton', name='Professor Feld // Professor Feld', look=ANTON)],
    anfang=[
        ['nora', 'Mein Onkel wird verfolgt. Und bevor Sie fragen: Er ist zweiundachtzig, er vergisst manches, aber das hier bildet er sich nicht ein. Ich habe es selbst gesehen. // My uncle is being followed. And before you ask: he is eighty-two, he forgets things, but he is not imagining this. I have seen it myself.'],
        ['ich', 'Wer verfolgt ihn? // Who is following him?'],
        ['nora', 'Das ist es ja. Jeden Abend jemand anderes. Am Montag eine Frau mit Kopftuch. Am Dienstag ein junger Mann. Wie bei einer Bande. // That is just it. Someone different every evening. On Monday a woman in a headscarf. On Tuesday a young man. Like a gang.'],
        ['ich', 'Und was sagt Ihr Onkel? // And what does your uncle say?'],
        ['nora', 'Er sagt: „Kind, ich gehe seit fünfzig Jahren allein nach Hause.“ Dann fragt er mich, ob die Linie drei schon da war. Die Linie drei fährt seit zwanzig Jahren nicht mehr. // He says: “Child, I have been walking home alone for fifty years.” Then he asks me whether the number three tram has been. The number three stopped running twenty years ago.'],
        ['nora', 'Ich wohne zwei Stunden weit weg. Ich kann nicht jeden Abend hier sein. // I live two hours away. I cannot be here every evening.'],
        ['marlies', 'Zettel: Bei Dunkelheit reicht die halbe Entfernung. Und nimm die Laterne nicht zum Freund, sie zeigt dich auch. // Note: in the dark, half the distance will do. And do not make friends with the street lamp, it shows you as well.'],
    ],
    woran='Hellbrauner Mantel, Hut, sehr aufrecht. Er grüßt die Häuser. // Light brown coat, hat, very upright. He says good evening to the houses.',
    abschnitte=[dict(
        einblendung=['Sieben Uhr, die Fenster leuchten. Professor Feld kommt aus dem Buchladen, wie jeden Abend. Irgendwo hier ist die Bande. // Seven o’clock, the windows are glowing. Professor Feld comes out of the bookshop, as he does every evening. The gang is somewhere around here.'],
        tipp='Folge dem Professor und achte darauf, wer zu ihm kommt. // Follow the professor and watch who comes up to him.',
        start=(17.8, 22.0), passanten=8, verlustweite=10.5,
        ziel=person('anton', 'Professor Feld // Professor Feld', ANTON, (12.5, 23.0), [
            s((12.5, 22.6), 3.5, tut='winken', blick='nord', sagt='Gute Nacht, Buchladen. // Good night, bookshop.'),
            s((19.4, 18.4), 2.7, umdrehen=True),
            s((24.6, 18.0), 5, tut='umsehen', merke=True, sagt='Stand der Brunnen gestern auch schon hier? // Was the fountain here yesterday, too?'),
            s('halt', 7, tut='uhr', merke=True, ruft='am_halt', sagt='Die Drei hat heute Verspätung. // The number three is late today.'),
            s('halt', 7, tut='zuhoeren', blick=(36.0, 17.2), wartet='kiosk_da', ruft='frage', moment='kiosk'),
            s('halt', 3, tut='lachen', blick=(36.0, 17.2), sagt='Ach. Zwanzig Jahre? Dann gehe ich wohl zu Fuß. // Oh. Twenty years? Then I suppose I shall walk.'),
            s('markt_ost', 2.7, umdrehen=True, merke=True, ruft='tilo_los'),
            s((25.4, 20.8), 6, tut='zuhoeren', blick=(24.4, 21.4), moment='arm', wartet='arm_da', sagt='Junger Mann, ich falle nicht um. Aber plaudern dürfen Sie. // Young man, I am not going to fall over. But you may chat.'),
            s((25.4, 20.8), 0.3, ruft='arm_los'),
            s((21.2, 13.6), 0.3), s((21.2, 8.6), 5, tut='reden', blick=(20.4, 8.2), merke=True, sagt='Und jetzt rechts, wie immer. // And now right, as always.'),
            s((27.6, 5.8), 2.7, umdrehen=True, ruft='falsch'),
            s((27.6, 5.8), 7, tut='zuhoeren', blick=(26.5, 5.6), wartet='hedwig_da', moment='broetchen', ruft='hedwig_gibt'),
            s((27.6, 5.8), 3, traegt='tuete', tut='lachen', blick=(26.5, 5.6), sagt='Warm! Dann aber schnell. Links herum? // Warm! Then I had better hurry. Left, is it?'),
            s('faerber_mitte', 1, merke=True), s((12.5, 5.6), 2.7, umdrehen=True),
            s('dom_oben', 1, merke=True),
            s((5.5, 17.8), 4, tut='umsehen', blick='west', sagt='Da bist du ja, Haus. // There you are, house.'),
            s((5.5, 17.8), 9, tut='winken', blick='kamera', moment='danke', sagt='Gute Nacht, alle miteinander! Morgen um dieselbe Zeit? // Good night, all of you! Same time tomorrow?'),
            s((5.3, 17.8), 1),
        ], tempo=1.25),
        personen=[
            person('berta', 'Berta vom Kiosk // Berta from the kiosk', BERTA, (35.6, 13.4), [
                s((36.0, 17.2), 0.5, blick='halt', ruft='kiosk_da'),
                s((36.0, 17.2), 7, tut='winken', blick='halt', wartet='frage', sagt='Professor! Die Drei fährt nicht mehr. Aber der Markt ist noch da, wo er war! // Professor! The number three has stopped running. But the market is still where it was!'),
                s((35.6, 13.4), 30, tut='uhr', blick='sued'),
                s('allee_nord', 0), s((16.5, 5.9), 80, tut='verschraenkt', blick='west'),
            ], erst='am_halt', tempo=1.5),
            person('tilo', 'Tilo', TILO, (23.4, 22.8), [
                s((24.4, 21.4), 0.5, blick=(25.4, 20.8), ruft='arm_da'),
                s((24.4, 21.4), 1, tut='geben', blick=(25.4, 20.8), wartet='arm_los', sagt='Zufällig habe ich genau denselben Weg. Schon wieder. // I happen to be going exactly the same way. Again.'),
                s((20.4, 14.2), 0), s((20.4, 8.4), 5, tut='winken', blick=(21.2, 8.6)),
                s((20.6, 12.6), 14, tut='uhr', blick='nord'), s((21.0, 6.4), 100, tut='verschraenkt', blick='west'),
            ], erst='tilo_los', tempo=1.25),
            person('hedwig', 'Hedwig', HEDWIG, (25.8, 5.4), [
                s((26.5, 5.6), 0.5, blick=(27.6, 5.8), ruft='hedwig_da'),
                s((26.5, 5.6), 7, tut='geben', blick=(27.6, 5.8), wartet='hedwig_gibt', sagt='Professor, falsch herum! Und die Brötchen müssen heim, solange sie warm sind. // Professor, wrong way round! And the rolls have to get home while they are warm.'),
                s((26.5, 5.6), 5, traegt='', tut='winken', blick='west'), s((25.8, 5.4), 1, drin=300),
            ], erst='falsch', tempo=1.3, traegt='tuete'),
            loden((13.5, 15.4), [
                s((14.5, 15.6), 1, tut='zeitung', blick='sued', wartet='am_halt'), s((27.6, 16.8), 2, tut='zeitung', blick='ost', wartet='tilo_los'),
                s((29.6, 14.9), 2, tut='zeitung', blick='west', wartet='falsch'), s((20.8, 7.4), 2, tut='uhr', wartet='hedwig_gibt'), s((20.8, 7.4), 14, tut='zeitung', blick='nord'),
                s((9.5, 5.9), 6, tut='uhr'), s((6.4, 13.2), 200, tut='verschraenkt', blick='sued'),
            ], tempo=1.35),
        ],
    )],
    augenblicke=dict(
        kiosk=moment('An der Haltestelle // At the tram stop', 'Die Frau vom Kiosk zeigt dem Professor den Weg. // The woman from the kiosk shows the professor the way.', wichtig=False),
        arm=moment('Ganz zufällig derselbe Weg // The same way, quite by chance', 'Tilo aus dem Café geht ein Stück mit. // Tilo from the café walks along for a while.'),
        broetchen=moment('Warme Brötchen // Warm rolls', 'Hedwig dreht den Professor mit einer Tüte in die richtige Richtung. // With a paper bag, Hedwig turns the professor in the right direction.'),
        danke=moment('Er winkt ins Dunkle // He waves into the dark', 'Vor seiner Tür dreht sich der Professor um und winkt allen, die er nicht sieht. // At his door the professor turns round and waves to everyone he cannot see.'),
    ),
    wand=[
        frage('Was will die Bande von Professor Feld? // What does the gang want from Professor Feld?', [
            ('Sein Haus // His house', 'Dann würden sie ihn nicht jeden Abend dorthin zurückbringen. // Then they would not bring him back to it every evening.', False),
            ('Dass er gut nach Hause kommt // For him to get home safely', 'Kiosk, Café, Bäckerei. Jeder ein Stück. Hinter dem Tresen am Kiosk hängt ein Plan mit sieben Tagen. // Kiosk, café, bakery. A stretch each. Behind the counter at the kiosk hangs a rota with seven days on it.', True),
            ('Seine alten Vorlesungen // His old lectures', 'Tilo musste sich schon vier davon anhören. Freiwillig ist das nicht. // Tilo has had to listen to four of them already. Not voluntarily.', False),
        ], beweis=['arm', 'broetchen'], belegt='Zwei aus der Bande, auf frischer Tat. Eine mit Brötchen. // Two of the gang, caught in the act. One of them with bread rolls.', offen='Nora wird es dir glauben. Aber sie hätte es gern gesehen. // Nora will believe you. But she would have liked to see it.'),
        frage('Weiß der Professor davon? // Does the professor know?', [
            ('Nein, er merkt nichts // No, he notices nothing', 'Er hat vierzig Jahre lang Studenten abschreiben sehen. Er merkt alles. // He spent forty years watching students copy from each other. He notices everything.', False),
            ('Ja, und er sagt nichts // Yes, and he says nothing', 'Er winkt ihnen jeden Abend. Nur drüber reden will er nicht, sonst wäre es ja Hilfe. // He waves to them every evening. He just does not want to talk about it, because then it would be help.', True),
            ('Er hält sie für Geister // He thinks they are ghosts', 'Geister bringen keine Brötchen. // Ghosts do not bring bread rolls.', False),
        ], beweis=['danke'], belegt='Ein alter Mann, der einer leeren Straße winkt. Nur ist sie nicht leer. // An old man waving to an empty street. Except that it is not empty.', offen='Du hast ihn winken sehen. Du hast sogar zurückgewinkt. // You saw him wave. You even waved back.'),
        frage('Ganz hinten ging noch einer. Grüner Mantel. Wer ist das? // There was one more, right at the back. Green coat. Who is that?', [
            ('Der steht auch auf dem Plan // He is on the rota, too', 'Hedwig hat nachgesehen. Sieben Namen, und seiner ist nicht dabei. // Hedwig checked. Seven names, and his is not one of them.', False),
            ('Er geht hinter dem Professor her // He is following the professor', 'Das dachtest du auch. Aber immer wenn du stehen geblieben bist, blieb er stehen. Nicht wenn der Professor stehen blieb. // That is what you thought, too. But he stopped whenever you stopped. Not whenever the professor did.', False),
            ('Er geht hinter dir her // He is following you', 'Der Professor hatte drei Leute hinter sich. Du hattest einen. // The professor had three people behind him. You had one.', True),
        ]),
    ],
    wahl=dict(frage='Nora ruft an. Was sagst du ihr? // Nora calls. What do you tell her?', optionen=[
        dict(id='hw_plan', text='Der Donnerstag ist noch frei // Thursday is still free', folge=[
            ['nora', 'Es gibt einen Plan? Mit Wochentagen? // There is a rota? With days of the week?'],
            ['ich', 'Hinter dem Tresen am Kiosk. Donnerstags springt immer jemand ein. // Behind the counter at the kiosk. On Thursdays someone always has to step in.'],
            ['', 'Es ist lange still in der Leitung. // The line is silent for a long time.'],
            ['nora', 'Es gibt einen Zug um vier. // There is a train at four.'],
        ]),
        dict(id='hw_ruhig', text='Er ist nie allein. Mehr nicht // He is never alone. No more than that', folge=[
            ['ich', 'Ihr Onkel geht nicht allein nach Hause. Das ist alles, und es ist gut so. // Your uncle does not walk home alone. That is all, and it is a good thing.'],
            ['nora', 'Und die Bande? // And the gang?'],
            ['ich', 'Kennt ihn besser als wir beide. // Knows him better than you and I do.'],
            ['nora', 'Dann schicke ich denen etwas. Mag eine Bande Marmelade? // Then I shall send them something. Do gangs like jam?'],
        ]),
    ]),
    nachspiel=[
        dict(wenn='hw_plan', zeilen=[['', 'Am Donnerstag geht eine junge Frau zehn Schritte hinter dem Professor. An der Haltestelle setzt er sich und sagt, ohne sich umzudrehen: „Du gehst wie deine Mutter, Nora. Komm nach vorn.“ // On Thursday a young woman walks ten paces behind the professor. At the tram stop he sits down and says, without turning round: “You walk like your mother, Nora. Come up here.”']]),
        dict(wenn='hw_ruhig', zeilen=[['', 'Eine Woche später stehen am Kiosk sieben Gläser Marmelade. Auf jedem klebt ein Wochentag. // A week later there are seven jars of jam at the kiosk. Each has a day of the week on it.']]),
        dict(wenn=None, zeilen=[
            ['ich', 'Marlies. Er folgt nicht den Leuten, denen ich folge. Er folgt mir. // Marlies. He does not follow the people I follow. He follows me.'],
            ['marlies', 'Dann weißt du ja, was dein nächster Auftrag ist. // Then you know what your next job is.'],
        ]),
    ],
    verloren=['Im Dunkeln sehen alle Mäntel braun aus. Du hast den falschen verfolgt. // In the dark every coat looks brown. You followed the wrong one.'],
    entdeckt=['Der Professor dreht sich um und lüftet den Hut. „Sie sind neu im Plan, nicht wahr? Ein bisschen mehr Abstand, bitte. Es soll doch keiner merken.“ // The professor turns round and raises his hat. “You are new on the rota, are you not? A little more distance, please. Nobody is supposed to notice.”'],
)
