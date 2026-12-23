from teile import *

GRAU2 = look('#747980', skin='#e2b795', hair='#b9b2a6', hat='cap', build='normal', kleidung='Grauer Mantel, schwarze Schuhe', hut='#4d5259')


AUFTRAG = dict(
    id='gruen', nr=9,
    titel='Der Mann in Grün // The man in green',
    untertitel='Er kennt jeden Trick. Die meisten hat er erfunden. // He knows every trick. He invented most of them.',
    wetter='fog', zeit='daemmerung',
    leute=[MARLIES, dict(id='konrad', name=KONRAD, look=LODEN)],
    anfang=[
        ['', 'Der Auftrag liegt auf deinem Stuhl. Kein Absender, nur eine Uhrzeit und eine Adresse: Markt, Ostseite, halb fünf. Darunter steht: „Jetzt du.“ // The job is lying on your chair. No sender, just a time and an address: market square, east side, half past four. Underneath it says: “Your turn.”'],
        ['ich', 'Er will, dass ich ihm folge. // He wants me to follow him.'],
        ['marlies', 'Dann zieh andere Schuhe an. Diese quietschen. // Then put on different shoes. Those squeak.'],
        ['ich', 'Sie kennen ihn gut. // You know him well.', 'sh_fragen'],
        ['marlies', 'Ich kannte seinen Rücken. Er ging immer vor mir aus dem Büro. // I knew his back. He always left the office before I did.', 'sh_fragen'],
        ['ich', 'Sie haben mich noch gar nicht gefragt, wen ich meine. // You have not even asked me who I mean.', 'sh_schweigen'],
        ['marlies', 'Nein. // No.', 'sh_schweigen'],
        ['', 'Sie schiebt dir einen Zettel hin. Ihre Schrift ist kleiner als sonst. // She pushes a note towards you. Her handwriting is smaller than usual.'],
        ['marlies', 'Er wechselt den Mantel. Die Angewohnheiten wechselt er nicht: Er bleibt unter jeder Laterne stehen und sieht nach, ob das Licht taugt. // He changes his coat. He does not change his habits: he stops under every street lamp and checks whether the light is any good.'],
    ],
    woran='Grüner Lodenmantel, Hut. Fürs Erste. // Green loden coat, hat. For the time being.',
    abschnitte=[
        dict(
            einblendung=['Halb fünf, Nebel. Er steht da, wo er stehen wollte. Als er losgeht, sieht er nicht zu dir. Das ist seine Art, Hallo zu sagen. // Half past four, fog. He is standing where he said he would be. When he sets off, he does not look at you. That is his way of saying hello.'],
            tipp='Er dreht sich oft um. Halte mehr Abstand als sonst und nutze jeden Tarnplatz. // He turns round often. Keep more distance than usual and use every hiding place.',
            start=(23.5, 14.6), passanten=10, verlustweite=11, nachsicht=1.6,
            ziel=person('konrad', KONRAD, LODEN, 'markt_ost', [
                s('markt_ost', 5, tut='zeitung', blick='ost'),
                s((26.4, 21.6), 2.7, umdrehen=True, merke=True),
                s('brunnen', 6, tut='zeitung', blick='nord', sagt='Zu nah. // Too close.'),
                s('katze', 2.7, umdrehen=True, merke=True),
                s('faerber_mitte', 5, tut='uhr'),
                s((14.0, 5.6), 2.7, umdrehen=True, merke=True),
                s('west_ende', 1),
                s('dom_oben', 2.7, umdrehen=True, merke=True),
                s((14.5, 18.6), 4, tut='foto', blick='kamera', moment='foto', sagt='Das wird eins mit Gegenlicht. // That one will be backlit.'),
                s((22.8, 22.8), 1, merke=True),
                s('im_cafe', 3, tut='umsehen', sagt='Vorne rein, hinten raus. Alter Hut. // In at the front, out at the back. Old hat.'),
                s((25.2, 30.8), 2.7, umdrehen=True, merke=True),
                s('kai_mitte', 6, tut='zeitung', blick='west'),
                s((13.4, 30.8), 2.7, umdrehen=True, merke=True),
                s((10.5, 30.6), 0.3),
                s('im_laden', 1),
            ], tempo=1.45),
        ),
        dict(
            einblendung=['Der Buchladen hat zwei Türen. Vorn kommt ein grauer Mantel heraus. Dann noch einer. Dann noch einer. // The bookshop has two doors. A grey coat comes out at the front. Then another one. Then another.'],
            tipp='Drei gleiche Mäntel. Er ist der, der unter den Laternen stehen bleibt und nach oben sieht. // Three identical coats. He is the one who stops under the street lamps and looks up.',
            start=(19.5, 21.5), passanten=7, verlustweite=11, nachsicht=1.6,
            ziel=person('konrad', KONRAD, GRAU, (12.5, 23.0), [
                s((12.6, 22.6), 1),
                s((13.6, 18.8), 4, tut='umsehen', blick='nord'),
                s((17.6, 15.4), 2.7, umdrehen=True, merke=True),
                s((24.6, 15.0), 4, tut='umsehen', blick='nord'),
                s((31.4, 17.4), 2.7, umdrehen=True, merke=True),
                s('park_tor', 4, tut='umsehen', blick='ost'),
                s('teich', 5, tut='foto', blick='ost', merke=True, sagt='Enten. Wollen immer von links fotografiert werden. // Ducks. They always want to be photographed from the left.'),
                s('denkmal_platz', 2.7, umdrehen=True, merke=True),
                s('allee_sued', 4, tut='umsehen', blick='nord'),
                s((35.4, 19.4), 0.5, merke=True),
                s((35.4, 19.0), 14, tut='zuhoeren', traegt='umschlag', blick='sued', moment='altes_bild', sagt='Dreißig Jahre. Und ich sehe immer noch nur die Hälfte. // Thirty years. And I still only see one half.'),
                s((35.4, 19.0), 6, traegt='', tut='winken', blick='kamera', sagt='Den mit dem Café hat noch keiner überstanden. Komm her, setz dich. // Nobody has ever survived the café trick. Come here, sit down.'),
            ], tempo=1.4),
            personen=[
                person('grau_a', 'Ein grauer Mantel // A grey coat', GRAU2, (12.5, 22.8), [s((10.4, 21.6), 1), s('markt_west', 6, tut='uhr'), s('dom_oben', 5, tut='zeitung', blick='sued'), s('dom_unten', 8, tut='uhr'), s('kai_west', 90, tut='zeitung', blick='sued')], tempo=1.35),
                person('grau_b', 'Ein grauer Mantel // A grey coat', GRAU2, (13.2, 22.8), [s((16.4, 20.6), 6, tut='uhr'), s('katze', 5, tut='zeitung', blick='nord'), s('faerber_ost', 8, tut='uhr'), s('allee_nord', 90, tut='zeitung', blick='sued')], tempo=1.3),
            ],
        ),
    ],
    augenblicke=dict(
        foto=moment('Er fotografiert dich // He photographs you', 'Mitten auf dem Markt hebt er die Kamera. In deine Richtung. // In the middle of the market square he raises his camera. In your direction.'),
        altes_bild=moment('Das alte Bild // The old picture', 'An der Haltestelle zieht er ein Foto aus der Tasche und sieht es an, sehr lange. // At the tram stop he takes a photograph out of his pocket and looks at it for a very long time.'),
    ),
    wand=[
        frage('Was macht er jeden Abend an der Haltestelle? // What does he do at the tram stop every evening?', [
            ('Er wartet auf jemanden // He is waiting for someone', 'Beinahe. Er wartet, dass ihm etwas auffällt, das er damals übersehen hat. // Almost. He is waiting to notice something he missed back then.', False),
            ('Er sieht ein altes Bild an // He looks at an old picture', 'Eine Frau umarmt einen Mann. Dieselbe Haltestelle, dieselbe Laterne. // A woman hugging a man. The same tram stop, the same street lamp.', True),
            ('Er fotografiert die Bahn // He photographs the tram', 'Die Linie drei fährt seit zwanzig Jahren nicht mehr. Das hast du von einem Professor. // The number three stopped running twenty years ago. You have that from a professor.', False),
        ], beweis=['altes_bild'], belegt='Ein Bild von einem Mann, der ein Bild ansieht. Er würde sagen: Endlich mal was Eigenes. // A picture of a man looking at a picture. He would say: something of your own at last.', offen='Er hat es dir danach selbst gezeigt. Es ist an den Rändern ganz weich. // He showed it to you himself afterwards. The edges have gone quite soft.'),
        frage('Warum ist er dir gefolgt? // Why did he follow you?', [
            ('Er wollte deine Stelle // He wanted your job', 'Die hatte er schon. Er hat sie auf einen Schreibtisch gelegt und ist gegangen. // He used to have it. He put it down on a desk and walked away.', False),
            ('Marlies hat ihn geschickt // Marlies sent him', 'Marlies schickt niemanden. Sie schreibt es sich auf. // Marlies does not send anyone. She makes a note of it.', False),
            ('Er wollte sehen, ob du ein zweites Bild machst // He wanted to see whether you take a second picture', '„Erst der Abstand, dann das zweite Bild.“ Er meinte nie den Abstand. // “First the distance, then the second picture.” It was never about the distance.', True),
        ], beweis=['foto', 'altes_bild'], belegt='Zwei Fotografen, die sich gegenseitig fotografieren. Marlies wird das rahmen wollen. // Two photographers photographing each other. Marlies will want to frame that.', offen='Er hat Bilder von dir, in jeder Gasse. Auf keinem hörst du zu früh auf. // He has pictures of you in every lane. In none of them do you stop too soon.'),
    ],
    wahl=dict(frage='Ihr sitzt auf der Bank an der Haltestelle. Was fragst du ihn? // You are sitting on the bench at the tram stop. What do you ask him?', optionen=[
        dict(id='gn_bild', text='Was ist auf dem Bild? // What is in the picture?', folge=[
            ['konrad', 'Was siehst du? // What do you see?'],
            ['ich', 'Eine Frau, die einen Mann umarmt. // A woman hugging a man.'],
            ['konrad', 'Das sah ihr Verlobter auch. Der hatte mich bezahlt. Ich gab ihm das Bild um sechs, um sieben war keine Hochzeit mehr. // That is what her fiancé saw, too. He had paid me. I gave him the picture at six, and by seven there was no wedding.'],
            ['konrad', 'Drei Wochen später hörte ich, wer der Mann war. Ihr Bruder. Elf Jahre auf See. Das war der Abend, an dem er zurückkam. // Three weeks later I heard who the man was. Her brother. Eleven years at sea. That was the evening he came back.'],
        ]),
        dict(id='gn_marlies', text='Warum haben Sie Marlies nie etwas gesagt? // Why did you never tell Marlies?', folge=[
            ['konrad', 'Sie hätte gefragt, und ich hätte antworten müssen. // She would have asked, and I would have had to answer.'],
            ['ich', 'Sie hat es sich aufgeschrieben. Seit dreißig Jahren liegt es in ihrer Schublade. // She wrote it down. It has been in her drawer for thirty years.'],
            ['', 'Er nimmt die Brille ab. Ohne sie sieht er aus wie jemand, der gern gefragt worden wäre. // He takes off his glasses. Without them he looks like someone who would have liked to be asked.'],
            ['konrad', 'Ich habe ein Bild gemacht, auf dem eine Frau ihren Bruder umarmt. Ihr Verlobter sah darauf etwas anderes. Und ich habe es ihm nicht erklärt, denn ich wusste es selbst nicht. // I took a picture of a woman hugging her brother. Her fiancé saw something else in it. And I did not explain it to him, because I did not know myself.'],
        ]),
    ]),
    nachspiel=[
        dict(wenn=None, zeilen=[
            ['konrad', 'Ich hatte noch elf Bilder auf dem Film. Ich hätte nur warten müssen, bis sie sich loslassen und lachen. Dann hätte man gesehen, dass sie dieselbe Nase haben. // I had eleven pictures left on the film. I only had to wait until they let go of each other and laughed. Then you would have seen that they have the same nose.'],
            ['ich', 'Wie hieß sie? // What was her name?'],
            ['konrad', 'Irma Holm. Ich habe sie nie wieder fotografiert. Ich habe niemanden mehr fotografiert. Bis du kamst. // Irma Holm. I never photographed her again. I never photographed anybody again. Until you came along.'],
        ]),
    ],
    verloren=['Weg. Auf dem Pflaster liegt eine Visitenkarte: „Noch einmal, bitte.“ // Gone. On the cobbles lies a business card: “Once more, please.”'],
    entdeckt=['Er bleibt stehen, ohne sich umzudrehen, und hebt einen Finger. Das heißt: Noch mal von vorn. // He stops without turning round and raises one finger. That means: start again.'],
)
