from teile import *
from a01_mittwoch import ALBERT
from a02_schirme import THEA
from a03_briefkasten import EMIL, MARTHA, OSKAR
from a05_heimweg import ANTON, HEDWIG, NORA
from a07_rosen import LOTTE, PABLO
from a08_koffer import VIKTOR

IRMA = look('#8c3f58', skin='#e8c2a4', hair='#c4b8aa', build='normal', gender='w', kleidung='Beerenfarbener Mantel, helles Tuch', merkmal='Graues, welliges Haar, Lachfalten')
MARLIES_DRAUSSEN = look('#8ec3dc', skin='#f2d2bd', hair='#e9e4dc', hat='cloche', build='small', gender='w', kleidung='Himmelblauer Mantel, Fellkragen', hut='#5f93b3')
P = (14.4, 15.6)
KO, IR, MA = (34.8, 19.2), (36.0, 19.2), (36.9, 18.4)


def gast(id, name, aussehen, wo, *weg, **k):
    return person(id, name, aussehen, wo, list(weg) or [s(wo, 600, tut='umsehen')], **k)


AUFTRAG = dict(
    id='bild', nr=10,
    titel='Das ganze Bild // The whole picture',
    untertitel='Dreißig Jahre fehlt ein Foto. Heute ist noch Film in der Kamera. // One photograph has been missing for thirty years. Today there is still film in the camera.',
    wetter='snow', zeit='daemmerung',
    leute=[MARLIES, dict(id='irma', name='Irma Holm', look=IRMA), dict(id='konrad', name=KONRAD, look=LODEN)],
    anfang=[
        ['', 'Es schneit zum ersten Mal in diesem Jahr. Die Frau in der Tür klopft sich den Mantel ab und lacht dabei über sich selbst. // It is snowing for the first time this year. The woman in the doorway is brushing down her coat and laughing at herself.'],
        ['irma', 'Irma Holm. Ich suche einen Fotografen. Er hat mich vor dreißig Jahren einmal aufgenommen, an der Haltestelle, ohne zu fragen. // Irma Holm. I am looking for a photographer. He took a picture of me once, thirty years ago, at the tram stop, without asking.'],
        ['', 'Hinter dir fällt etwas um. Marlies hat ihre Tasse losgelassen. // Behind you something falls over. Marlies has let go of her cup.'],
        ['ich', 'Sie wollen ihn zur Rede stellen. // You want to confront him.'],
        ['irma', 'Zur Rede? Ich will mich bedanken. // Confront him? I want to thank him.'],
        ['irma', 'Auf dem Bild ist mein Bruder Jakob. Drei Wochen später fuhr er wieder hinaus, und diesmal kam er nicht zurück. Es gibt kein anderes Foto von uns beiden. Kein einziges. // My brother Jakob is in that picture. Three weeks later he went to sea again, and this time he did not come back. There is no other photograph of the two of us. Not one.'],
        ['ich', 'Und die Verlobung? // And the engagement?'],
        ['irma', 'Ein Mann, der ein Bild ansieht und mich nicht fragt? Ich schicke dem Fotografen seit dreißig Jahren in Gedanken Blumen. // A man who looks at a picture and does not ask me? In my mind I have been sending that photographer flowers for thirty years.'],
        ['', 'Als du dich umdrehst, ist der Stuhl hinter dir leer. Marlies’ Mantel ist weg. Der Zettel aus der untersten Schublade auch. // When you turn round, the chair behind you is empty. Marlies’s coat is gone. So is the note from the bottom drawer.'],
    ],
    woran='Himmelblauer Mantel, einundneunzig Jahre, sehr entschlossen. // Sky-blue coat, ninety-one years old, very determined.',
    abschnitte=[
        dict(
            einblendung=['Vier Uhr, der Schnee bleibt liegen. Marlies geht durch die Färbergasse, ohne Stock und ohne Bescheid zu sagen. // Four o’clock, and the snow is settling. Marlies is walking through Färbergasse, without a stick and without having told anyone.'],
            tipp='Folge Marlies. Sie geht langsam, also geh du noch langsamer. // Follow Marlies. She walks slowly, so walk even more slowly.',
            start=(15.5, 5.5), passanten=4, verlustweite=11, nachsicht=1.9,
            ziel=person('marlies', 'Marlies', MARLIES_DRAUSSEN, 'tuer_nord_2', [
                s((9.6, 5.6), 4, tut='notiz', blick='sued', sagt='Links. Das steht hier. Links. // Left. That is what it says. Left.'),
                s('west_ende', 1, merke=True),
                s('dom_oben', 5, tut='umsehen', blick='ost', ruft='tanz', sagt='Früher waren die Gassen kürzer. // The lanes used to be shorter.'),
                s((11.8, 16.6), 8, tut='lachen', blick=P, moment='tanzen', merke=True, sagt='Ach. Der Mittwochschor. // Oh. The Wednesday choir.'),
                s((18.0, 19.8), 2.7, umdrehen=True),
                s((21.6, 21.8), 8, tut='zuhoeren', blick=(22.8, 21.8), moment='schirm', ruft='sch', merke=True),
                s((21.6, 21.8), 3, traegt='schirm', tut='lachen', blick=(22.8, 21.8), sagt='Meiner? Wenn Sie das sagen, Kind. // Mine? If you say so, child.'),
                s((28.6, 20.4), 2.7, umdrehen=True, merke=True),
                s((31.4, 19.6), 10, tut='umsehen', blick='ost', moment='sieht_ihn', sagt='Er hat noch denselben Hut. // He still has the same hat.'),
                s((32.5, 23.4), 9, tut='notiz', blick='nord', merke=True, moment='zettel', sagt='„Konrad fragen.“ Morgen. Morgen frage ich ihn. // “Ask Konrad.” Tomorrow. Tomorrow I will ask him.'),
                s((32.5, 23.4), 5, tut='verschraenkt', blick='kamera', sagt='Du kannst jetzt herauskommen. Du atmest zu laut. // You can come out now. You breathe too loudly.'),
            ], tempo=0.95),
            personen=[
                gast('albert', 'Albert Sand', ALBERT, (14.0, 15.6), s((14.0, 15.6), 1, wartet='tanz', blick='ost'), *walzer(*P, runden=7, versatz=4)),
                gast('hedwig', 'Hedwig', HEDWIG, (14.8, 15.6), s((14.8, 15.6), 1, wartet='tanz', blick='west'), *walzer(*P, runden=7, versatz=0)),
                gast('thea', 'Thea Morgen', THEA, (26.0, 17.0), s((22.8, 21.8), 0.5, blick=(21.6, 21.8), wartet='sch'), s((22.8, 21.8), 9, tut='geben', blick=(21.6, 21.8), sagt='Den haben Sie verloren. Ganz bestimmt. Eben gerade. // You lost this one. I am quite sure. Just now.'), s((22.8, 21.8), 3, traegt='', tut='winken', blick='ost'), s('buchgasse_mitte', 0), s('kai_west', 60, tut='umsehen'), erst='tanz', traegt='schirm', tempo=1.4),
                gast('emil', 'Emil Harms', EMIL, (6.0, 17.5), s('dom_oben', 3, tut='winken', blick='kamera'), s('west_ende', 0), s('faerber_ost', 4), s('allee_nord', 90, tut='uhr'), traegt='aktentasche'),
                gast('oskar', 'Oskar Behn', OSKAR, (17.0, 15.0), s((17.0, 15.0), 600, tut='notiz', blick=(18.2, 15.0))),
                gast('martha', 'Martha Lund', MARTHA, (18.2, 15.0), s((18.2, 15.0), 600, tut='lachen', blick=(17.0, 15.0))),
                gast('konrad', KONRAD, LODEN, 'halt', s((35.4, 18.8), 600, tut='zuhoeren', blick='sued', traegt='umschlag')),
            ],
        ),
        dict(
            einblendung=['Marlies wartet jetzt an der Haltestelle, neben Irma. „Zehn Minuten“, hat sie gesagt. „Dann überlege ich es mir anders.“ Konrad ist am Kanal. Und er wird dir folgen, wie immer. // Marlies is now waiting at the tram stop, next to Irma. “Ten minutes,” she said. “Then I will change my mind.” Konrad is down by the canal. And he will follow you, as always.'],
            tipp='Führ Konrad zur Haltestelle an der Lindenallee. Dreh dich nicht zu lange um und lauf ihm nicht davon. // Lead Konrad to the tram stop on Lindenallee. Do not look back for too long, and do not run away from him.',
            entdeckt=['Konrad bleibt stehen. „Du führst mich irgendwohin“, sagt er. „Das merkt man an deinen Schultern.“ // Konrad stops. “You are leading me somewhere,” he says. “I can tell by your shoulders.”'],
            verloren=['Er ist stehen geblieben und du nicht. Wer führt, muss auch warten können. // He stopped and you did not. If you want to lead, you have to be able to wait.'],
            art='fuehren', start='kai_west', hin='halt', passanten=5,
            ziel=person('konrad', KONRAD, LODEN, (7.4, 31.5), [
                s(KO, 4, tut='umsehen', blick='ost', ruft='er_ist_da', sagt='Warum bleibst du stehen? Hier bleibe nur ich stehen. // Why are you stopping? I am the only one who stops here.'),
                s(KO, 9, tut='zuhoeren', blick='sued', moment='erstes', ruft='irma1'),
                s(KO, 6, tut='reden', blick=IR, ruft='kon1', sagt='Ich habe Ihnen alles kaputt gemacht. // I ruined everything for you.'),
                s(KO, 8, tut='zuhoeren', blick=IR, wartet='irma3', ruft='irma2'),
                s(KO, 14, tut='lachen', blick=IR, moment='zweites', ruft='zwei'),
                s(KO, 7, tut='zuhoeren', blick=MA, ruft='mar1'),
                s(KO, 7, tut='lachen', blick=MA, ruft='kon2', sagt='Und was wolltest du mich fragen? // And what did you want to ask me?'),
                s(KO, 8, tut='hurra', blick='kamera', ruft='mar2'),
            ], folgtBis='da', tempo=1.75),
            personen=[
                gast('irma', 'Irma Holm', IRMA, IR,
                     s(IR, 2, tut='uhr', blick='west', wartet='irma1'),
                     s(IR, 8, tut='verschraenkt', blick='ost', sagt='Sie sind das. Der Mann mit der Kamera. // It is you. The man with the camera.'),
                     s(IR, 1, tut='zuhoeren', blick=KO, wartet='irma2'),
                     s(IR, 8, tut='reden', blick=KO, ruft='irma3', sagt='Kaputt? Es ist das einzige Bild, das ich von meinem Bruder habe. Danke. // Ruined? It is the only picture I have of my brother. Thank you.'),
                     s(IR, 14, tut='lachen', blick=KO, moment='zweites', wartet='zwei'),
                     s(IR, 90, tut='lachen', blick=MA)),
                gast('marlies', 'Marlies', MARLIES_DRAUSSEN, MA,
                     s(MA, 2, tut='notiz', blick='nord', wartet='mar1'),
                     s(MA, 7, tut='notiz', blick=KO, wartet='kon2', sagt='Auf meinem Zettel steht: „Konrad fragen.“ // My note says: “Ask Konrad.”'),
                     s(MA, 1, tut='zuhoeren', blick=KO, wartet='mar2'),
                     s(MA, 90, tut='reden', blick=KO, sagt='Wann du wieder anfängst. // When you are starting again.')),
                gast('anton', 'Professor Feld // Professor Feld', ANTON, (27.0, 18.6), s((27.0, 18.6), 600, tut='winken', blick='sued')),
                gast('nora', 'Nora Feld', NORA, (26.0, 18.8), s((26.0, 18.8), 600, tut='lachen', blick=(27.0, 18.6))),
                gast('lotte', 'Lotte Krug', LOTTE, (12.8, 21.2), s((12.8, 21.2), 600, tut='geben', blick=(12.8, 19.9)), traegt='blumen'),
                gast('pablo', 'Pablo', PABLO, (12.8, 19.9), s((12.8, 19.9), 600, tut='lachen', blick=(12.8, 21.2)), traegt='korb'),
                gast('viktor', 'Viktor Hahn', VIKTOR, (20.0, 17.4), s((20.0, 17.4), 600, tut='hurra', blick='kamera'), traegt='geigenkasten'),
            ],
        ),
    ],
    augenblicke=dict(
        tanzen=moment('Walzer im Schnee // Waltz in the snow', 'Albert und Hedwig tanzen auf dem Markt. Ohne Musik, ohne Ausrede. // Albert and Hedwig are dancing on the market square. No music, no excuses.', wichtig=False),
        schirm=moment('Noch ein Schirm // Another umbrella', 'Thea hat einen Schirm für Marlies gefunden. // Thea has found an umbrella for Marlies.', wichtig=False),
        sieht_ihn=moment('Marlies sieht ihn // Marlies sees him', 'Marlies steht am Rand vom Markt und sieht zu Konrad hinüber. // Marlies stands at the edge of the market square and looks across at Konrad.'),
        zettel=moment('Der alte Zettel // The old note', 'Marlies liest einen Zettel, der dreißig Jahre alt ist. // Marlies is reading a note that is thirty years old.', wichtig=False),
        erstes=moment('Das erste Bild // The first picture', 'Konrad und Irma stehen nebeneinander und sehen sich nicht an. // Konrad and Irma stand side by side and do not look at each other.'),
        zweites=moment('Das zweite Bild // The second picture', 'Eine Minute später. Beide lachen. // A minute later. They are both laughing.'),
    ),
    wand=[
        frage('Seit wann weiß Marlies, dass Konrad jeden Abend dort steht? // How long has Marlies known that Konrad stands there every evening?', [
            ('Seit heute // Since today', 'Sie ging ohne Umweg hin. Wer sucht, geht nicht geradeaus. // She walked straight there. People who are searching do not walk in a straight line.', False),
            ('Seit dreißig Jahren // For thirty years', 'Sie kam jeden Winter einmal bis zu dieser Ecke. Und ging wieder. Sie hatte ja einen Zettel. // Once every winter she came as far as that corner. And left again. After all, she had a note.', True),
            ('Seit Irma in der Tür stand // Since Irma stood in the doorway', 'Da ist nur die Tasse gefallen. Der Rest war schon lange lose. // That was only when the cup fell. The rest had been loose for a long time.', False),
        ], beweis=['sieht_ihn', 'zettel'], belegt='Fünfzehn Schritte. Weiter ist sie nie gekommen. // Fifteen paces. She never got any further than that.', offen='Marlies sagt: „Das musst du nicht aufheben.“ Du merkst es dir trotzdem. // Marlies says: “You need not keep that.” You remember it anyway.'),
        frage('Zwei Bilder von derselben Haltestelle. Welches gibst du Irma? // Two pictures of the same tram stop. Which one do you give Irma?', [
            ('Nur das erste, es ist ehrlicher // Only the first, it is more honest', 'Auf dem ersten sehen zwei Leute aus, als hätten sie sich nichts zu sagen. So fing es damals auch an. // In the first, two people look as if they had nothing to say to each other. That is how it started back then, too.', False),
            ('Nur das zweite, es ist schöner // Only the second, it is nicer', 'Schön ist es. Aber ohne das erste weiß niemand, wie weit der Weg war. // It is nice. But without the first, nobody knows how far they had come.', False),
            ('Beide // Both', 'Eins für das, was man sieht. Eins für das, was man sieht, wenn man bleibt. // One for what you see. One for what you see if you stay.', True),
        ], beweis=['zweites'], belegt='Konrad hält es lange gegen das Licht. „Gerade“, sagt er. „Endlich mal gerade.“ // Konrad holds it up to the light for a long time. “Straight,” he says. “Straight at last.”', offen='Das zweite Bild fehlt. Konrad lacht, bis ihm die Brille beschlägt. „Dann geht noch mal hin“, sagt er. „Alle.“ // The second picture is missing. Konrad laughs until his glasses steam up. “Then go back,” he says. “All of you.”'),
    ],
    wahl=dict(frage='Konrads alte Kamera liegt auf dem Schreibtisch. Marlies sieht dich an. „Das entscheidest du.“ // Konrad’s old camera is lying on the desk. Marlies looks at you. “This one is up to you.”', optionen=[
        dict(id='gb_zurueck', text='Ihm die Kamera zurückgeben // Give him back the camera', folge=[
            ['', 'Konrad dreht am Rädchen. Es klickt. Nach dreißig Jahren klickt es einfach. // Konrad turns the little wheel. It clicks. After thirty years, it simply clicks.'],
            ['konrad', 'Da ist noch Film drin. // There is still film in it.'],
            ['ich', 'Wie viele? // How many?'],
            ['konrad', 'Elf. // Eleven.'],
        ]),
        dict(id='gb_fenster', text='Sie ins Fenster stellen, neben seinen Namen // Put it in the window, next to his name', folge=[
            ['', 'Im Fenster der Detektei steht jetzt eine alte Kamera. Daneben ein Schild, frisch gemalt: „Konrad Moos, Beobachtung. Auf Wunsch auch zweimal.“ // In the agency’s window there is now an old camera. Beside it a freshly painted sign: “Konrad Moos, observation. Twice, on request.”'],
            ['konrad', 'Das ist zu viel Text für ein Schild. // That is too much text for a sign.'],
            ['marlies', 'Ich habe es vorgelesen. Es passt. // I read it aloud. It fits.'],
        ]),
    ]),
    nachspiel=[
        dict(wenn=None, zeilen=[['', 'Am Abend hängen zehn Aufträge an der Wand. Zu jedem gibt es ein Bild, und zu jedem Bild ein zweites, das keiner bestellt hat. // That evening ten jobs are hanging on the wall. There is a picture for each of them, and for each picture a second one that nobody ordered.']]),
        dict(wenn='sc_offen', zeilen=[['', 'Der Schirmständer vor dem Fundbüro, leer, bei Sonnenschein. // The umbrella stand outside the lost property office, empty, in the sunshine.']]),
        dict(wenn='bk_einladung', zeilen=[['', 'Ein Schachbrett im Café Krone und zwei leere Kuchenteller. // A chessboard at Café Krone and two empty cake plates.']]),
        dict(wenn='bk_spiel', zeilen=[['', 'Ein Briefkasten mit einem Schild. Er ist dienstags immer noch voll. // A letter box with a name plate. It is still full on Tuesdays.']]),
        dict(wenn='hw_plan', zeilen=[['', 'Eine junge Frau und ein alter Herr, Arm in Arm. Donnerstag. // A young woman and an old gentleman, arm in arm. Thursday.']]),
        dict(wenn='rs_tueren', zeilen=[['', 'Drei Rosen in einem Glas, unscharf, weil alle drei Damen gerade lachen. // Three roses in a jar, blurred, because all three ladies are laughing.']]),
        dict(wenn='kf_saite', zeilen=[['', 'Ein Kasper mit Geige. Man hört ihn fast. Zum Glück nur fast. // A Punch with a violin. You can almost hear him. Fortunately only almost.']]),
        dict(wenn=None, zeilen=[
            ['marlies', 'Zettel: Morgen, neun Uhr, neuer Auftrag. // Note: tomorrow, nine o’clock, new job.'],
            ['ich', 'Für mich oder für Konrad? // For me or for Konrad?'],
            ['', 'Marlies dreht den Zettel um. Auf der Rückseite steht nichts. Sie sagt es trotzdem. // Marlies turns the note over. There is nothing on the back. She says it anyway.'],
            ['marlies', 'Für euch beide. // For both of you.'],
        ]),
    ],
    verloren=['Der Schnee füllt die Spuren schneller, als du schauen kannst. // The snow is filling the footprints faster than you can look.'],
    entdeckt=['„Ich bin einundneunzig“, sagt Marlies, ohne sich umzudrehen. „Taub bin ich nicht.“ // “I am ninety-one,” says Marlies without turning round. “I am not deaf.”'],
)
