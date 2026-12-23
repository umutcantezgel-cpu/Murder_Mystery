from teile import *

IDA = look('#7c3b3f', hair='#c9b8a0', hat='bun', build='normal', outfit='dress', gender='w', kleidung='Weinrotes Kleid, Strickjacke', merkmal='Lesebrille an einer Kette')
JONAS = look('#a8562e', hair='#3b2a1e', hat='cap', build='slim', kleidung='Rostrote Jacke, dunkle Hose', hut='#2f5f9e')
TILO = look('#a8562e', hair='#3b2a1e', hat='cap', build='slim', kleidung='Rostrote Jacke, dunkle Hose', hut='#c8a02c')
HENK = look('#d8cfbc', skin='#d2a37c', hair='#8a8580', build='broad', kleidung='Leinenschürze, aufgekrempeltes Hemd', merkmal='Grauer Vollbart')

DORT = (36.6, 5.6)

AUFTRAG = dict(
    id='paket', nr=4,
    titel='Das Paket // The parcel',
    untertitel='Zwölf Bücher sind weg. Und jeden Abend trägt der Lehrling etwas hinaus. // Twelve books are gone. And every evening the apprentice carries something out.',
    wetter='clear', zeit='daemmerung',
    leute=[MARLIES, dict(id='ida', name='Ida Amsel', look=IDA), dict(id='jonas', name='Jonas', look=JONAS)],
    anfang=[
        ['', 'Unter der Tür liegt ein Umschlag ohne Absender. Du legst ihn beiseite, denn über ihm steht schon jemand. // There is an envelope under the door with no sender on it. You put it aside, because someone is already standing over it.'],
        ['ida', 'Ida Amsel, Buchladen am Markt. Mir fehlen zwölf Bücher, und ich weiß leider auch, wer sie hat. // Ida Amsel, the bookshop on the market square. I am missing twelve books, and I am afraid I know who has them.'],
        ['ich', 'Dann brauchen Sie mich doch nicht. // Then you do not need me.'],
        ['ida', 'Jonas ist seit zwei Jahren mein Lehrling. Er weint bei Hundebüchern. So einer klaut nicht. Aber seit drei Wochen geht er jeden Abend mit einem Paket weg und sieht mir nicht mehr in die Augen. // Jonas has been my apprentice for two years. He cries over books about dogs. Someone like that does not steal. But for three weeks he has been leaving with a parcel every evening, and he no longer looks me in the eye.'],
        ['ida', 'Und seit gestern fehlt auch das grüne Heft. Das erste Kassenbuch meines Vaters. Dafür zahlt kein Mensch einen Pfennig. Das nimmt nur jemand, der mir wehtun will. // And since yesterday the green notebook has been missing, too. My father’s first cash book. Nobody would pay a penny for it. Only someone who wants to hurt me would take that.'],
        ['ich', 'Woran erkenne ich ihn? // How will I recognise him?'],
        ['ida', 'Rostrote Jacke, blaue Mütze. Achten Sie auf die Mütze. Sein Bruder Tilo kellnert im Café nebenan und sieht genauso aus. Der trägt Gelb. // Rust-red jacket, blue cap. Mind the cap. His brother Tilo waits tables at the café next door and looks exactly the same. He wears yellow.'],
    ],
    woran='Rostrote Jacke, blaue Mütze. Der mit der gelben Mütze ist der Bruder. // Rust-red jacket, blue cap. The one in the yellow cap is the brother.',
    abschnitte=[dict(
        einblendung=['Kurz nach sechs. Im Buchladen geht das hintere Licht aus. Jonas kommt heraus, mit einem Paket unter dem Arm. // Just after six. The light at the back of the bookshop goes out. Jonas comes out with a parcel under his arm.'],
        tipp='Blaue Mütze. Nicht die gelbe. // Blue cap. Not the yellow one.',
        start=(17.5, 21.5), passanten=9,
        ziel=person('jonas', 'Jonas', JONAS, (12.5, 23.0), [
            s((12.5, 22.6), 3, umdrehen=True, sagt='Sie hat nichts gesehen. Bestimmt nicht. // She saw nothing. Surely not.'),
            s((13.6, 17.6), 2.7, merke=True, umdrehen=True),
            s((20.6, 13.6), 0.5, ruft='bruder'),
            s('katze', 5, tut='reden', blick='nord', sagt='Du kennst mich nicht, Tilo. Heute nicht. // You do not know me, Tilo. Not today.'),
            s('faerber_mitte', 1, merke=True),
            s((30.5, 5.8), 2.7, umdrehen=True),
            s((37.8, 5.8), 6, tut='geben', blick=DORT, moment='uebergabe', ruft='paket_da', merke=True, sagt='Nummer elf und zwölf. Der Wal ist innen noch wellig. // Numbers eleven and twelve. The whale is still wavy inside.'),
            s((37.8, 5.8), 5, traegt='', tut='zuhoeren', blick=DORT, ruft='henk_redet'),
            s((37.8, 5.8), 6, tut='geben', blick=DORT, moment='zahlt', sagt='Das ist von diesem Samstag. Zwei Samstage noch, dann bin ich quitt. // This is from this Saturday. Two more Saturdays and we are even.'),
            s((37.8, 5.8), 3, traegt='buecher', umdrehen=True),
            s('allee_nord', 1, merke=True),
            s('markt_ost', 2.7, umdrehen=True),
            s('brunnen', 8, tut='notiz', merke=True, moment='pruefen', sagt='Trocken. Gerade. Riecht nach Leim. Das merkt sie nie. // Dry. Straight. Smells of glue. She will never notice.'),
            s('buchgasse_mitte', 2.7, umdrehen=True),
            s('kai_west', 4, tut='uhr', merke=True, sagt='Halb sieben. Jetzt macht sie Tee. // Half past six. Now she will be making tea.'),
            s('im_laden', 2),
            s((12.5, 26.2), 9, tut='geben', blick='kamera', moment='regal', sagt='Abteilung Meer, Buchstabe M. Als wärst du nie weg gewesen. // Sea section, letter M. As if you had never been away.'),
            s((12.5, 26.2), 3, traegt='', tut='hurra', blick='kamera'),
        ], tempo=1.35, traegt='paket'),
        personen=[
            person('tilo', 'Tilo', TILO, (24.5, 5.8), [
                s((20.9, 9.3), 5, tut='verschraenkt', blick='sued', sagt='Du siehst aus wie einer, der was angestellt hat. // You look like someone who has been up to something.'),
                s((20.6, 13.6), 0), s((23.4, 22.6), 4, tut='uhr'), s('im_cafe', 60),
            ], erst='bruder', tempo=1.5, traegt='tuete'),
            person('henk', 'Meister Henk // Master Henk', HENK, DORT, [
                s(DORT, 1, blick=(37.8, 5.8), wartet='henk_redet'),
                s(DORT, 6, tut='reden', blick=(37.8, 5.8), sagt='Und das grüne Heft? Goldschnitt? // And the green notebook? Gilt edges?'),
                s(DORT, 20, tut='verschraenkt', blick=(37.8, 5.8), sagt='Dreißig Jahre binde ich Bücher. Du bist der Erste, der sich bei ihnen entschuldigt. // I have been binding books for thirty years. You are the first person who apologises to them.'),
            ]),
            loden((30.5, 14.8), [s((29.2, 14.9), 60, tut='zeitung', blick='west'), s('allee_nord', 14, tut='uhr'), s((25.4, 17.6), 40, tut='zeitung', blick='sued'), s('kai_mitte', 200, tut='foto', blick='west')], tempo=1.3),
        ],
    )],
    augenblicke=dict(
        uebergabe=moment('Das Paket wechselt die Hand // The parcel changes hands', 'Jonas gibt sein Paket dem Buchbinder in der Färbergasse. // Jonas hands his parcel to the bookbinder in Färbergasse.'),
        zahlt=moment('Jonas bezahlt // Jonas pays', 'Er zählt sein eigenes Geld in die Hand von Meister Henk. // He counts his own money into Master Henk’s hand.'),
        pruefen=moment('Nasenprobe am Brunnen // Sniff test at the fountain', 'Jonas riecht an einem Buch und strahlt. // Jonas smells a book and beams.', wichtig=False),
        regal=moment('Zurück ins Regal // Back on the shelf', 'Jonas stellt die Bücher heimlich zurück in den Laden. // Jonas secretly puts the books back in the shop.'),
    ),
    wand=[
        frage('Was ist in den Paketen? // What is in the parcels?', [
            ('Bücher, die er verkauft // Books he is selling', 'Dann käme er mit Geld zurück. Er kommt mit Büchern zurück. // Then he would come back with money. He comes back with books.', False),
            ('Kaputte Bücher, die er reparieren lässt // Damaged books he is having repaired', 'Hinaus wellig, zurück gerade. Und dann ins Regal, als wäre nichts gewesen. // Out wavy, back straight. And then onto the shelf, as if nothing had happened.', True),
            ('Kuchen für seinen Bruder // Cake for his brother', 'Der Bruder arbeitet in einem Café. Der hat Kuchen. // The brother works in a café. He has cake.', False),
        ], beweis=['uebergabe', 'regal'], belegt='Hin und zurück, auf zwei Bildern. So arbeitet kein Dieb. // There and back, in two pictures. No thief works like that.', offen='Ida wird fragen, ob du sicher bist. Du bist es. Nur zeigen kannst du es nicht. // Ida will ask whether you are sure. You are. You just cannot show her.'),
        frage('Wer bezahlt das alles? // Who is paying for all this?', [
            ('Ida, ohne es zu wissen // Ida, without knowing it', 'In der Kasse fehlt nichts. Das hätte sie dir zuerst gesagt. // There is nothing missing from the till. She would have told you that first.', False),
            ('Jonas, mit seinen Samstagen // Jonas, with his Saturdays', 'Er fegt samstags bei Meister Henk die Werkstatt. Darum die müden Augen. // On Saturdays he sweeps Master Henk’s workshop. Hence the tired eyes.', True),
            ('Meister Henk macht es umsonst // Master Henk does it for nothing', 'Er hat es angeboten. Jonas wollte nicht. // He offered. Jonas would not have it.', False),
        ], beweis=['zahlt'], belegt='Münzen, einzeln abgezählt. Das ist kein gestohlenes Geld. Das ist zusammengefegtes. // Coins, counted out one by one. That is not stolen money. That is money swept together.', offen='Meister Henk würde es bestätigen. Aber er redet lieber mit Büchern. // Master Henk would confirm it. But he prefers talking to books.'),
        frage('Zwölf Bücher aus demselben Regal, alle unten wellig. Was ist passiert? // Twelve books from the same shelf, all wavy at the bottom. What happened?', [
            ('Mäuse // Mice', 'Mäuse knabbern. Sie baden nicht. // Mice nibble. They do not bathe.', False),
            ('Jemand hat Tee verschüttet // Someone spilled tea', 'Für zwölf Bücher müsste man die ganze Kanne nehmen. // For twelve books you would need the whole pot.', False),
            ('Ein offenes Fenster im Regen // An open window in the rain', 'Unter dem Fenster steht das Regal mit dem Meer. Jonas hatte an jenem Abend abgeschlossen. Nur das Fenster hatte er vergessen. // The sea section stands under the window. Jonas had locked up that evening. All he had forgotten was the window.', True),
        ]),
    ],
    wahl=dict(frage='Ida wartet hinter dem Ladentisch. Was erzählst du ihr? // Ida is waiting behind the counter. What do you tell her?', optionen=[
        dict(id='pk_alles', text='Alles, auch das mit dem Fenster // Everything, including the window', folge=[
            ['ida', 'Ein Fenster? Wegen eines Fensters sieht der Junge mich drei Wochen nicht an? // A window? The boy has not looked at me for three weeks because of a window?'],
            ['', 'Sie geht nach hinten. Man hört nichts, dann ein Schniefen, dann zwei. // She goes into the back. You hear nothing, then a sniffle, then two.'],
            ['ida', 'Kommen Sie am Freitag. Es gibt Kuchen. Und das grüne Heft liegt dann auch wieder da, sagt er. Es war nie nass. Es sollte nur schön sein, zum Jubiläum. // Come on Friday. There will be cake. And the green notebook will be back by then, he says. It was never wet. He just wanted it to look nice for the anniversary.'],
        ]),
        dict(id='pk_freitag', text='Warten Sie bis Freitag // Wait until Friday', folge=[
            ['ich', 'Er ist kein Dieb. Mehr sage ich nicht. Warten Sie bis Freitag. // He is not a thief. I will say no more than that. Wait until Friday.'],
            ['ida', 'Am Freitag wird der Laden sechzig. // On Friday the shop turns sixty.'],
            ['ich', 'Ach was. // You do not say.'],
            ['', 'Ida sieht zum Regal mit dem Meer. Sie zählt. Dann nimmt sie die Brille ab und putzt sie sehr lange. // Ida looks at the sea section. She counts. Then she takes off her glasses and polishes them for a very long time.'],
        ]),
    ]),
    nachspiel=[
        dict(wenn='pk_alles', zeilen=[['', 'Am Freitag steht ein Schild im Fenster: „Bei Regen geschlossen. Das Fenster, nicht der Laden.“ // On Friday there is a sign in the window: “Closed when it rains. The window, not the shop.”']]),
        dict(wenn='pk_freitag', zeilen=[['', 'Am Freitag legt Jonas das grüne Heft auf den Ladentisch, neu gebunden. Ida schlägt es auf, liest die erste Zeile ihres Vaters und muss sich setzen. Das Fenster hat er dann von allein gebeichtet. // On Friday Jonas puts the green notebook on the counter, newly bound. Ida opens it, reads her father’s first line and has to sit down. After that he confessed about the window all by himself.']]),
        dict(wenn=None, zeilen=[
            ['', 'Abends öffnest du den Umschlag von der Türschwelle. Ein Foto. Darauf bist du, von hinten, in der Domgasse, mit der Kamera in der Hand. // In the evening you open the envelope from the doorstep. A photograph. It shows you from behind, in Domgasse, camera in hand.'],
            ['', 'Auf der Rückseite steht mit Bleistift: „Erst der Abstand, dann das zweite Bild.“ // On the back, in pencil: “First the distance, then the second picture.”'],
            ['marlies', 'Das ist kein schlechter Rat. // That is not bad advice.'],
        ]),
    ],
    verloren=['Zwei gleiche Jacken, eine Mütze zu viel. Du stehst allein in der Gasse. // Two identical jackets, one cap too many. You are standing alone in the lane.'],
    entdeckt=['Jonas drückt das Paket an sich. „Ich kann das erklären“, sagt er, obwohl du gar nichts gefragt hast. Dann rennt er. // Jonas clutches the parcel. “I can explain,” he says, although you have not asked anything. Then he runs.'],
)
