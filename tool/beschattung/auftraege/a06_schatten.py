from teile import *

GRAU2 = look('#7a7770', skin='#e8c2a4', hair='#5a3b1e', hat='cap', build='normal', kleidung='Grauer Mantel, schwarze Schuhe', hut='#55524c')
GRAU3 = look('#6e767c', skin='#d8a882', hair='#2a1d14', hat='cap', build='tall', kleidung='Grauer Mantel, schwarze Schuhe', hut='#4a5056')


def grauer(id, aussehen, start, orte, **k):
    return person(id, 'Ein grauer Mantel // A grey coat', aussehen, start, orte, kreis=True, **k)


AUFTRAG = dict(
    id='schatten', nr=6,
    titel='Wer geht hinter dir? // Who is walking behind you?',
    untertitel='Heute folgst du niemandem. Heute lässt du folgen. // Today you follow nobody. Today you let someone follow you.',
    wetter='clear', zeit='tag',
    leute=[MARLIES, dict(id='konrad', name=KONRAD, look=GRAU)],
    anfang=[
        ['', 'Auf dem Schreibtisch liegen alle Bilder der letzten Wochen. Marlies hat eine Lupe danebengelegt und tut, als würde sie Blumen gießen. Es gibt hier keine Blumen. // All the pictures from the past few weeks are lying on the desk. Marlies has put a magnifying glass beside them and is pretending to water the flowers. There are no flowers in here.'],
        ['ich', 'Er war schon auf meinem ersten Film. Ich habe ihn nur nicht gesehen. // He was on my very first film. I just did not see him.', 'gruen_mittwoch'],
        ['ich', 'Auf meinem ersten Film ist er nicht. Aber ich weiß, dass er da war. // He is not on my first film. But I know he was there.', '!gruen_mittwoch'],
        ['ich', 'Jeder Auftrag, dieselbe Zeitung. Ich glaube, er hat sie nie umgeblättert. // Every job, the same newspaper. I do not think he has ever turned the page.'],
        ['marlies', 'Und nun? // And now?'],
        ['ich', 'Jetzt gehe ich spazieren. Und er kommt mit. // Now I am going for a walk. And he is coming along.'],
        ['marlies', 'Er weiß, dass du Grün kennst. Er wird Grau tragen. Grau trägt hier jeder zweite. // He knows that you know green. He will be wearing grey. Every other person around here wears grey.'],
        ['', 'Sie sagt es, bevor sie auf ihren Zettel sieht. Dann sieht sie auf ihren Zettel, und der ist leer. // She says it before she looks at her note. Then she looks at her note, and it is blank.'],
        ['marlies', 'Wer folgt, hat Angst, dich zu verlieren. Versteck dich, dann kommt er näher. // Someone who is following you is afraid of losing you. Hide, and he will come closer.'],
    ],
    woran='Grauer Mantel, Mütze, Zeitung. Er bleibt stehen, wenn du stehen bleibst. // Grey coat, cap, newspaper. He stops when you stop.',
    abschnitte=[dict(
        einblendung=['Mittag am Brunnen. Drei graue Mäntel, drei Mützen, drei Zeitungen. Einer davon gehört zu dir. // Midday at the fountain. Three grey coats, three caps, three newspapers. One of them belongs to you.'],
        tipp='Fotografiere ihn in drei verschiedenen Gegenden. Sieht er dich kommen, hält er die Zeitung hoch. Tauch unter, dann sucht er dich. // Photograph him in three different areas. If he sees you coming, he holds up his newspaper. Go under cover and he will come looking for you.',
        art='entdecken', start='brunnen', passanten=9,
        ziel=person('konrad', KONRAD, GRAU, (27.5, 15.4), [
            s(None, 4, traegt='umschlag', tut='lachen', blick='kamera', sagt='Dreimal erwischt. Das hat dreißig Jahre lang keiner geschafft. // Caught three times. Nobody has managed that in thirty years.'),
            s((22.6, 21.6), 1),
            s((22.6, 21.6), 9, tut='geben', blick='nord', moment='umschlag', sagt='Der ist für dich. Lies ihn, wenn sie nicht hinsieht. // This is for you. Read it when she is not looking.'),
            s((22.6, 21.6), 1, traegt=''),
            s((29.5, 19.5), 5, tut='winken', blick='kamera', sagt='Und halt die Kamera gerader! // And hold that camera straighter!'),
            s('halt', 1),
        ], folgtBis='erkannt', tempo=1.75),
        personen=[
            grauer('grau_a', GRAU2, (18.6, 17.4), [s((18.6, 17.4), 24, tut='zeitung', blick='sued'), s('markt_west', 9, tut='umsehen'), s('kai_mitte', 16, tut='zeitung', blick='west'), s('kai_ost', 8, tut='uhr'), s('markt_ost', 10, tut='zeitung', blick='west')], tempo=1.2),
            grauer('grau_b', GRAU3, (31.6, 20.6), [s((31.6, 20.6), 18, tut='zeitung', blick='west'), s('halt', 14, tut='uhr'), s('park_tor', 14, tut='zeitung', blick='ost'), s('teich', 12, tut='umsehen'), s('allee_nord', 8, tut='zeitung', blick='sued'), s('faerber_mitte', 12, tut='uhr')], tempo=1.3),
        ],
    )],
    augenblicke=dict(umschlag=moment('Er legt etwas hin // He puts something down', 'Der Mann im grauen Mantel lässt einen Umschlag am Brunnen liegen, für dich. // The man in the grey coat leaves an envelope by the fountain, for you.')),
    wand=[
        frage('Drei graue Mäntel. Welcher war es? // Three grey coats. Which one was it?', [
            ('Der große an der Haltestelle // The tall one at the tram stop', 'Der hat wirklich auf die Bahn gewartet. Seit Stunden. Der Arme. // He really was waiting for the tram. For hours. Poor man.', False),
            ('Der, der stehen bleibt, wenn ich stehen bleibe // The one who stops when I stop', 'Drei Gegenden, drei Bilder, derselbe Schnurrbart. // Three areas, three pictures, the same moustache.', True),
            ('Der mit der Zeitung am Brunnen // The one with the newspaper by the fountain', 'Der hat umgeblättert. Zweimal sogar. // He turned the page. Twice, in fact.', False),
        ], beweis=['wer:konrad'], belegt='Schnurrbart, Brille, braune Schuhe. Endlich ein Gesicht. // Moustache, glasses, brown shoes. A face at last.', offen='Du weißt es. Marlies weiß es auch. Sie sieht nicht einmal hin. // You know. Marlies knows, too. She does not even look.'),
        frage('Warum hat er sich dreimal erwischen lassen? // Why did he let himself be caught three times?', [
            ('Er ist alt geworden // He has grown old', 'Er ist auf seinen Bildern in fünf Straßen gleichzeitig. Alt ist der nicht. // In his pictures he is in five streets at once. That is not old.', False),
            ('Er wollte, dass du ihn findest // He wanted you to find him', 'Beim dritten Mal hielt er die Zeitung verkehrt herum. Das passiert ihm nicht. Das macht er. // The third time, he was holding the newspaper upside down. That does not happen to him. He does that.', True),
            ('Er hat dich mit jemandem verwechselt // He mistook you for someone else', 'Auf dem Umschlag steht dein Name. // Your name is on the envelope.', False),
        ], beweis=['umschlag'], belegt='Wer flieht, lässt keine Post da. // People who run away do not leave post behind.', offen='Der Umschlag liegt vor dir. Das reicht als Beweis. // The envelope is lying in front of you. That is proof enough.'),
    ],
    wahl=dict(frage='Im Umschlag steckt ein alter Dienstausweis. Konrad Moos, Beobachtung. Ausgestellt von dieser Detektei. Was tust du? // In the envelope is an old staff pass. Konrad Moos, observation. Issued by this very agency. What do you do?', optionen=[
        dict(id='sh_fragen', text='Ihn Marlies zeigen // Show it to Marlies', folge=[
            ['', 'Du legst den Ausweis auf ihren Tisch. Marlies sieht ihn lange an. Dann zieht sie die unterste Schublade auf und legt einen Zettel daneben. Er ist gelb vor Alter. Darauf steht: „Konrad fragen.“ // You put the pass on her desk. Marlies looks at it for a long time. Then she opens the bottom drawer and puts a note beside it. It is yellow with age. It says: “Ask Konrad.”'],
            ['marlies', 'Er war der Beste. Niemand drehte sich nach ihm um. Vor dreißig Jahren legte er mir eines Morgens die Kamera hin und ging. // He was the best. Nobody ever turned round for him. One morning thirty years ago he put his camera down in front of me and left.'],
            ['ich', 'Und Sie haben ihn nie gefragt? // And you never asked him?'],
            ['marlies', 'Ich habe es mir aufgeschrieben. // I made a note of it.'],
        ]),
        dict(id='sh_schweigen', text='Ihn einstecken und schweigen // Pocket it and keep quiet', folge=[
            ['', 'Du steckst den Ausweis ein. Marlies fragt nicht. Sie gießt die Blumen, die es nicht gibt. // You pocket the pass. Marlies does not ask. She waters the flowers that do not exist.'],
            ['marlies', 'Hat er noch denselben Hut? // Does he still have the same hat?'],
            ['ich', 'Wer? // Who?'],
            ['marlies', 'Niemand. Ich habe laut gelesen. // Nobody. I was reading aloud.'],
            ['', 'In ihrer Hand ist kein Zettel. // There is no note in her hand.'],
        ]),
    ]),
    nachspiel=[
        dict(wenn=None, zeilen=[
            ['', 'Hinter dem Ausweis steckt noch etwas, ein Streifen aus einem Notizbuch: „Du siehst gut hin. Aber du hörst zu früh auf. K. M.“ // There is something else behind the pass, a strip from a notebook: “You look well. But you stop too soon. K. M.”'],
        ]),
    ],
    verloren=['Du hast ihn abgehängt. Das war nicht der Plan. // You have shaken him off. That was not the plan.'],
    entdeckt=['Er faltet die Zeitung zusammen und geht. Morgen ist er wieder da. // He folds up his newspaper and leaves. Tomorrow he will be back.'],
)
