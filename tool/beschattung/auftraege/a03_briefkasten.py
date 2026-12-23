from teile import *

EMIL = look('#3a5a8c', skin='#d8a882', hair='#5a3b1e', hat='cap', build='slim', kleidung='Blaue Postjacke, dunkle Hose', hut='#2c4468')
OSKAR = look('#3a4252', hair='#d4cfc6', build='tall', kleidung='Dunkelblauer Mantel, roter Schal', merkmal='Weißes Haar, Brille')
MARTHA = look('#7b4a6b', hair='#b9a58c', hat='beret', build='small', gender='w', kleidung='Pflaumenblauer Mantel, grauer Rock', hut='#54304a')

AUFTRAG = dict(
    id='briefkasten', nr=3,
    titel='Der Briefkasten ohne Namen // The letter box without a name',
    untertitel='Jeden Dienstag ein Brief. Darin nur ein Buchstabe und eine Zahl. // A letter every Tuesday. Inside, just one letter and one number.',
    wetter='fog', zeit='tag',
    leute=[MARLIES, dict(id='emil', name='Emil Harms', look=EMIL), dict(id='oskar', name='Oskar Behn', look=OSKAR), dict(id='martha', name='Martha Lund', look=MARTHA)],
    anfang=[
        ['', 'Der Postbote legt keine Post auf den Tisch, sondern seine Mütze. // The postman does not put any post on the table. He puts his cap on it.'],
        ['emil', 'Domgasse, dritte Tür. Ein Briefkasten ohne Namen. Seit elf Jahren gehe ich daran vorbei, denn für einen Kasten ohne Namen gibt es keine Post. // Domgasse, third door. A letter box without a name. I have walked past it for eleven years, because there is no post for a box without a name.'],
        ['ich', 'Aber? // But?'],
        ['emil', 'Jeden Dienstag ist er voll. Und jeden Dienstagabend wieder leer. Letzte Woche fiel ein Brief daneben. Er war offen. // Every Tuesday it is full. And every Tuesday evening it is empty again. Last week a letter fell out. It was open.'],
        ['emil', 'Darin stand: „Springer F sechs.“ Sonst nichts. Das ist doch ein Zeichen für irgendwas! // It said: “Knight F six.” Nothing else. That must be a signal for something!'],
        ['ich', 'Haben Sie es zurückgelegt? // Did you put it back?'],
        ['emil', 'Natürlich. Ich bin Postbote. Aber geschlafen habe ich nicht. // Of course. I am a postman. But I have not slept.'],
        ['marlies', 'Zettel eins: Wer einen Brief einwirft, ist nur die halbe Geschichte. Zettel zwei: Zieh dich warm an. // Note one: whoever posts a letter is only half the story. Note two: dress warmly.'],
    ],
    woran='Dunkelblauer Mantel, roter Schal, weißes Haar. Emil hat ihn zweimal von hinten gesehen. // Dark blue coat, red scarf, white hair. Emil has seen him from behind, twice.',
    abschnitte=[
        dict(
            einblendung=['Dienstag, halb zehn. Der Nebel sitzt in der Färbergasse wie eine Katze auf der Zeitung. Da vorn geht ein roter Schal. // Tuesday, half past nine. The fog is sitting in Färbergasse like a cat on a newspaper. Up ahead, a red scarf is walking.'],
            tipp='Folge dem Mann mit dem Schal bis zum Briefkasten und darüber hinaus. // Follow the man with the scarf to the letter box and beyond.',
            start=(42.5, 5.5), passanten=8, verlustweite=10,
            ziel=person('oskar', 'Oskar Behn', OSKAR, 'tuer_nord_9', [
                s('tuer_nord_9', 3, tut='uhr'),
                s((29.5, 6.4), 2.7, umdrehen=True),
                s('faerber_mitte', 5, tut='notiz', merke=True, sagt='Und wenn sie den Turm nimmt? Dann nimmt sie eben den Turm. // And if she takes the rook? Then she takes the rook.'),
                s('west_ende', 2.7, umdrehen=True, merke=True),
                s('dom_oben', 1),
                s('tuer_west_3', 2.7, umdrehen=True),
                s('tuer_west_3', 5, tut='geben', blick='west', moment='einwurf', sagt='So. Jetzt bist du dran. // There. Now it is your turn.'),
                s('dom_unten', 2.7, traegt='', umdrehen=True, merke=True),
                s((12.4, 32.4), 2),
                s((12.4, 32.4), 9, tut='notiz', blick='kamera', moment='kaestchen', sagt='Weiß hier, Schwarz da. Sie nimmt den Läufer. Sie nimmt immer den Läufer. // White here, black there. She will take the bishop. She always takes the bishop.'),
                s((12.4, 32.4), 4, tut='lachen'),
            ], tempo=1.35, traegt='umschlag'),
            personen=[
                loden('kai_ost', [s('kai_mitte', 200, tut='zeitung', blick='west')], tempo=1.0),
            ],
        ),
        dict(
            einblendung=['Der Brief liegt im Kasten. Jetzt heißt es warten, bis jemand ihn holt. Such dir einen Platz, an dem man warten darf. // The letter is in the box. Now you have to wait until someone collects it. Find a place where people are allowed to wait.'],
            tipp='Warte in der Nähe der dritten Tür. Geh nicht direkt davor. // Wait near the third door. Do not stand right in front of it.',
            start=(5.6, 33.0), passanten=8, verlustweite=10.5,
            ziel=person('martha', 'Martha Lund', MARTHA, 'tuer_west_6', [
                s('tuer_west_6', 1),
                s((5.6, 18.6), 2.7, umdrehen=True, merke=True),
                s('tuer_west_3', 5, tut='umsehen', blick='west', moment='abholen', sagt='Na, was hast du dir diesmal gedacht? // Well, what have you come up with this time?'),
                s('dom_oben', 2.7, traegt='umschlag', umdrehen=True),
                s('markt_west', 1, merke=True),
                s((19.5, 21.5), 2.7, umdrehen=True),
                s('im_cafe', 2, merke=True),
                s((21.6, 27.4), 10, tut='notiz', blick='kamera', moment='brett', sagt='Läufer. Danke, Oskar. Darauf warte ich seit Oktober. // Bishop. Thank you, Oskar. I have been waiting for that since October.'),
                s('kai_mitte', 1, merke=True),
                s((17.2, 31.0), 8, tut='verschraenkt', blick=(12.4, 32.4), moment='fast', sagt='Er sitzt da ohne Handschuhe. Wie immer. // He is sitting there without gloves. As always.'),
                s('buchgasse_mitte', 2.7, umdrehen=True),
                s('markt_west', 0.5, merke=True),
                s('dom_oben', 1),
                s('tuer_west_3', 4, tut='geben', blick='west', moment='antwort', sagt='Schach, mein Lieber. // Check, my dear.'),
                s('tuer_west_6', 1.5, traegt=''),
            ], tempo=1.35, erst='leer'),
            personen=[
                person('emil', 'Emil Harms', EMIL, 'west_ende', [
                    s('dom_oben', 1),
                    s((5.9, 16.4), 5, tut='umsehen', blick='west', sagt='Ich sehe nichts. Ich bin gar nicht da. // I see nothing. I am not even here.'),
                    s((6.4, 24.5), 0, ruft='leer'),
                    s('dom_unten', 0), s('kai_west', 0), s('kai_ost', 0), s('allee_sued', 2, tut='uhr'), s('allee_nord', 0),
                ], tempo=1.4, traegt='aktentasche'),
                person('oskar', 'Oskar Behn', OSKAR, (12.4, 32.4), [s((12.4, 32.4), 600, tut='notiz', blick='sued')]),
                loden('faerber_ost', [s('allee_nord', 10, tut='uhr'), s((29.0, 17.2), 200, tut='zeitung', blick='west')], tempo=1.3),
            ],
        ),
    ],
    augenblicke=dict(
        einwurf=moment('Der Einwurf // Posting the letter', 'Oskar wirft einen Umschlag in den Kasten ohne Namen. // Oskar drops an envelope into the box without a name.'),
        kaestchen=moment('Oskar zeichnet Kästchen // Oskar draws squares', 'Acht mal acht, sauber mit Bleistift. // Eight by eight, neatly in pencil.'),
        abholen=moment('Eine Frau holt den Brief // A woman collects the letter', 'Martha nimmt den Umschlag aus dem Kasten, als wäre es ihrer. // Martha takes the envelope out of the box as if it were hers.', wichtig=False),
        brett=moment('Der Tisch im Café // The table in the café', 'Vor Martha liegt ein kleines Reisebrett. Sie schiebt eine Figur. // In front of Martha lies a small travel board. She moves a piece.'),
        fast=moment('Fünf Schritte // Five paces', 'Martha steht hinter Oskars Bank und sagt nichts. // Martha stands behind Oskar’s bench and says nothing.'),
        antwort=moment('Die Antwort // The answer', 'Martha steckt ihren Zug in denselben Kasten. // Martha puts her move into the same box.', wichtig=False),
    ),
    wand=[
        frage('Was steht in den Briefen? // What is in the letters?', [
            ('Geheime Treffpunkte // Secret meeting places', 'F sechs wäre dann mitten im Kanal. // In that case, F six would be in the middle of the canal.', False),
            ('Schachzüge // Chess moves', 'Springer, Turm, Läufer. Elf Jahre lang, jeden Dienstag einer. // Knight, rook, bishop. For eleven years, one every Tuesday.', True),
            ('Nummern von Schließfächern // Locker numbers', 'Emil hätte das gern. Aber wer einen Schatz hat, sitzt nicht ohne Handschuhe am Kanal. // Emil would love that. But people with a treasure do not sit by the canal without gloves.', False),
        ], beweis=['kaestchen', 'brett'], belegt='Acht mal acht Felder. Mehr Geheimnis passt auf kein Blatt. // Eight by eight squares. No sheet of paper holds a bigger secret.', offen='Die Kästchen hast du gesehen. Emil wird trotzdem noch eine Nacht wach liegen. // You did see the squares. Emil will still lie awake for one more night.'),
        frage('Weiß Martha, wo Oskar sitzt? // Does Martha know where Oskar sits?', [
            ('Nein, sie kennt nur seine Züge // No, she only knows his moves', 'Dann hätte sie einen anderen Heimweg genommen. // Then she would have taken a different way home.', False),
            ('Ja, und sie geht nicht hin // Yes, and she does not go up to him', 'Fünf Schritte war sie weg. Sie kennt sogar seine Handschuhe. Also die, die er nicht trägt. // She was five paces away. She even knows his gloves. The ones he never wears, that is.', True),
            ('Ja, sie wollen beide nicht erkannt werden // Yes, neither of them wants to be recognised', 'Wer nicht erkannt werden will, bleibt nicht stehen. // People who do not want to be recognised do not stop.', False),
        ], beweis=['fast'], belegt='Zwei Menschen auf einem Bild, und dazwischen elf Jahre. // Two people in one picture, and eleven years in between.', offen='Dafür brauchst du kein Bild. Das vergisst du nicht. // You do not need a picture for that. You will not forget it.'),
        frage('Warum reden sie nicht miteinander? // Why do they not talk to each other?', [
            ('Sie haben sich gestritten // They had a quarrel', 'Emil fragt die Nachbarin, und die weiß es noch: Es ging um ein Remis. Beide wollten es nicht angeboten haben. // Emil asks the neighbour, and she still remembers: it was about a draw. Neither of them would admit to having offered it.', True),
            ('Sie sprechen verschiedene Sprachen // They speak different languages', 'Schach hat nur eine. Und fluchen können beide auf Deutsch. // Chess only has one. And both of them can swear in German.', False),
            ('Sie wissen nicht, wer der andere ist // They do not know who the other one is', 'Sie sagt „Oskar“. Er sagt „sie nimmt immer den Läufer“. Die kennen sich. // She says “Oskar”. He says “she always takes the bishop”. They know each other.', False),
        ]),
    ],
    wahl=dict(frage='Du hast noch einen leeren Umschlag. Was tust du damit? // You still have an empty envelope. What do you do with it?', optionen=[
        dict(id='bk_einladung', text='Einen dritten Brief einwerfen // Post a third letter', folge=[
            ['', 'Zwei Umschläge, zweimal derselbe Satz: „Café Krone, Samstag, drei Uhr. Weiß bringt den Kuchen mit.“ // Two envelopes, the same sentence twice: “Café Krone, Saturday, three o’clock. White brings the cake.”'],
            ['emil', 'Das ist aber keine Post. Da ist gar keine Marke drauf. // But that is not post. There is no stamp on it.'],
            ['ich', 'Haben Sie etwas gesehen, Herr Harms? // Did you see anything, Mr Harms?'],
            ['emil', 'Ich bin gar nicht da. // I am not even here.'],
        ]),
        dict(id='bk_spiel', text='Nichts. Die Partie läuft noch // Nothing. The game is still going', folge=[
            ['emil', 'Sie wollen nichts tun? // You are not going to do anything?'],
            ['ich', 'Sie reden doch, Herr Harms. Jeden Dienstag. Nur langsam. // They are talking, Mr Harms. Every Tuesday. Just slowly.'],
            ['emil', 'Einmal die Woche ein Buchstabe und eine Zahl. // One letter and one number a week.'],
            ['ich', 'Bei manchen Leuten ist das viel. // For some people, that is a lot.'],
        ]),
    ]),
    nachspiel=[
        dict(wenn='bk_einladung', zeilen=[['', 'Am Samstag sitzen sie eine Stunde lang an zwei Tischen. Dann nimmt Martha ihr Brett, trägt es hinüber und stellt es ab. Oskar hat zwei Stück Kuchen bestellt. Vorsichtshalber. // On Saturday they sit at two separate tables for an hour. Then Martha picks up her board, carries it over and puts it down. Oskar has ordered two slices of cake. Just in case.']]),
        dict(wenn='bk_spiel', zeilen=[['', 'Eine Woche später hat der Briefkasten ein Schild. In sauberer Postschrift steht darauf: „Weiß und Schwarz“. Emil schläft wieder. // A week later the letter box has a name plate. In neat postman’s handwriting it says: “White and Black”. Emil is sleeping again.']]),
        dict(wenn=None, zeilen=[
            ['', 'Als du gehst, sitzt Marlies vor der untersten Schublade. Darin liegt ein Tütchen mit alten Negativen. Zwei Buchstaben stehen darauf: K. M. // As you leave, Marlies is sitting in front of the bottom drawer. In it lies a small bag of old negatives. There are two letters on it: K. M.'],
            ['marlies', 'Nicht heute. // Not today.'],
        ]),
    ],
    verloren=['Der Nebel macht eine Ecke auf und eine Ecke zu. Die Person ist weg. // The fog opens one corner and closes another. The person is gone.'],
    entdeckt=['„Spielen Sie?“, wirst du gefragt. Du schüttelst den Kopf. „Schade. Dann gehen Sie bitte woanders spazieren.“ // “Do you play?” you are asked. You shake your head. “Pity. Then please take your walk somewhere else.”'],
)
