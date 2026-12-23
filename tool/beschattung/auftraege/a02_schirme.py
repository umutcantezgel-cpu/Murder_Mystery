from teile import *

KOLB = look('#5b6a78', hair='#6b5a48', build='broad', kleidung='Graue Weste, weißes Hemd, blaue Krawatte', merkmal='Ordentlicher Scheitel, Brille')
THEA = look('#d9a92c', hair='#4a3222', hat='none', build='slim', gender='w', kleidung='Gelbe Regenjacke, dunkle Hose')
TIMO = look('#3f7a8a', skin='#d8a882', hair='#2a1d14', build='small', kleidung='Türkisfarbene Jacke, kurze Hose')
WIELAND = look('#6b5a48', hair='#d9d4ca', hat='fedora', build='tall', kleidung='Brauner Mantel, graue Hose', merkmal='Weißer Bart', hut='#54463a')

AUFTRAG = dict(
    id='schirme', nr=2,
    titel='Die Frau mit zwei Schirmen // The woman with two umbrellas',
    untertitel='Sie holt jeden Schirm ab, der verloren ging. Nass wird sie trotzdem. // She collects every umbrella that gets lost. She still gets wet.',
    wetter='rain', zeit='daemmerung',
    leute=[MARLIES, dict(id='kolb', name='Bruno Kolb', look=KOLB), dict(id='thea', name='Thea Morgen', look=THEA)],
    anfang=[
        ['', 'Es regnet seit dem Frühstück. Der Mann vor deinem Schreibtisch stellt seinen Schirm in den Ständer, nimmt ihn wieder heraus und hängt ein Schild daran. // It has been raining since breakfast. The man in front of your desk puts his umbrella in the stand, takes it out again and ties a label to it.'],
        ['kolb', 'Kolb, Fundbüro. Wir verlieren Schirme. // Kolb, lost property office. We are losing umbrellas.'],
        ['ich', 'Ist das nicht der Sinn eines Fundbüros? // Is that not the point of a lost property office?'],
        ['kolb', 'Verloren werden sie woanders. Bei mir werden sie abgeholt. Von einer einzigen Frau. Vierzehn Schirme seit September, und jedes Mal unterschreibt sie: „Meiner.“ // They get lost elsewhere. At my counter they get collected. By one single woman. Fourteen umbrellas since September, and every time she signs: “Mine.”'],
        ['kolb', 'Ein Mensch hat zwei Hände. Vierzehn Schirme sind ein Geschäft. // A person has two hands. Fourteen umbrellas are a business.'],
        ['ich', 'Ist sie heute da? // Is she there today?'],
        ['kolb', 'Es regnet. Natürlich ist sie da. // It is raining. Of course she is.'],
        ['marlies', 'Mein Zettel sagt: Nimm keinen Schirm. Wer einen Schirm trägt, sieht nur seinen Schirm. // My note says: do not take an umbrella. If you carry an umbrella, all you see is your umbrella.'],
    ],
    woran='Gelbe Regenjacke, keine Kapuze, kein offener Schirm. Dafür zwei geschlossene. // Yellow rain jacket, no hood, no open umbrella. But two closed ones.',
    abschnitte=[dict(
        einblendung=['Domgasse, kurz vor fünf. Die Laternen gehen an, weil der Regen das Licht mitgenommen hat. Thea Morgen kommt aus dem Fundbüro. // Domgasse, just before five. The street lamps come on because the rain has taken the light away. Thea Morgen leaves the lost property office.'],
        tipp='Folge Thea. In den Gassen ist es eng, am Markt hast du Platz. // Follow Thea. The lanes are narrow, the market gives you room.',
        start=(6.5, 26.5), passanten=9,
        ziel=person('thea', 'Thea Morgen', THEA, 'tuer_west_5', [
            s('tuer_west_5', 2.5, sagt='Zwei Stück. Das wird ein guter Abend. // Two of them. This will be a good evening.'),
            s('dom_oben', 2.7, umdrehen=True),
            s((10.5, 13.6), 5, tut='notiz', merke=True, sagt='Der blaue mit dem Holzgriff. Der schwarze mit dem Loch. // The blue one with the wooden handle. The black one with the hole.'),
            s('markt_west', 2.7, umdrehen=True),
            s((18.6, 21.5), 5, tut='geben', blick=(18.5, 20.5), moment='anlehnen', ruft='schirm_da', sagt='Bleib schön stehen. Dich findet jemand. // Stand up straight, you. Someone will find you.'),
            s((22.5, 21.2), 9, tut='umsehen', blick=(18.5, 20.5), wartet='junge_weg', merke=True),
            s((22.5, 21.2), 5, tut='notiz', sagt='Junge, ungefähr neun, Hausschuhe. Strich. // Boy, about nine, in slippers. Tick.'),
            s('buchgasse_mitte', 2.7, umdrehen=True),
            s('kai_mitte', 0.5, merke=True, ruft='am_kanal'),
            s((23.6, 31.5), 6, tut='geben', blick=(25.0, 31.5), moment='mann', sagt='Der hat ein Loch. Aber Sie sind ja groß, da merkt man es unten nicht. // It has a hole. But you are tall, so nobody will notice further down.'),
            s((23.6, 31.5), 3, traegt='', tut='lachen', blick=(25.0, 31.5), ruft='geschenkt'),
            s('kai_ost', 2.7, umdrehen=True),
            s('allee_sued', 0.5, merke=True),
            s((32.5, 23.4), 6, tut='umsehen', blick='nord', moment='zelle', sagt='Drei Stück zurück. Und ein Zettel. „Danke, wer immer du bist.“ // Three of them back. And a note. “Thank you, whoever you are.”'),
            s((32.5, 23.4), 2.7, traegt='schirmzu', umdrehen=True),
            s('halt', 9, tut='uhr', blick='west', sagt='Hier hat damals einer seinen Schirm über mich gehalten. Und ist dann selbst nass nach Hause. // This is where someone once held his umbrella over me. And then walked home wet himself.'),
            s('halt', 3, tut='winken', blick='kamera'),
        ], tempo=1.3, traegt='schirmzu'),
        personen=[
            person('timo', 'Timo', TIMO, 'tuer_mitte_2', [
                s((16.4, 14.5), 1, tut='umsehen'),
                s((18.4, 21.6), 3, tut='hurra', blick='kamera', traegt='schirm', moment='junge', sagt='Mama! Da stand einer ganz allein! // Mum! There was one standing here all on its own!'),
                s((26.5, 19.5), 0, ruft='junge_weg'),
                s('markt_ost', 1),
                s('tuer_ost_2', 1, drin=400),
            ], erst='schirm_da', tempo=2.3),
            person('wieland', 'Herr Wieland // Mr Wieland', WIELAND, 'tuer_sued_1', [
                s((25.0, 31.5), 2, tut='verschraenkt', blick='west', wartet='geschenkt'),
                s((25.0, 31.5), 4, traegt='schirm', blick='west', tut='reden', sagt='Und Sie? // And what about you?'),
                s('buchgasse_mitte', 0), s('markt_west', 0), s('dom_oben', 0),
            ], tempo=1.1),
            loden('faerber_mitte', [s((29.5, 14.8), 70, tut='zeitung', blick='west', traegt='schirm'), s('allee_nord', 20, tut='uhr'), s((36.5, 21.5), 90, tut='zeitung', blick='west')], tempo=1.2, traegt='schirm'),
        ],
    )],
    augenblicke=dict(
        anlehnen=moment('Ein Schirm lehnt an der Bank // An umbrella left by the bench', 'Thea stellt einen fremden Schirm ab und geht weg. // Thea leaves someone else’s umbrella and walks off.', wichtig=False),
        junge=moment('Einer findet ihn // Someone finds it', 'Ein Junge spannt den Schirm auf und lacht. // A boy opens the umbrella and laughs.'),
        mann=moment('Der zweite Schirm // The second umbrella', 'Thea schenkt einem alten Herrn den letzten Schirm und steht selbst im Regen. // Thea gives an old gentleman her last umbrella and stands in the rain herself.'),
        zelle=moment('Die Telefonzelle // The telephone box', 'In der Telefonzelle lehnen Schirme, die jemand zurückgebracht hat. // In the telephone box stand umbrellas that people have brought back.'),
    ),
    wand=[
        frage('Was macht Thea mit den Schirmen? // What does Thea do with the umbrellas?', [
            ('Sie verkauft sie bei Regen // She sells them when it rains', 'Bei dem Wetter wäre das klug. Nur hat niemand bezahlt. // Clever, in this weather. Except that nobody paid.', False),
            ('Sie lässt sie da, wo jemand nass wird // She leaves them where people get wet', 'Zwei Schirme, zwei trockene Leute. Und eine nasse Frau mit einem Notizbuch. // Two umbrellas, two dry people. And one wet woman with a notebook.', True),
            ('Sie vergisst sie eben überall // She simply forgets them everywhere', 'Wer vergisst, bleibt nicht daneben stehen und sieht zu. // People who forget things do not stand nearby and watch.', False),
        ], beweis=['junge', 'mann'], belegt='So sieht niemand aus, der ein Geschäft macht. // Nobody who is doing business looks like that.', offen='Du hast es gesehen. Kolb wird fragen, wo das Bild ist. // You saw it. Kolb will ask where the picture is.'),
        frage('Kolb sagt, die Schirme seien für immer weg. Stimmt das? // Kolb says the umbrellas are gone for good. Is that true?', [
            ('Ja, verschenkt ist verschenkt // Yes, given is given', 'Das dachte Thea am Anfang auch. // That is what Thea thought at first, too.', False),
            ('Nein, sie kommen zurück // No, they come back', 'Drei Stück in der Telefonzelle, trocken und ordentlich. Einer mit Zettel. // Three in the telephone box, dry and tidy. One with a note.', True),
            ('Nein, sie liegen alle bei ihr // No, they are all at her place', 'Zu Hause hat sie keinen einzigen. Sonst wäre sie nicht so nass. // She does not have a single one at home. Otherwise she would not be so wet.', False),
        ], beweis=['zelle'], belegt='Eine Telefonzelle voller Schirme. Man muss sie gesehen haben, um es zu glauben. // A telephone box full of umbrellas. You have to see it to believe it.', offen='Du kannst Kolb ja die Telefonzelle zeigen. // You can always show Kolb the telephone box.'),
    ],
    wahl=dict(frage='Herr Kolb wartet mit gezücktem Stempel. Was sagst du ihm? // Mr Kolb is waiting, stamp at the ready. What do you tell him?', optionen=[
        dict(id='sc_offen', text='Alles, mit der Telefonzelle // Everything, including the telephone box', folge=[
            ['ich', 'Ihre Schirme sind nicht weg, Herr Kolb. Sie sind nur gerade bei der Arbeit. // Your umbrellas are not gone, Mr Kolb. They are just at work.'],
            ['kolb', 'Ohne Quittung? // Without a receipt?'],
            ['', 'Er nimmt seinen eigenen Schirm aus dem Ständer. Er liest das Schild daran. Dann macht er es ab. // He takes his own umbrella out of the stand. He reads the label on it. Then he takes it off.'],
            ['kolb', 'Schreiben Sie: Fall geklärt. Und schreiben Sie nicht, wie. // Write: case solved. And do not write how.'],
        ]),
        dict(id='sc_vergesslich', text='Sie sei eben sehr vergesslich // That she is just very forgetful', folge=[
            ['ich', 'Manche Leute verlieren eben viel. // Some people simply lose a lot of things.'],
            ['kolb', 'Vierzehn Schirme. // Fourteen umbrellas.'],
            ['ich', 'Es war ein nasser Herbst. // It has been a wet autumn.'],
            ['', 'Herr Kolb sieht dich lange an. Dann sieht er deine Schuhe an, die auf seinem Zettel einen See hinterlassen. // Mr Kolb looks at you for a long time. Then he looks at your shoes, which are making a lake on his form.'],
            ['kolb', 'Dann lege ich ihr nächstes Mal gleich die hellen raus. Die sieht man besser. // Then next time I will put the bright ones out for her. They are easier to see.'],
        ]),
    ]),
    nachspiel=[
        dict(wenn='sc_offen', zeilen=[['', 'Seit Donnerstag steht vor dem Fundbüro ein Schirmständer. Auf dem Schild steht: „Verloren. Bitte finden.“ // Since Thursday there has been an umbrella stand outside the lost property office. The sign says: “Lost. Please find.”']]),
        dict(wenn='sc_vergesslich', zeilen=[['', 'In der nächsten Woche unterschreibt Thea sechsmal mit „Meiner“. Herr Kolb stempelt, ohne hinzusehen. Einmal hört man ihn pfeifen. // The following week, Thea signs “Mine” six times. Mr Kolb stamps without looking. Once he is heard whistling.']]),
        dict(wenn=None, zeilen=[
            ['ich', 'Marlies? Auf der Straße stand einer in Grün. Lodenmantel, Hut, Zeitung. Am Mittwoch auch schon. // Marlies? There was someone in green in the street. Loden coat, hat, newspaper. He was there on Wednesday, too.'],
            ['marlies', 'Grün tragen viele. // Lots of people wear green.'],
            ['', 'Es ist das erste Mal, dass sie etwas sagt, ohne auf ihren Zettel zu sehen. // It is the first time she has said anything without looking at her note.'],
        ]),
    ],
    verloren=['Gelb sieht man im Regen gut. Zwei Ecken weiter nicht mehr. // Yellow is easy to see in the rain. Two corners further on, it is not.'],
    entdeckt=['„Sie haben ja gar keinen Schirm.“ Thea hält dir einen hin. „Hier. Und jetzt gehen Sie bitte vor mir, nicht hinter mir.“ // “You do not even have an umbrella.” Thea holds one out to you. “Here. And now please walk in front of me, not behind me.”'],
)
