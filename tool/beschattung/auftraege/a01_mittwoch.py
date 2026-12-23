from teile import *

HEDWIG = look('#a5566a', hair='#d9d2c8', hat='bun', build='broad', outfit='dress', gender='w')
ALBERT = look('#7a5a3c', hair='#cfc8bc', hat='cap', build='broad', kleidung='Brauner Wollmantel, graue Hose', merkmal='Weißer Schnurrbart', hut='#5a4a38')
ROSA = look('#c2506e', skin='#d8a882', hair='#2a1d14', hat='beret', build='slim', outfit='dress', gender='w', hut='#7d2f46')

P = (42.5, 24.5)

AUFTRAG = dict(
    id='mittwoch', nr=1,
    titel='Der Mittwochschor // The Wednesday choir',
    untertitel='Albert singt mittwochs. Der Chor probt donnerstags. // Albert sings on Wednesdays. The choir meets on Thursdays.',
    wetter='clear', zeit='tag',
    leute=[MARLIES, dict(id='hedwig', name='Hedwig Sand', look=HEDWIG), dict(id='albert', name='Albert Sand', look=ALBERT)],
    anfang=[
        ['', 'Mittwoch, halb drei. Auf dem Besucherstuhl sitzt eine Frau mit Mehl am Ärmel. Den Kuchen, den sie mitgebracht hat, hat sie noch nicht losgelassen. // Wednesday, half past two. In the visitor’s chair sits a woman with flour on her sleeve. She has not let go of the cake she brought.'],
        ['hedwig', 'Mein Albert singt im Chor. Jeden Mittwoch, seit September. Er summt sogar beim Teigkneten. // My Albert sings in the choir. Every Wednesday, since September. He even hums while he kneads the dough.'],
        ['ich', 'Und was stimmt daran nicht? // And what is wrong with that?'],
        ['hedwig', 'Gestern habe ich die Chorleiterin getroffen. Der Chor probt donnerstags. // Yesterday I met the choir mistress. The choir meets on Thursdays.'],
        ['hedwig', 'Am Samstag haben wir goldene Hochzeit. Achtzig Gäste. Ich muss wissen, neben wem ich da sitze. // On Saturday we celebrate our golden wedding. Eighty guests. I need to know who I will be sitting next to.'],
        ['marlies', 'Auf meinem Zettel steht: erster Auftrag auf der Straße. Abstand halten, Zeitung mitnehmen, nicht pfeifen. // My note says: first job on the street. Keep your distance, take a newspaper, no whistling.'],
        ['marlies', 'Und die Kamera. Zwölf Bilder. Wer dreizehn braucht, hat nicht hingesehen. // And the camera. Twelve pictures. Anyone who needs thirteen has not been looking.'],
    ],
    woran='Braune Mütze, brauner Mantel, weißer Schnurrbart. Er trägt eine Papiertüte, die er gut festhält. // Brown cap, brown coat, white moustache. He is carrying a paper bag and holding on to it tightly.',
    abschnitte=[dict(
        einblendung=['Färbergasse, Viertel vor drei. Albert Sand schließt die Backstube ab, prüft die Tür zweimal und geht los. // Färbergasse, quarter to three. Albert Sand locks up the bakery, checks the door twice and sets off.'],
        tipp='Folge Albert. Bleib ein paar Schritte zurück. // Follow Albert. Stay a few paces behind.',
        start=(8.5, 6.5), passanten=9, nachsicht=1.9,
        ziel=person('albert', 'Albert Sand', ALBERT, 'tuer_nord_3', [
            s('tuer_nord_3', 2.5, sagt='Mittwoch. Chor. Ganz normaler Mittwoch. // Wednesday. Choir. A perfectly normal Wednesday.'),
            s((25.6, 6.6), 6, umdrehen=True, sagt='Kein Mensch wird es merken. Kein Mensch. // Nobody will notice. Nobody at all.'),
            s('katze', 1, merke=True),
            s('katze', 6, tut='tanz', blick='kamera', moment='ueben', sagt='Eins, zwei, drei. Verzeihung, Katze. // One, two, three. Excuse me, cat.'),
            s((21.5, 13.5), 2.7, umdrehen=True),
            s('markt_west', 6, tut='umsehen', blick='west', merke=True, sagt='Die gelben, bitte. Nein, die mit mehr Mut. // The yellow ones, please. No, the ones with more courage.'),
            s('markt_west', 2.7, traegt='blumen', umdrehen=True),
            s('brunnen', 6, tut='uhr', merke=True, ruft='am_brunnen', sagt='Zehn Minuten zu früh. Wie ein Schuljunge. // Ten minutes early. Like a schoolboy.'),
            s((22.6, 21.4), 5, blick=(24.0, 21.4), tut='geben', wartet='rosa_da', moment='blumen', sagt='Für die beste Lehrerin der Stadt. // For the best teacher in town.'),
            s((22.6, 21.4), 3, traegt='', tut='lachen', blick=(24.0, 21.4), ruft='los'),
            s('markt_ost', 2.7, traegt='tuete', umdrehen=True),
            s('halt', 4, tut='uhr', merke=True),
            s('park_tor', 2.7, umdrehen=True),
            s('teich', 5, tut='geben', blick='ost', merke=True, sagt='Ihr guckt auch nur. Ihr könnt das bestimmt. // You just stare, too. I bet you can do it.'),
            s((41.6, 24.5), 3, traegt='', ruft='im_park', umdrehen=True),
            s((41.6, 24.5), 7, tut='notiz', blick='kamera', moment='schuhe', sagt='Links rein, rechts rein. Tanzschuhe. In meinem Alter. // Left one on, right one on. Dancing shoes. At my age.'),
            s((41.9, 24.5), 0.2, tut='tanz', ruft='tanzen', moment='tanz'),
            *walzer(*P, moment='tanz', runden=4, versatz=4),
            s((42.1, 24.5), 6, tut='reden', blick=P, sagt='Fünfzig Jahre bin ich Hedwig auf die Füße getreten. Am Samstag nicht. // For fifty years I have stepped on Hedwig’s feet. Not on Saturday.'),
            s('denkmal_platz', 1.5, tut='hurra'),
        ], tempo=1.2),
        personen=[
            person('rosa', 'Rosa Winter', ROSA, 'tuer_ost_2', [
                s((29.4, 13.5), 0.5),
                s((24.0, 21.4), 2, blick=(22.6, 21.4), ruft='rosa_da'),
                s((24.0, 21.4), 3, tut='lachen', blick=(22.6, 21.4), wartet='los', sagt='Herr Sand! Blumen sind kein Ersatz für Übung. // Mr Sand! Flowers are no substitute for practice.'),
                s((32.5, 19.6), 0.5, traegt='blumen'),
                s('park_nord', 0),
                s((43.4, 24.5), 1, wartet='im_park', traegt='', blick=(41.6, 24.5)),
                s((43.4, 24.5), 4, tut='uhr', blick=(41.6, 24.5), wartet='tanzen', sagt='Und eins, zwei, drei. Nicht auf den Boden schauen. // And one, two, three. Do not look at the ground.'),
                *walzer(*P, moment='tanz', runden=4, versatz=0),
                s((42.9, 24.5), 6, tut='zuhoeren', blick=(42.1, 24.5)),
                s((43.4, 23.5), 5, tut='lachen'),
            ], erst='am_brunnen', tempo=1.7),
            loden('allee_nord', [s('halt', 60, tut='zeitung', blick='kamera'), s('park_tor', 40, tut='zeitung', blick='sued'), s((40.5, 22.5), 90, tut='zeitung', blick='sued')], tempo=1.1),
        ],
    )],
    augenblicke=dict(
        ueben=moment('Allein in der Katzengasse // Alone in Katzengasse', 'Albert macht Schritte, die niemand sehen soll. // Albert is trying out steps that nobody is meant to see.', wichtig=False),
        blumen=moment('Blumen für eine andere // Flowers for another woman', 'Albert überreicht einer Frau mit roter Mütze einen Blumenstrauß. // Albert hands a bunch of flowers to a woman in a red beret.'),
        schuhe=moment('Schuhwechsel im Park // Changing shoes in the park', 'Aus der Papiertüte kommen schwarze Tanzschuhe. // A pair of black dancing shoes comes out of the paper bag.'),
        tanz=moment('Eins, zwei, drei // One, two, three', 'Albert tanzt Walzer. Er zählt mit den Lippen mit. // Albert is waltzing. His lips are counting along.'),
    ),
    wand=[
        frage('Wer ist die Frau mit der roten Mütze? // Who is the woman in the red beret?', [
            ('Seine heimliche Liebe // His secret love', 'Er hat ihr Blumen gegeben, ja. Aber schau noch einmal hin, was danach kam. // He gave her flowers, yes. But look again at what came after that.', False),
            ('Seine Tanzlehrerin // His dancing teacher', 'Sie zählt, er stolpert. So sieht eine Tanzstunde aus. // She counts, he stumbles. That is what a dancing lesson looks like.', True),
            ('Die Chorleiterin // The choir mistress', 'Die kennt Hedwig. Und gesungen hat hier niemand. // Hedwig knows her. And nobody was singing here.', False),
        ], beweis=['tanz'], belegt='Zwei Leute, vier Füße, und nur zwei davon wissen, was sie tun. // Two people, four feet, and only two of them know what they are doing.', offen='Ohne Bild bleibt es dein Wort. Aber Hedwig glaubt dir. // Without a picture it is only your word. But Hedwig believes you.'),
        frage('Was ist in der Papiertüte? // What is in the paper bag?', [
            ('Brötchen vom Vortag // Yesterday’s rolls', 'Er ist Bäcker, das läge nahe. Aber er hat sie angezogen. // He is a baker, so it would make sense. But he put them on.', False),
            ('Ein Geschenk für Rosa // A present for Rosa', 'Sie hat Blumen bekommen. Die Tüte blieb bei ihm. // She got flowers. The bag stayed with him.', False),
            ('Tanzschuhe // Dancing shoes', 'Schwarz, blank geputzt und eine Nummer zu klein. // Black, polished and one size too small.', True),
        ], beweis=['schuhe'], belegt='Man sieht genau, wie er den linken Schuh zubindet. // You can clearly see him tying the left shoe.', offen='Du hast es gesehen, auch ohne Bild. // You saw it, even without a picture.'),
    ],
    wahl=dict(frage='Hedwig wartet. Was sagst du ihr? // Hedwig is waiting. What do you tell her?', optionen=[
        dict(id='mi_wahrheit', text='Die ganze Wahrheit, mit Bild // The whole truth, with the picture', folge=[
            ['ich', 'Er lernt tanzen, Frau Sand. Für Samstag. // He is learning to dance, Mrs Sand. For Saturday.'],
            ['hedwig', 'Albert? Tanzen? // Albert? Dancing?'],
            ['', 'Sie sieht das Bild sehr lange an. Dann lacht sie, bis ihr das Mehl vom Ärmel fällt. // She looks at the picture for a long time. Then she laughs until the flour falls off her sleeve.'],
            ['hedwig', 'Ich werde so tun, als wüsste ich nichts. Fünfzig Jahre habe ich dafür geübt. // I shall pretend I know nothing. I have had fifty years of practice.'],
        ]),
        dict(id='mi_geheim', text='Nur, dass sie beruhigt sein kann // Only that she need not worry', folge=[
            ['ich', 'Es ist nichts Schlimmes. Mehr sage ich nicht. Ziehen Sie am Samstag bequeme Schuhe an. // It is nothing bad. I will not say more. Wear comfortable shoes on Saturday.'],
            ['hedwig', 'Bequeme Schuhe. // Comfortable shoes.'],
            ['', 'Sie denkt nach. Man sieht genau, in welchem Augenblick sie es fast errät. Dann beschließt sie, es nicht zu tun. // She thinks. You can see the exact moment when she almost guesses. Then she decides not to.'],
        ]),
    ]),
    nachspiel=[
        dict(wenn='mi_wahrheit', zeilen=[
            ['', 'Am Montag liegt eine Karte im Briefkasten. „Er ist mir nur zweimal auf den Fuß getreten. Ich habe beide Male überrascht getan.“ // On Monday there is a card in the letter box. “He only stepped on my foot twice. I acted surprised both times.”'],
        ]),
        dict(wenn='mi_geheim', zeilen=[
            ['', 'Am Montag liegt eine Karte im Briefkasten. „Woher wussten Sie das mit den Schuhen? Ich habe geweint, und er hat gezählt.“ // On Monday there is a card in the letter box. “How did you know about the shoes? I cried, and he counted.”'],
        ]),
        dict(wenn=None, zeilen=[
            ['marlies', 'Merk dir eines, sagt mein Zettel: Von hinten sieht jeder verdächtig aus. // Remember one thing, says my note: from behind, everyone looks suspicious.'],
        ]),
    ],
    verloren=['Albert ist um eine Ecke gebogen, und die Ecke hat ihn behalten. // Albert turned a corner, and the corner kept him.'],
    entdeckt=['„Verzeihung, kaufen Sie bei uns Brot?“ Albert mustert dich. „Sie kommen mir bekannt vor.“ Du murmelst etwas von Brötchen und gehst. // “Excuse me, do you buy your bread from us?” Albert looks you up and down. “You seem familiar.” You mumble something about rolls and walk on.'],
)
