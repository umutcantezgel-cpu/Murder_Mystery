from teile import *

LOTTE = look('#5e6f8c', hair='#cfc7ba', hat='cloche', build='normal', gender='w', kleidung='Blaugrauer Mantel, Perlenkette', merkmal='Weißes, welliges Haar', hut='#44546e')
PABLO = look('#4f8a54', skin='#b98563', hair='#1d1512', hat='beret', build='slim', kleidung='Grüne Arbeitsjacke, Schürze', hut='#8c3a3a')
ELLI = look('#b8663f', hair='#7a3b22', hat='kopftuch', build='broad', gender='w', kleidung='Orangefarbene Jacke, grüne Schürze', hut='#4f7a4a')
MARTHA = look('#7b4a6b', hair='#b9a58c', hat='beret', build='small', gender='w', kleidung='Pflaumenblauer Mantel, grauer Rock', hut='#54304a')
STAND, FRAU = (12.8, 21.0), (12.8, 19.8)

AUFTRAG = dict(
    id='rosen', nr=7,
    titel='Rosen im Voraus // Roses in advance',
    untertitel='Jeden Freitag liegt eine Rose vor der Tür. Niemand will es gewesen sein. // Every Friday there is a rose on the doorstep. Nobody admits to it.',
    wetter='clear', zeit='tag',
    leute=[MARLIES, dict(id='lotte', name='Lotte Krug', look=LOTTE)],
    anfang=[
        ['lotte', 'Ich möchte, dass das aufhört. // I want it to stop.'],
        ['', 'Frau Krug stellt ein Marmeladenglas auf den Tisch. Darin steht eine rote Rose, sehr aufrecht. Frau Krug sitzt genauso. // Mrs Krug puts a jam jar on the table. There is a red rose in it, standing very straight. Mrs Krug sits just like it.'],
        ['lotte', 'Jeden Freitag, seit zwei Jahren. Keine Karte. Ich habe gewartet, ich habe hinter dem Vorhang gestanden, ich habe Mehl auf die Stufe gestreut. // Every Friday, for two years. No card. I have waited, I have stood behind the curtain, I have sprinkled flour on the step.'],
        ['ich', 'Und? // And?'],
        ['lotte', 'Eine schmutzige Stufe. // A dirty step.'],
        ['ich', 'Eine Rose in der Woche. Es gibt Schlimmeres. // One rose a week. There are worse things.'],
        ['lotte', 'Nein. Vor zwei Jahren ist mein Heinz gestorben. Ich wollte freitags nie wieder an etwas denken. Und jetzt wache ich freitags auf und freue mich. Auf einen Fremden. Das geht nicht. // No, there are not. My Heinz died two years ago. I never wanted to think about anything on a Friday again. And now I wake up on Fridays and look forward to it. To a stranger. That will not do.'],
        ['marlies', 'Zettel: Blumen kommen vom Blumenstand. Das ist kein Geheimnis, das ist ein Anfang. // Note: flowers come from the flower stall. That is not a secret, that is a start.'],
    ],
    woran='Freitagmorgen am Blumenstand. Achte auf jemanden mit einem Korb. // Friday morning at the flower stall. Look out for someone with a basket.',
    abschnitte=[dict(
        einblendung=['Freitag, acht Uhr. Am Blumenstand riecht es nach Regen von gestern. Ein junger Mann mit roter Mütze kommt über den Markt. // Friday, eight o’clock. The flower stall smells of yesterday’s rain. A young man in a red cap comes across the market square.'],
        tipp='Folge dem Boten. Er kennt jede Tür, also bleib auf der anderen Seite der Gasse. // Follow the messenger. He knows every door, so stay on the other side of the lane.',
        start=(20.5, 21.5), passanten=9,
        ziel=person('pablo', 'Pablo', PABLO, (24.0, 15.4), [
            s(STAND, 6, tut='zuhoeren', blick=FRAU, ruft='da', sagt='Morgen, Frau Elli. Freitag ist Rosentag. // Morning, Elli. Friday is rose day.'),
            s(STAND, 5, tut='geben', blick=FRAU, moment='buch', wartet='liste'),
            s(STAND, 2.7, traegt='korb', umdrehen=True),
            s((8.6, 14.2), 2.7, umdrehen=True, merke=True),
            s((5.4, 12.6), 5, tut='geben', blick='west', moment='rose1', sagt='Eins. Leise. Die Dame schläft lang. // One. Quietly. The lady sleeps late.'),
            s((6.0, 21.4), 2.7, umdrehen=True, merke=True),
            s((5.4, 28.6), 5, tut='geben', blick='west', moment='rose2', ruft='martha', sagt='Zwei. Die hier spielt Schach. // Two. This one plays chess.'),
            s((6.2, 30.6), 3.5, tut='umsehen', blick='nord', sagt='Und weg. Nie erwischen lassen, hat er gesagt. // And off. Never get caught, he said.'),
            s((5.4, 33.4), 5, tut='geben', blick='west', moment='rose3', merke=True, sagt='Drei. Frau Krug. Kein Mehl heute, danke schön. // Three. Mrs Krug. No flour today, thank you very much.'),
            s('kai_west', 2.7, umdrehen=True, traegt=''),
            s((14.6, 31.4), 6, tut='tasse', blick='sued', merke=True),
            s('buchgasse_mitte', 2.7, umdrehen=True),
            s(STAND, 6, tut='reden', blick=FRAU, ruft='zurueck', merke=True, sagt='Sag mal, Elli. Wer zahlt das eigentlich? // Say, Elli. Who is actually paying for this?'),
            s(STAND, 9, tut='zuhoeren', blick=FRAU, moment='bezahlt', wartet='gezeigt'),
            s(STAND, 4, tut='lachen', blick=FRAU, sagt='Acht Jahre noch? Dann werde ich hier ja alt! // Another eight years? I shall grow old here!'),
        ], tempo=1.4),
        personen=[
            person('elli', 'Elli vom Blumenstand // Elli from the flower stall', ELLI, FRAU, [
                s(FRAU, 5, tut='umsehen', blick='sued', wartet='da'),
                s(FRAU, 6, tut='notiz', blick=STAND, ruft='liste', sagt='Dreimal Domgasse. Haken, Haken, Haken. // Domgasse three times. Tick, tick, tick.'),
                s(FRAU, 5, tut='geben', blick=STAND),
                s(FRAU, 1, tut='verschraenkt', blick='sued', wartet='zurueck'),
                s(FRAU, 5, blick=STAND, tut='zuhoeren'),
                s(FRAU, 9, tut='geben', blick=STAND, ruft='gezeigt', sagt='Heinz Krug. Alles auf einmal, zehn Jahre im Voraus. Er kam im Morgenmantel aus dem Krankenhaus herüber. // Heinz Krug. All at once, ten years in advance. He came over from the hospital in his dressing gown.'),
                s(FRAU, 60, tut='notiz', blick='sued'),
            ]),
            person('martha', 'Martha Lund', MARTHA, (5.0, 28.5), [
                s((5.2, 28.6), 3, wartet='martha', tut='umsehen'), s((5.4, 28.6), 6, traegt='blumen', tut='lachen', blick='ost', sagt='Freitag. // Friday.'), s((5.0, 28.5), 1, drin=300),
            ], erst='martha', tempo=0.6),
            loden((26.5, 21.4), [s((26.5, 21.4), 26, tut='zeitung', blick='west'), s((9.5, 14.8), 26, tut='winken', blick='kamera'), s((8.6, 31.5), 40, tut='foto', blick='west'), s('kai_mitte', 14, tut='uhr'), s((17.4, 22.6), 200, tut='winken', blick='kamera')], tempo=1.4),
        ],
    )],
    augenblicke=dict(
        buch=moment('Haken in der Liste // Ticks on the list', 'Elli hakt im Bestellbuch drei Türen ab. // Elli ticks off three doors in her order book.', wichtig=False),
        rose1=moment('Die erste Tür // The first door', 'Pablo legt eine Rose vor eine fremde Tür. // Pablo puts a rose outside a stranger’s door.'),
        rose2=moment('Die zweite Tür // The second door', 'Auch hier eine Rose. Auch hier wohnt jemand allein. // A rose here, too. Someone lives alone here, too.'),
        rose3=moment('Die Tür von Frau Krug // Mrs Krug’s door', 'Eine Rose auf einer sehr sauberen Stufe. // A rose on a very clean step.', wichtig=False),
        bezahlt=moment('Das Bestellbuch // The order book', 'Elli zeigt Pablo eine alte Seite. Bezahlt, zehn Jahre im Voraus. // Elli shows Pablo an old page. Paid, ten years in advance.'),
    ),
    wand=[
        frage('Für wen sind die Rosen? // Who are the roses for?', [
            ('Nur für Frau Krug // Only for Mrs Krug', 'Dann hätte ein Korb für eine einzige Rose sehr viel Platz. // That would be a very large basket for a single rose.', False),
            ('Für alle in der Domgasse, die allein wohnen // For everyone in Domgasse who lives alone', 'Drei Türen, drei Namensschilder mit nur einem Namen. // Three doors, three name plates with only one name on them.', True),
            ('Für alle, die ihre Miete nicht zahlen // For everyone who is behind with the rent', 'Das wäre ein sehr höflicher Vermieter. // That would be a very polite landlord.', False),
        ], beweis=['rose1', 'rose2'], belegt='Eine Rose vor einer fremden Tür. Frau Krug wird sehr lange auf dieses Bild sehen. // A rose at someone else’s door. Mrs Krug will look at this picture for a very long time.', offen='Frau Krug wird es erst glauben, wenn sie selbst durch die Gasse geht. // Mrs Krug will only believe it when she walks down the lane herself.'),
        frage('Und wer bezahlt sie? // And who is paying for them?', [
            ('Der Bote selbst // The messenger himself', 'Pablo hat Elli heute zum ersten Mal danach gefragt. Er wusste es auch nicht. // Today Pablo asked Elli about it for the first time. He did not know, either.', False),
            ('Ein heimlicher Verehrer // A secret admirer', 'Das stimmt sogar. Nur ist er seit zwei Jahren tot. // That is even true. Only he has been dead for two years.', False),
            ('Heinz Krug, zehn Jahre im Voraus // Heinz Krug, ten years in advance', 'Im Morgenmantel. Drei Tage bevor er starb. // In his dressing gown. Three days before he died.', True),
        ], beweis=['bezahlt'], belegt='Eine alte Seite, eine Unterschrift mit einem großen H. // An old page, a signature with a capital H.', offen='Elli würde das Buch jederzeit zeigen. Man muss nur fragen. // Elli would show the book any time. You only have to ask.'),
        frage('Warum nicht nur für seine Frau? // Why not just for his wife?', [
            ('Es gab Mengenrabatt // There was a bulk discount', 'Elli gibt keinen Rabatt. Nicht einmal im Morgenmantel. // Elli does not give discounts. Not even to dressing gowns.', False),
            ('Damit sie jemanden zum Fragen hat // So that she has someone to ask', 'Drei Frauen in einer Gasse, und jede wundert sich allein. Heinz dachte, das hält keine Woche. Er kannte seine Lotte. Er wusste nicht, wie stur sie ist. // Three women in one lane, each wondering on her own. Heinz thought it would not last a week. He knew his Lotte. He did not know how stubborn she is.', True),
            ('Er hat sich in der Tür geirrt // He got the wrong door', 'Zweimal, zwei Jahre lang, jeden Freitag? // Twice, for two years, every Friday?', False),
        ]),
    ],
    wahl=dict(frage='Frau Krug fragt: „Wer ist es?“ Was sagst du? // Mrs Krug asks: “Who is it?” What do you say?', optionen=[
        dict(id='rs_sagen', text='Es ist Heinz // It is Heinz', folge=[
            ['', 'Frau Krug sagt nichts. Sie dreht das Marmeladenglas, bis die Rose sie ansieht. // Mrs Krug says nothing. She turns the jam jar until the rose is facing her.'],
            ['lotte', 'Zehn Jahre. Der Mann konnte nicht einmal für zwei Tage einkaufen. // Ten years. That man could not even shop two days ahead.'],
            ['lotte', 'Und die anderen beiden? // And the other two?'],
            ['ich', 'Wundern sich auch. // Are wondering, too.'],
        ]),
        dict(id='rs_tueren', text='Fragen Sie drei Türen weiter // Ask three doors down', folge=[
            ['ich', 'In Ihrer Gasse gibt es noch zwei Marmeladengläser. Gehen Sie einmal klingeln. // There are two more jam jars in your lane. Go and ring a doorbell.'],
            ['lotte', 'Ich klingle nicht bei Fremden. // I do not ring strangers’ doorbells.'],
            ['ich', 'Dann nehmen Sie die Rose mit. Dann sind Sie keine Fremde. // Then take the rose with you. Then you will not be a stranger.'],
            ['', 'Sie nimmt das Glas mit beiden Händen und geht. An der Tür dreht sie sich um, als hätte sie jemand gerufen. // She picks up the jar with both hands and leaves. At the door she turns round, as if someone had called her.'],
        ]),
    ]),
    nachspiel=[
        dict(wenn='rs_sagen', zeilen=[['', 'Seitdem streut Frau Krug freitags wieder etwas auf die Stufe. Kein Mehl. Kekse, für den Boten. // Since then, Mrs Krug has been leaving something on the step again on Fridays. Not flour. Biscuits, for the messenger.']]),
        dict(wenn='rs_tueren', zeilen=[['', 'Freitags um vier steht jetzt in der Domgasse ein Tisch auf dem Pflaster. Drei Rosen in einem Glas, drei Tassen, und Martha bringt den Damen Schach bei. // On Fridays at four there is now a table on the cobbles in Domgasse. Three roses in one jar, three cups, and Martha is teaching the ladies chess.']]),
        dict(wenn=None, zeilen=[['', 'Unter der Tür liegt wieder ein Foto. Diesmal bist du von vorn darauf, und du lächelst. Hinten steht: „Heute hast du bis zum Schluss gewartet.“ // There is another photograph under the door. This time it shows you from the front, and you are smiling. On the back it says: “Today you waited until the end.”']]),
    ],
    verloren=['Der Bote kennt jede Abkürzung. Du kennst seit heute eine weniger. // The messenger knows every short cut. As of today, you know one fewer.'],
    entdeckt=['„Pst!“, macht Pablo und legt den Finger an die Lippen. „Wenn Sie es verraten, ist es nur noch eine Blume.“ // “Shh!” says Pablo, finger to his lips. “If you give it away, it is only a flower.”'],
)
