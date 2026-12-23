from teile import *

ILJA = look('#22262e', skin='#e8c2a4', hair='#1f1814', build='slim', kleidung='Schwarzer Konzertmantel, weiße Fliege', merkmal='Lockiges Haar')
VIKTOR = look('#9a4a3a', skin='#e2b795', hair='#8f8a82', hat='beret', build='broad', kleidung='Ziegelroter Mantel, gestreifter Schal', merkmal='Buschige Augenbrauen', hut='#2f4a6b')
A, B = (21.4, 21.8), (22.6, 21.8)

AUFTRAG = dict(
    id='koffer', nr=8,
    titel='Zwei gleiche Koffer // Two identical cases',
    untertitel='Um acht ist Konzert. Im Geigenkasten liegt ein Kasper. // The concert is at eight. There is a Punch puppet in the violin case.',
    wetter='rain', zeit='daemmerung',
    leute=[MARLIES, dict(id='ilja', name='Ilja Sorel', look=ILJA), dict(id='viktor', name='Viktor Hahn', look=VIKTOR)],
    anfang=[
        ['', 'Der junge Mann im Konzertmantel legt einen Geigenkasten auf den Tisch und öffnet ihn. Ein Kasper sieht dich an. Er grinst. Er ist der Einzige. // The young man in the concert coat puts a violin case on the table and opens it. A Punch puppet looks at you. It is grinning. Nobody else is.'],
        ['ilja', 'Das ist nicht meine Geige. // This is not my violin.'],
        ['ich', 'Das sehe ich. // So I see.'],
        ['ilja', 'Heute Morgen in der Bahn saß ein Mann neben mir. Roter Mantel, Baskenmütze. Er stieg an der Lindenallee aus, mit meinem Kasten. Die Geige ist zweihundert Jahre alt und gehört mir nicht einmal. Um acht spiele ich Bach. // This morning a man was sitting next to me on the tram. Red coat, beret. He got off at Lindenallee, with my case. The violin is two hundred years old and does not even belong to me. At eight I am playing Bach.'],
        ['ich', 'Sie glauben, er hat sie gestohlen? // Do you think he stole it?'],
        ['ilja', 'Ich suche ihn seit neun Stunden. Ehrliche Leute kann man finden. // I have been looking for him for nine hours. Honest people can be found.'],
        ['marlies', 'Zettel: Wenn zwei sich suchen, muss einer stehen bleiben. // Note: when two people are looking for each other, one of them has to stand still.'],
        ['ilja', 'Was soll das heißen? // What is that supposed to mean?'],
        ['marlies', 'Das steht da nicht. // It does not say.'],
    ],
    woran='Ziegelroter Mantel, blaue Baskenmütze, Geigenkasten. // Brick-red coat, blue beret, violin case.',
    abschnitte=[
        dict(
            einblendung=['Sechs Uhr, Regen. An der Haltestelle steht ein Mann in Rot. Er hält den Kasten im Arm wie ein Kind, das nass werden könnte. // Six o’clock, rain. At the tram stop stands a man in red. He is holding the case in his arms like a child that might get wet.'],
            tipp='Folge dem roten Mantel. Flieht er, oder sucht er? // Follow the red coat. Is he running away, or is he looking for someone?',
            start=(35.5, 25.5), passanten=9,
            ziel=person('viktor', 'Viktor Hahn', VIKTOR, 'halt', [
                s('halt', 4, tut='umsehen', sagt='Wieder nicht dabei. Wieder nur Regenschirme. // Not on this one, either. Only umbrellas again.'),
                s('markt_ost', 2.7, umdrehen=True, merke=True),
                s((30.4, 15.6), 7, tut='geben', blick='nord', moment='zettel', sagt='Gefunden: eine Geige. Verloren: ein Kasper. Er heißt Kasper. // Found: one violin. Lost: one Punch. His name is Punch.'),
                s((24.8, 18.2), 2.7, umdrehen=True),
                s((22.4, 22.8), 6, tut='reden', blick='sued', merke=True, sagt='Ein junger Herr mit meinem Koffer? Etwa so lang? Also der Koffer. // A young gentleman with my case? About this long? The case, I mean.'),
                s((17.6, 24.0), 2.7, umdrehen=True),
                s('kai_mitte', 1, merke=True),
                s((28.6, 32.0), 10, tut='zuhoeren', blick='kamera', moment='offen', sagt='Nur einmal zupfen. Nur eine Saite. Das hört ja keiner. // Just one pluck. Just one string. Nobody will hear.'),
                s((28.6, 32.0), 4, tut='verschraenkt', blick='sued', sagt='Mit sieben wollte ich das werden. Dann kam der Kasper dazwischen. // At seven, that is what I wanted to be. Then Punch got in the way.'),
                s('allee_sued', 2.7, umdrehen=True, merke=True),
                s((35.3, 21.0), 2, tut='uhr'),
            ], tempo=1.35, traegt='geigenkasten'),
            personen=[loden((38.6, 14.4), [s((33.2, 17.0), 30, tut='zeitung', blick='west', traegt='schirm'), s((28.0, 21.6), 24, tut='uhr'), s('kai_ost', 200, tut='zeitung', blick='west')], tempo=1.3, traegt='schirm')],
        ),
        dict(
            einblendung=['Eine halbe Stunde vor dem Konzert. Jetzt sind beide auf dem Markt. Nur weiß es keiner vom anderen. // Half an hour before the concert. Now both of them are on the market square. Neither knows about the other.'],
            tipp='Bleib an Viktor dran. Und halte die Augen nach Ilja offen, er trägt Schwarz. // Stay with Viktor. And keep an eye out for Ilja, he is wearing black.',
            start=(13.5, 21.5), passanten=7,
            ziel=person('viktor', 'Viktor Hahn', VIKTOR, 'markt_west', [
                s((19.8, 19.4), 0.5, ruft='v1'),
                s((19.8, 19.4), 9, tut='umsehen', blick='west', moment='knapp', sagt='Schwarzer Mantel, schwarzer Mantel. Alle haben schwarze Mäntel. // Black coat, black coat. They all have black coats.'),
                s('katze', 2.7, umdrehen=True, merke=True),
                s((30.0, 5.6), 2.7, umdrehen=True),
                s('allee_nord', 1, merke=True),
                s((30.4, 15.6), 6, tut='umsehen', blick='nord', sagt='Mein Zettel ist weg! Also hat er ihn. Also sucht er mich. Also bin ich hier falsch. // My note is gone! So he has it. So he is looking for me. So I am in the wrong place.'),
                s(A, 1, merke=True, ruft='v3'),
                s(A, 6, tut='verschraenkt', blick='kamera', wartet='i_da', sagt='Schluss. Ich bleibe jetzt einfach stehen. // That is it. I am simply going to stand still now.'),
                s(A, 9, tut='geben', blick=B, moment='tausch', ruft='tausch', sagt='Ihre singt! Ich habe nur einmal gezupft. Ehrenwort. // Yours sings! I only plucked it once. Word of honour.'),
                s(A, 5, tut='lachen', blick=B, sagt='Kasper! Du riechst nach Kolophonium! // Punch! You smell of rosin!'),
                s((29.0, 20.0), 3, tut='winken', blick='west'),
            ], tempo=1.5, traegt='geigenkasten'),
            personen=[
                person('ilja', 'Ilja Sorel', ILJA, (27.4, 16.0), [
                    s((24.8, 17.0), 0.2, wartet='v1'), s((21.6, 18.0), 0.1), s((20.9, 21.0), 3, tut='umsehen', blick='ost', sagt='Roter Mantel. Irgendwo hier muss ein roter Mantel sein. // Red coat. There has to be a red coat somewhere around here.'),
                    s((28.6, 21.4), 0), s((30.4, 15.6), 6, tut='hurra', blick='nord', sagt='Gefunden: eine Geige! // Found: one violin!'),
                    s('halt', 5, tut='uhr'), s((27.6, 21.6), 1, wartet='v3'),
                    s(B, 0.5, blick=A, ruft='i_da'), s(B, 9, tut='geben', blick=A, wartet='tausch', sagt='Sie standen den ganzen Tag hinter mir! // You were standing behind me all day!'),
                    s(B, 5, tut='hurra', blick=A), s('markt_ost', 0), s('halt', 60, tut='uhr'),
                ], tempo=1.9, traegt='geigenkasten'),
                loden((16.4, 15.0), [s((16.4, 15.0), 40, tut='zeitung', blick='ost', traegt='schirm'), s((26.4, 15.0), 200, tut='foto', blick='sued', traegt='schirm')], tempo=1.2, traegt='schirm'),
            ],
        ),
    ],
    augenblicke=dict(
        zettel=moment('Ein Zettel an der Säule // A note on the column', 'Viktor klebt eine Suchanzeige an die Litfaßsäule. // Viktor sticks a notice on the advertising column.'),
        offen=moment('Eine Saite // One string', 'Viktor hat den Kasten geöffnet und horcht. // Viktor has opened the case and is listening.', wichtig=False),
        knapp=moment('Rücken an Rücken // Back to back', 'Viktor sieht nach Westen. Hinter ihm geht Ilja vorbei. // Viktor is looking west. Behind him, Ilja walks past.'),
        tausch=moment('Der Tausch // The exchange', 'Am Brunnen gehen zwei gleiche Koffer hin und her. // By the fountain, two identical cases change hands.'),
    ),
    wand=[
        frage('Ist Viktor Hahn ein Dieb? // Is Viktor Hahn a thief?', [
            ('Ja, er wollte sie verkaufen // Yes, he meant to sell it', 'Diebe hängen keine Zettel auf. // Thieves do not put up notices.', False),
            ('Nein, er hat den ganzen Tag gesucht // No, he searched all day long', 'Seit neun Stunden, genau wie Ilja. Nur immer einen Platz weiter. // For nine hours, just like Ilja. Only always one square further on.', True),
            ('Nein, er hat nichts gemerkt // No, he did not notice anything', 'Wer den Deckel aufmacht und eine Geige statt eines Kaspers sieht, der merkt es. // If you lift the lid and find a violin instead of a puppet, you notice.', False),
        ], beweis=['zettel'], belegt='Ein Zettel, mit vier Reißzwecken. Einer für jede Ecke seines schlechten Gewissens. // A note with four drawing pins. One for each corner of his guilty conscience.', offen='Den Zettel hat jetzt Ilja in der Tasche. Er hat ihn behalten. // Ilja has the note in his pocket now. He kept it.'),
        frage('Warum haben sie sich nicht gefunden? // Why did they not find each other?', [
            ('Weil beide gesucht haben // Because both of them were looking', 'Jeder lief dahin, wo der andere eben noch war. Neun Stunden lang. // Each of them went where the other had just been. For nine hours.', True),
            ('Weil einer nicht gefunden werden wollte // Because one of them did not want to be found', 'Beide wollten nichts lieber. // There was nothing either of them wanted more.', False),
            ('Weil es geregnet hat // Because it was raining', 'Dann fände man in dieser Stadt nie jemanden. // Then you would never find anyone in this town.', False),
        ], beweis=['knapp', 'tausch'], belegt='Man müsste lachen, wenn es nicht so knapp gewesen wäre. // It would be funny if it had not been so close.', offen='Marlies legt ihren Zettel neben dein Album. Sie sagt nichts. Es steht ja da. // Marlies puts her note beside your album. She says nothing. It says it all.'),
    ],
    wahl=dict(frage='Ilja fragt: „Hat er sie angefasst?“ Was sagst du? // Ilja asks: “Did he touch it?” What do you say?', optionen=[
        dict(id='kf_saite', text='Eine Saite. Mit geschlossenen Augen // One string. With his eyes closed', folge=[
            ['', 'Ilja denkt nach. Dann nimmt er eine Karte aus der Tasche und schreibt etwas darauf. // Ilja thinks. Then he takes a card out of his pocket and writes something on it.'],
            ['ilja', 'Dienstags um fünf habe ich noch eine Stunde frei. Sagen Sie ihm, sieben ist kein Alter, das vorbeigeht. // I still have a free lesson on Tuesdays at five. Tell him seven is not an age you grow out of.'],
        ]),
        dict(id='kf_still', text='Er hat gut auf sie aufgepasst // He took good care of it', folge=[
            ['ich', 'Er hat sie durch den ganzen Regen getragen. Den Schirm hielt er über den Kasten, nicht über sich. // He carried it all the way through the rain. He held the umbrella over the case, not over himself.'],
            ['ilja', 'Dann bekommt er einen Platz in der ersten Reihe. // Then he gets a seat in the front row.'],
            ['ich', 'Zwei. Der Kasper kommt mit. // Two. Punch is coming, too.'],
        ]),
    ]),
    nachspiel=[
        dict(wenn='kf_saite', zeilen=[['', 'Im Stadtpark tritt jetzt sonntags ein Kasper auf, der Geige spielt. Schrecklich, sagen die Kinder. Sie wollen es noch einmal hören. // On Sundays there is now a Punch in the town park who plays the violin. Terrible, say the children. They want to hear it again.']]),
        dict(wenn='kf_still', zeilen=[['', 'In der ersten Reihe weint an diesem Abend ein Mann in einem roten Mantel. Auf dem Sitz daneben grinst jemand die ganze Zeit. // In the front row that evening, a man in a red coat is crying. On the seat next to him someone is grinning the whole time.']]),
        dict(wenn=None, zeilen=[
            ['ich', 'Einer muss stehen bleiben. Haben Sie das auf sich selbst geschrieben, Marlies? // One of them has to stand still. Did you write that about yourself, Marlies?'],
            ['marlies', 'Ich stehe seit dreißig Jahren. // I have been standing still for thirty years.'],
            ['', 'Es dauert einen Moment, bis du begreifst, dass das eine Antwort ist. // It takes you a moment to realise that this is an answer.'],
        ]),
    ],
    verloren=['Rot verschwindet im Regen langsamer als andere Farben. Aber es verschwindet. // Red fades more slowly in the rain than other colours. But it fades.'],
    entdeckt=['„Sind Sie es?“, ruft Viktor und strahlt. „Haben Sie meinen Kasper?“ Du schüttelst den Kopf. Er tut dir richtig leid. // “Is it you?” calls Viktor, beaming. “Have you got my Punch?” You shake your head. You feel really sorry for him.'],
)
