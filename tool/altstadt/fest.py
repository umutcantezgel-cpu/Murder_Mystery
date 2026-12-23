"""Das Lichterfest: Was alle einmal konnten und keiner mehr angefangen hat."""
from bausteine import *  # noqa: F403

SACHEN = {
    'haken': dict(name='Vierundzwanzig Haken für Lichterketten // Twenty-four hooks for strings of lights', was='draht'),
    'laternen': dict(name='Sechsundvierzig kleine Laternen // Forty-six small lanterns', was='lampe'),
    'stoff': dict(name='Ein altes Banner // An old banner', was='tuch', farbe='#8c3f58'),
    'zuendholz': dict(name='Eine Schachtel Streichhölzer // A box of matches', was='streichholzschachtel'),
}

FEST = ['gefallen:fest_zettel']
# Alle auf dem Markt, am Abend des Lichterfests.
RUND = [
    hier('marlies', (22.2, 19.6), s((22.2, 19.6), 60, tut='zuhoeren', blick='west', moment='lichterfest')), hier('konrad', (23.2, 20.2), s((23.2, 20.2), 60, tut='foto', blick='west')),
    hier('berta', (17.7, 20.4), s((17.7, 20.4), 60, tut='tasse', blick='ost', moment='lichterfest')), hier('gustl', (18.9, 19.5), s((18.9, 19.5), 60, tut='lachen', blick='ost')),
    hier('wanda', (20.4, 19.4), s((20.4, 19.4), 60, tut='umsehen', blick='sued', moment='lichterfest')), hier('kolb', (24.6, 18.4), s((24.6, 18.4), 60, tut='tasse', blick='west')), hier('thea', (25.2, 19.0), s((25.2, 19.0), 60, tut='lachen', blick='west')),
    hier('albert', (27.2, 15.8), *walzer(26.8, 15.8, runden=6)), hier('hedwig', (26.4, 15.8), *walzer(26.8, 15.8, runden=6, versatz=4)),
    hier('oskar', (17.4, 17.6), s((17.4, 17.6), 60, tut='verschraenkt', blick='ost')), hier('anton', (17.7, 17.4), s((17.7, 17.4), 60, tut='umsehen', blick='ost')), hier('nora', (18.4, 18.2), s((18.4, 18.2), 60, tut='zuhoeren', blick='west')),
    hier('ilja', (21.2, 14.6), s((21.2, 14.6), 60, tut='jubel', blick='sued', moment='festmusik')), hier('viktor', (22.4, 14.6), s((22.4, 14.6), 60, tut='reden', blick='sued')),
    hier('timo', (20.6, 21.4), s((20.6, 21.4), 8, tut='hurra'), s((23.0, 21.8), 8, tut='jubel'), s((19.4, 21.6), 8, tut='hurra')), hier('mila', (21.4, 21.2), s((21.4, 21.2), 60, tut='jubel', blick='nord', moment='lichterfest'), traegt='laterne'),
    hier('elli', (16.6, 19.4), s((16.6, 19.4), 60, tut='lachen', blick='ost')), hier('emil', (16.4, 20.4), s((16.4, 20.4), 60, tut='tasse', blick='ost')), hier('tilo', (24.0, 21.8), s((24.0, 21.8), 60, tut='geben', blick='west')),
    hier('wieland', (26.0, 20.8), s((26.0, 20.8), 60, tut='verschraenkt', blick='west')), hier('aylin', (26.4, 21.8), s((26.4, 21.8), 60, tut='lachen', blick='west')),
]

GEFALLEN = [
    gefallen('fest_zettel', 'marlies', 'Ein Blatt von früher // A page from before',
        ['# Marlies hat Staub auf der Nase. // Marlies has dust on her nose.', 'Ich habe die Schublade ganz unten aufgeräumt. Die räumt man nur einmal im Leben auf. Darin lag das hier. // I have been clearing out the bottom drawer. You only clear that one out once in your life. This was in it.', '# Ein Haufen Schnipsel. Jemand hat das Blatt zerrissen und dann doch nicht weggeworfen. // A pile of scraps. Someone tore the page up and then did not throw it away after all.',
         '> Wer zerreißt etwas und hebt es auf? // Who tears something up and keeps it?', 'Ich. // I do.'],
        [
            griff('An der Tür der Detektei das zerrissene Blatt zusammensetzen. // Piece together the torn page by the agency door.', (10.4, 5.4), dict(
                handgriff='brief', id='aushang', titel='Das zerrissene Blatt // The torn page', auftrag='Setze zusammen, was Marlies zerrissen hat. // Put together what Marlies tore up.', teile=12, schrift='druck', papier='F0E2BE',
                text='LICHTERFEST\n\nam Markt, wenn es dunkel wird.\n\nJeder bringt ein Licht mit.\nWer keines hat, bekommt eins.\n\nPunsch: Berta\nHaken: Rathaus, Dachboden\nLaternen: im Handwagen\nMusik: wer kann\n\nWer fängt an? // FESTIVAL OF LIGHTS\n\nin the market, when it gets dark.\n\nEveryone brings a light.\nIf you have none, you get one.\n\nPunch: Berta\nHooks: town hall attic\nLanterns: in the handcart\nMusic: anyone who can\n\nWho will start?',
                stellen=[dict(id='anfang', worte='Wer fängt an? // Who will start?', name='Die letzte Zeile // The last line', text='Darunter ist Platz für eine Unterschrift. Er ist leer geblieben. Zwanzig Jahre lang. // Below it there is room for a signature. It stayed empty. For twenty years.')],
                frage='Warum gibt es das Fest nicht mehr? // Why is there no festival any more?')),
            sprich('marlies', 'Mit Marlies über das Blatt reden. // Talk to Marlies about the page.', ['Ich habe es damals geschrieben. Und aufgehängt. Und gewartet, wer unterschreibt. // I wrote it, back then. And put it up. And waited to see who would sign.', '> Und keiner hat. // And nobody did.', 'Sie haben mich alle gefragt, wer es denn dieses Jahr macht. Alle! Und ich habe gesagt: Das wüsste ich auch gern. // They all asked me who was doing it this year. All of them! And I said: I would like to know that, too.',
                '# Sie dreht den Stift in der Hand. // She turns the pencil in her hand.', 'Dabei hätte ich ja selbst unterschreiben können. Darauf bin ich erst heute gekommen. Mit Staub auf der Nase. // And I could have signed it myself. That only occurred to me today. With dust on my nose.'],
                frage='Sie schiebt dir das Blatt hin. Unter der letzten Zeile ist viel Platz. // She pushes the page towards you. There is plenty of room below the last line.',
                antworten=[
                    ('Unterschreiben und ihr den Stift geben // Sign it and hand her the pencil', ['# Du unterschreibst. Marlies unterschreibt darunter, sehr klein. Dann streicht sie es durch und schreibt es noch einmal, groß. // You sign. Marlies signs underneath, very small. Then she crosses it out and writes it again, large.', 'So. Jetzt sind es zwei. Zwei sind ein Anfang. // There. Now there are two. Two is a beginning.'], dict(merker='fe_zwei')),
                    ('Das Blatt wieder an die Litfaßsäule hängen // Put the page back up on the advertising column', ['# Am Mittag hängt es. Bis zum Abend stehen neun Namen darauf und ein Pfotenabdruck. // By noon it is up. By evening there are nine names on it, and one paw print.', 'Neun. Und ich habe zwanzig Jahre gedacht, die wollen nicht. // Nine. And for twenty years I thought they did not want to.'], dict(merker='fe_viele')),
                ]),
        ], wenn=['gefallen>=20', 'auftrag:gruen'],
        ende=['Reden Sie mit Wanda wegen der Haken. Mit Kolb wegen des Handwagens. Mit Berta wegen des Punschs. Und mit Ilja, falls er etwas ohne h-Moll kann. Ich mache Zettel. // Talk to Wanda about the hooks. To Kolb about the handcart. To Berta about the punch. And to Ilja, in case he knows something not in B minor. I will write notes.']),

    gefallen('fest_haken', 'wanda', 'Der Dachboden vom Rathaus // The town hall attic',
        ['Ist es wahr? Marlies hat unterschrieben? // Is it true? Marlies has signed?', '> In groß. // In large letters.', '# Wanda schließt kurz die Augen. Hinter ihr geht eine Laterne an. // Wanda closes her eyes for a moment. A lamp comes on behind her.', 'Die Haken liegen auf dem Dachboden. Ich habe sie jedes Jahr gezählt. Aber die Tür hat seit letztem Winter ein neues Schloss, und den Schlüssel hat jemand sehr gut aufgehoben. // The hooks are in the attic. I have counted them every year. But since last winter the door has had a new lock, and someone has put the key somewhere very safe.', '> Wo? // Where?', 'Das weiß keiner mehr. So gut. // Nobody knows any more. That safe.'],
        [
            griff('Die Tür zum Dachboden öffnen. Wanda hat gesagt: „Mit Erlaubnis. Ich bin ja die Erlaubnis.“ // Open the attic door. Wanda said: “With permission. I am the permission.”', 'tuer_nord_4', dict(
                handgriff='dietrich', id='dachboden', titel='Die Tür zum Dachboden // The attic door', auftrag='Hebe die Stifte, bis sie klicken. // Lift the pins until they click.', stifte=4, schwer='mittel', schloss='messing',
                ende='Vierundzwanzig Haken in einer Kiste, jeder in Zeitung gewickelt. Obenauf liegt ein Zettel in Wandas Schrift: „Noch da. Ihr auch?“ // Twenty-four hooks in a crate, each wrapped in newspaper. On top is a note in Wanda’s handwriting: “Still here. Are you?”'), gibt='haken', aktion='Schloss öffnen // Open the lock'),
            sprich('wanda', 'Wanda die Haken bringen. Sie ist in der Dämmerung und am Abend unterwegs. // Take the hooks to Wanda. She is out at dusk and in the evening.', ['# Sie packt einen nach dem anderen aus und legt sie auf den Boden, bis daraus ein Kreis wird. // She unwraps them one by one and lays them on the ground until they form a circle.', 'Wohin mit der Kette? // Where should the lights go?'], nimmt='haken', frage='Vierundzwanzig Haken reichen einmal. // There are enough hooks to do it once.',
                antworten=[
                    ('Rund um den Brunnen, wo alle stehen // All around the fountain, where everyone stands', ['Dann sieht jeder jeden. Gut. // Then everyone can see everyone. Good.'], dict(merker='fe_brunnen')),
                    ('Vom Brunnen die Gasse hinauf, damit jeder den Weg findet // From the fountain up the lane, so that everyone finds the way', ['Dann kommt auch, wer nicht weiß, ob er eingeladen ist. Gut. // Then even those who are not sure they are invited will come. Good.'], dict(merker='fe_gasse')),
                ]),
        ], wenn=FEST),

    gefallen('fest_laternen', 'kolb', 'Fürs nächste Mal // For next time',
        ['Ein nächstes Mal. // A next time.', '# Er sagt es, als stünde es in einem Formular, das er noch nie ausfüllen durfte. // He says it as if it were in a form he had never been allowed to fill in.', 'Sechsundvierzig Laternen stehen in meinem Keller. Staubig, aber vollzählig. Der Handwagen hat allerdings nur noch drei Räder. // There are forty-six lanterns in my cellar. Dusty, but complete. The handcart, however, is down to three wheels.'],
        [
            griff('Im Fundbüro die Laternen putzen und nachsehen, ob sie noch brennen können. // Clean the lanterns at the lost property office and check whether they still work.', (5.4, 21.8), dict(
                handgriff='nahaufnahme', titel='Unter dem Staub // Under the dust', auftrag='Wische den Staub weg. // Brush away the dust.', grund='dielen', belag='staub', rahmen='kiste',
                funde=[
                    dict(id='lampe', was='lampe', x=30, y=36, gross=1.2, sicht='pinsel', name='Eine kleine Laterne // A small lantern', text='Auf dem Boden steht mit Kinderschrift: Berta. // On the bottom it says in a child’s handwriting: Berta.'),
                    dict(id='kerze', was='kerze', x=70, y=34, gross=1.0, sicht='pinsel', name='Ein Kerzenstummel // The stub of a candle', text='Halb heruntergebrannt. Jemand hat ihn ausgeblasen und gedacht: bis nächstes Jahr. // Half burnt down. Someone blew it out and thought: until next year.'),
                    dict(id='zettel', was='zettel', x=54, y=72, gross=1.1, sicht='pinsel', name='Ein Zettel // A note', text='„Eine für jeden, der keine hat. Bitte nicht zählen, wer sie zurückbringt.“ // “One for everyone who has none. Please do not count who brings them back.”')],
                dinge=[dict(was='spinnwebe', x=86, y=16)]), gibt='laternen'),
            bringe('Den Handwagen mit den Laternen zum Brunnen schieben. // Push the handcart with the lanterns to the fountain.', (19.0, 18.8), ['# Das dritte Rad quietscht in Fis. Als du am Markt ankommst, gehen sechs Leute hinter dem Wagen her. Keiner hat sie gebeten. // The third wheel squeaks in F sharp. By the time you reach the market, six people are walking behind the cart. Nobody asked them to.'], nimmt='laternen', aktion='Laternen abstellen // Set down the lanterns'),
            sprich('kolb', 'Herrn Kolb sagen, dass die Laternen am Brunnen stehen. // Tell Mr Kolb that the lanterns are by the fountain.', ['Gut. Dann schließe ich den Vorgang ab. // Good. Then I will close the file.', '# Er nimmt den größten Stempel. „ABGEHOLT“. Er drückt ihn sehr langsam auf. // He takes the largest stamp. “COLLECTED.” He presses it down very slowly.', 'Darauf habe ich zwanzig Jahre gewartet. // I have been waiting twenty years for that.']),
        ], wenn=[*FEST, 'auftrag:schirme']),

    gefallen('fest_punsch', 'berta', 'Der Topf // The pot',
        ['Jetzt machen die das wirklich! Und ich habe keinen Topf! Der alte ist durch, das habe ich Ihnen doch erzählt. // They are really doing it! And I have no pot! The old one wore through, I told you that.', 'Kirschsaft habe ich, Orangen habe ich. Aber fünfzig Becher Punsch passen nicht in einen Teekessel! // I have cherry juice, I have oranges. But fifty cups of punch will not fit in a teapot!'],
        [
            sprich('tilo', 'Tilo nach einem großen Topf fragen. // Ask Tilo for a big pot.', ['Einen Topf für fünfzig? Haben wir. Aber Emma sitzt darin. // A pot for fifty? We have one. But Emma is sitting in it.', '> Die Kaffeemaschine? // The coffee machine?', 'Zum Entkalken. Fragen Sie Hedwig. Sie hat den vom Kirchenbasar. Man sagt, darin wurde einmal ein Kind gebadet. Ich war das Kind. // Being descaled. Ask Hedwig. She has the one from the church bazaar. They say a child was once bathed in it. I was the child.']),
            sprich('hedwig', 'Hedwig nach dem Topf vom Kirchenbasar fragen. // Ask Hedwig for the pot from the church bazaar.', ['Für das Lichterfest? // For the Festival of Lights?', '# Sie setzt sich auf die Treppe. // She sits down on the steps.', 'Da hat Albert mich zum ersten Mal gefragt, ob ich tanzen will. Und dann ist er weggelaufen, bevor ich Ja sagen konnte. Weil er ja nicht tanzen kann. // That is where Albert first asked me to dance. And then he ran off before I could say yes. Because he cannot dance, you see.', 'Nehmen Sie den Topf. Nehmen Sie auch den Deckel. Und Albert trägt. // Take the pot. Take the lid, too. And Albert will carry it.']),
            sprich('berta', 'Berta sagen, dass der Topf kommt. // Tell Berta that the pot is on its way.', ['Dann fehlt nur noch, was hineinkommt. Mein Rezept weiß ich auswendig. Fast. // Then all that is missing is what goes in it. I know my recipe by heart. Almost.'], frage='„Kirschsaft, Orangen, Nelken, Zimt. Und dann noch etwas. Etwas, das man nicht schmeckt, aber merkt.“ // “Cherry juice, oranges, cloves, cinnamon. And then something else. Something you do not taste, but notice.”',
                antworten=[
                    ('Eine Prise Salz // A pinch of salt', ['# Berta schlägt sich an die Stirn. // Berta slaps her forehead.', 'Salz! Mein Vater! Das Meer muss mit hinein, hat er gesagt, sonst ist es nur Saft! // Salt! My father! You have to put the sea in, he used to say, or it is only juice!']),
                    ('Viel mehr Zucker // A lot more sugar', ['Den schmeckt man. Und den Zahnarzt auch. // You do taste that. And the dentist as well.'], dict(falsch=True)),
                    ('Ein Schuss Kaffee von Emma // A dash of Emma’s coffee', ['Dann schläft hier bis Ostern keiner mehr. // Then nobody here will sleep until Easter.'], dict(falsch=True)),
                ]),
        ], wenn=FEST),

    gefallen('fest_musik', 'ilja', 'Etwas ohne h-Moll // Something not in B minor',
        ['Marlies hat mir einen Zettel gegeben. Darauf steht: „Fröhlich. Bitte.“ Zweimal unterstrichen. // Marlies gave me a note. It says: “Cheerful. Please.” Underlined twice.', 'Ich kann das. Ich habe es nur seit dem Konservatorium nicht mehr gemacht. Wissen Sie, was die Leute hier früher gesungen haben? // I can do that. I just have not done it since the conservatoire. Do you know what people here used to sing?'],
        [
            sprich('gustl', 'Gustl fragen, was er immer pfeift. // Ask Gustl what he is always whistling.', ['Das? Das hat der gepfiffen, der vor mir gefegt hat. Und der hatte es vom Lichterfest. // That? The man who swept here before me used to whistle it. And he got it from the Festival of Lights.', '# Er pfeift es dir vor, langsam. Am Kiosk stimmt jemand ein. // He whistles it for you, slowly. Over at the kiosk someone joins in.', 'Der Schluss ist, glaube ich, von mir. Ich habe ihn vergessen und dann einen gemacht. // I think the ending is mine. I forgot it and then made one up.']),
            griff('Das Lied auf dem Klavier im Café ausprobieren. // Try out the tune on the café piano.', 'im_cafe', dict(
                handgriff='klavier', id='festlied', titel='Das Lied vom Lichterfest // The Festival of Lights tune', auftrag='Höre zu und spiele nach. // Listen and play it back.', tempo=126, teile=[5, 10, 15], schwer='leicht',
                melodie=['C5', 'D5', 'E5', 'G5:2', 'E5', 'D5', 'C5', 'D5:2', 'G4', 'C5', 'D5', 'E5', 'D5', 'C5:2'],
                ende='In der Küche singt jemand mit. Und oben im ersten Stock. Und draußen auf dem Markt. // Someone in the kitchen is singing along. And upstairs on the first floor. And out in the market.'), aktion='Ans Klavier setzen // Sit down at the piano'),
            sprich('ilja', 'Ilja das Lied vorsummen. // Hum the tune to Ilja.', ['# Ilja hört mit geschlossenen Augen zu. // Ilja listens with his eyes closed.', 'C-Dur. Das ist ja fast unanständig. // C major. That is almost indecent.', '# Er spielt es. Beim zweiten Mal stampft er mit dem Fuß. // He plays it. The second time round he stamps his foot.', 'Sagen Sie Viktor, er soll das Krokodil mitbringen. Es kann Triangel. // Tell Viktor to bring the crocodile. It plays the triangle.']),
        ], wenn=FEST),

    gefallen('fest_kinder', 'mila', 'Wer kein Licht hat // If you have no light',
        ['Marlies hat gesagt, jeder bringt ein Licht mit. Aber wir haben zu Hause nur die Lampe im Bad. // Marlies said everyone has to bring a light. But at home we only have the lamp in the bathroom.', '# Sie sieht auf ihre Schuhe. // She looks at her shoes.', 'Und Timo sagt, wer kein Licht hat, muss drinnen bleiben. // And Timo says if you have no light you have to stay indoors.'],
        [
            sprich('timo', 'Mit Timo reden. // Talk to Timo.', ['Das habe ich nur gesagt, weil wir auch keins haben. Und weil es besser ist, wenn man drinnen bleiben muss, als wenn man nicht mitdarf. // I only said it because we have not got one either. And because it is better to have to stay in than not to be allowed to go.', '> Weißt du, was auf dem alten Zettel steht? // Do you know what it says on the old page?', 'Nein. // No.', '> „Wer keines hat, bekommt eins.“ // “If you have none, you get one.”', '# Timo sagt nichts. Dann zieht er die Nase hoch. // Timo says nothing. Then he sniffs.', 'Darf man auch zwei? Für Mila? // Are you allowed two? For Mila?'], wenn=['gefallen:fest_laternen']),
            sprich('mila', 'Mila sagen, dass am Brunnen eine Laterne für sie steht. // Tell Mila there is a lantern for her by the fountain.', ['Eine für mich allein? // One just for me?', '> Auf dem Boden steht noch kein Name. // There is no name on the bottom yet.', '# Sie denkt sehr lange nach. // She thinks for a very long time.', 'Dann schreibe ich nicht Mila darauf. Dann schreibe ich: Für die Nächste. // Then I will not write Mila on it. I will write: for the next one.']),
        ], wenn=[*FEST, 'auftrag:schirme']),

    gefallen('fest_abend', 'marlies', 'Das Lichterfest // The Festival of Lights',
        ['# Marlies hat keinen einzigen Zettel in der Hand. // Marlies is not holding a single note.', 'Haken hängen. Laternen stehen. Der Punsch riecht bis zu uns herauf. Und Ilja übt seit drei Stunden, fröhlich zu gucken. // The hooks are up. The lanterns are out. You can smell the punch all the way up here. And Ilja has been practising looking cheerful for three hours.', 'Heute Abend. Am Brunnen. Kommen Sie nicht zu früh, und kommen Sie nicht zu spät. // This evening. By the fountain. Do not come too early, and do not come too late.', '> Wann ist denn richtig? // When is right?', 'Wenn es dunkel wird. // When it gets dark.'],
        [
            warte('Bis zum Abend warten. // Wait for evening.', ABEND, '!wetter:rain'),
            sprich('marlies', 'Zum Brunnen gehen. Alle sind da. // Go to the fountain. Everyone is there.', ['# Der Markt ist voll und ganz still. Sechsundvierzig Laternen stehen am Brunnen, und keine brennt. // The market is full and perfectly quiet. Forty-six lanterns are standing by the fountain, and not one of them is lit.', '# Alle sehen sich um. Du kennst diesen Blick. So sehen Leute aus, die darauf warten, dass ein anderer anfängt. // Everyone looks around. You know that look. It is how people look when they are waiting for someone else to start.',
                'gustl: Wer macht denn das erste an? // So who is lighting the first one?', '# Marlies drückt dir eine Schachtel Streichhölzer in die Hand. // Marlies presses a box of matches into your hand.'], frage='Zwanzig Leute halten den Atem an. // Twenty people are holding their breath.',
                buehne=RUND,
                antworten=[
                    ('Die erste Laterne selbst anzünden // Light the first lantern yourself', ['# Das Streichholz zischt. Ein kleines, gelbes Licht, kaum größer als ein Daumennagel. // The match hisses. A small yellow light, hardly bigger than a thumbnail.', '# Dann hält Berta ihre Laterne daran. Und Gustl seine an Bertas. Und dann geht es so schnell, dass keiner mehr sagen kann, wer der Letzte war. // Then Berta holds her lantern to it. And Gustl holds his to Berta’s. And after that it goes so fast that nobody can say who was last.'], dict(merker='fe_ich')),
                    ('Die Streichhölzer Wanda geben // Give the matches to Wanda', ['wanda: Mir? Ich mache das doch jeden Abend. // Me? But I do this every evening.', '> Heute sehen alle hin. // Tonight everyone is watching.', '# Wanda zündet die erste Laterne an, und zum ersten Mal in zwanzig Jahren klatscht jemand. Dann klatschen alle. Sie dreht sich um, um zu sehen, für wen. // Wanda lights the first lantern, and for the first time in twenty years somebody claps. Then everybody claps. She turns round to see who it is for.'], dict(merker='fe_wanda')),
                    ('Mila hochheben und ihr die Laterne hinhalten // Lift Mila up and hold the lantern out to her', ['mila: Ich darf? Wirklich ich? // Me? Am I really allowed?', '# Sie pustet aus Versehen das erste Streichholz aus. Sie pustet aus Versehen auch das zweite aus. Beim dritten hält der ganze Markt die Luft an. // By accident she blows out the first match. By accident she also blows out the second. At the third the whole market holds its breath.', '# Es brennt. Sie flüstert: „Gute Nacht, Dunkel.“ // It lights. She whispers: “Good night, dark.”'], dict(merker='fe_mila')),
                ]),
            foto('Ein Bild vom Lichterfest machen. Am besten eines, auf dem viele Gesichter sind. // Take a picture of the Festival of Lights. Best of all, one with lots of faces.', ['moment:lichterfest', 'wer:wanda'], ['konrad: Haben Sie gesehen? Sie haben kein einziges Licht fotografiert. // Did you notice? You did not photograph a single light.', '> Nur die Gesichter. // Only the faces.', 'konrad: Dann ist es ein gutes Bild. // Then it is a good picture.'], buehne=RUND, hin=(21.0, 22.0)),
            sprich('marlies', 'Zu Marlies stellen. // Go and stand with Marlies.', ['# Ihr steht am Rand, wo das Licht aufhört. Es hört ziemlich weit draußen auf. // You are standing at the edge, where the light ends. It ends quite a long way out.', 'Wissen Sie, was auf meinem Zettel für heute steht? // Do you know what my note for today says?', '> Was denn? // What?', '# Sie zeigt ihn dir. Diesmal ist der Stift nicht leer gewesen. Darauf steht: „Nicht aufschreiben. Merken.“ // She shows it to you. This time the pen was not empty. It says: “Do not write down. Remember.”'], buehne=RUND),
        ], wenn=['gefallen:fest_haken', 'gefallen:fest_laternen', 'gefallen:fest_punsch', 'gefallen:fest_musik', 'gefallen:fest_kinder'], lohn='fest', merker='lichterfest',
        ende=['# Bis lange nach Mitternacht fegt Gustl den Markt. Berta hält die Laterne. Er fegt sehr langsam. // Until long after midnight Gustl sweeps the market. Berta holds the lantern. He sweeps very slowly.', '# Am nächsten Morgen hängt an der Litfaßsäule ein neues Blatt. „Lichterfest. Nächstes Jahr. Wer fängt an?“ Darunter stehen einundzwanzig Namen. // The next morning there is a new page on the advertising column. “Festival of Lights. Next year. Who will start?” Below it are twenty-one names.']),
]

KLEIDER = [
    dict(id='seemann', name='Mantel eines Seemanns // A sailor’s coat', text='Riecht nach Salz und ein wenig nach Kanarienvogel. // Smells of salt and faintly of canary.', look=look('#22304a', hair='#4a3524', hat='cap', build='broad', kleidung='Dunkelblaue Seemannsjacke', hut='#1b2436')),
    dict(id='lehrer', name='Herrn Wielands Reservemantel // Mr Wieland’s spare coat', text='In der Tasche steckt noch ein Stück Kreide. Und ein Hundekuchen. // There is still a piece of chalk in the pocket. And a dog biscuit.', look=look('#7a6348', hair='#4a3524', hat='fedora', build='tall', kleidung='Brauner Tweedmantel', hut='#5c4934')),
    dict(id='bande', name='Uniform der Bande // The gang uniform', text='Ein roter Schal und eine Regel: Wer etwas findet, darf es nicht behalten. // A red scarf and one rule: if you find something, you cannot keep it.', look=look('#b03a34', hair='#4a3524', build='slim', kleidung='Rote Jacke, kurzer Schal')),
    dict(id='post', name='Alte Postjacke // Old postal jacket', text='Von Emils Großvater. Ganz unten in der Tasche klebt etwas. // It belonged to Emil’s grandfather. Something is stuck at the very bottom of the pocket.', look=look('#d0a42c', hair='#4a3524', hat='cap', build='slim', kleidung='Gelbe Postjacke', hut='#2c4468')),
    dict(id='detektei', name='Der Mantel vom ersten Tag // The coat from the first day', text='Marlies hat ihn vor vierzig Jahren für einen Partner gekauft, der nie kam. „Doch“, sagt sie. „Nur später.“ // Marlies bought it forty years ago for a partner who never came. “Oh yes,” she says. “Only later.”', look=look('#c2a06a', hair='#4a3524', hat='fedora', build='normal', kleidung='Heller Trenchcoat', hut='#8a6c42')),
    dict(id='tanz', name='Tanzjacke // Dancing jacket', text='Aus Rosas altem Tanzsaal. Sie dreht sich ein bisschen später als man selbst. // From Rosa’s old dance hall. It turns a little later than you do.', look=look('#5a2f4e', hair='#4a3524', hat='top', build='slim', kleidung='Pflaumenfarbener Frack', hut='#2a1b28')),
    dict(id='regen', name='Theas gelber Regenhut // Thea’s yellow rain hat', text='So gelb, dass Pfützen zurückleuchten. // So yellow that puddles shine back.', look=look('#e2b22e', hair='#4a3524', hat='cloche', build='normal', kleidung='Gelber Regenmantel', hut='#e8bd3c')),
    dict(id='schaffner', name='Mütze der Linie drei // The cap of line three', text='„Sie gilt noch“, hat Oskar gesagt. // “It is still valid,” said Oskar.', look=look('#2f4a3c', hair='#4a3524', hat='cap', build='normal', kleidung='Dunkelgrüne Schaffnerjacke', hut='#24382e')),
    dict(id='loden', name='Konrads grüner Hut // Konrad’s green hat', text='Man wird darin nicht unsichtbar. Aber man bleibt eher stehen. // It does not make you invisible. But you do tend to stop more often.', look=look('#46603f', hair='#4a3524', hat='fedora', build='normal', kleidung='Moosgrüner Lodenmantel', hut='#3b5135')),
    dict(id='fest', name='Mantel mit Wachsflecken // A coat with drops of wax', text='Vom Abend, an dem alle angefangen haben. Die Flecken gehen nicht heraus. Zum Glück. // From the evening when everybody started. The drops of wax will not come out. Fortunately.', look=look('#8c3f58', hair='#4a3524', hat='beret', build='normal', kleidung='Weinroter Mantel', hut='#d9a92c')),
]


def kette(id, wenn, *haken):
    """Lichterketten von Haken zu Haken: (x, y, Höhe)."""
    return [
        dict(id=f'kette_{id}_{i}', art='lichterkette', name='Eine Lichterkette // A string of lights', orte=[[a[0], a[1]]], hoch=a[2], bis=list(b), wenn=['gefallen:fest_haken', wenn], texte=[])
        for i, (a, b) in enumerate(zip(haken, haken[1:]))
    ]


# Vierundzwanzig Haken reichen einmal: um den Markt herum oder die Gasse hinauf.
TIERE = [
    *kette('markt', 'fe_brunnen', (16.5, 17.5, 2.0), (17.6, 12.05, 2.5), (22.0, 11.6, 2.7), (26.4, 12.05, 2.5), (31.5, 17.5, 2.0), (24.5, 19.5, 2.0), (27.5, 23.5, 2.0), (21.5, 23.95, 2.4), (15.5, 23.5, 2.0), (16.5, 17.5, 2.0), (24.5, 19.5, 2.0)),
    *kette('gasse', 'fe_gasse', (16.5, 17.5, 2.0), (24.5, 19.5, 2.0), (22.95, 11.9, 2.5), (20.05, 10.9, 2.5), (22.95, 9.9, 2.5), (20.05, 8.9, 2.5), (22.95, 7.9, 2.5), (16.6, 6.9, 2.4)),
]
