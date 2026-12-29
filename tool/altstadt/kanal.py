"""Magnetangeln am Kanal: was im Wasser liegt, wem es gehört, und was der Angelverein davon hält.

`was` ist eine Zeichnung aus `lib/handgriffe/bild/fundstuecke.dart`. `schwer` geht von 1 (Löffel) bis 3 (Eisenplatte): Je
schwerer, desto langsamer muss man ziehen.
"""
from bausteine import zeilen


def f(id, was, name, text, schwer=1, gross=1.0, wem=None, dank=None, falsch=None, farbe=None):
    d = dict(id='k_' + id, was=was, name=name, text=text, schwer=schwer, gross=gross)
    if wem:
        d['besitzer'] = wem
        d['dank'] = zeilen(dank, wem)
    if falsch:
        d['falsch'] = falsch
    if farbe:
        d['farbe'] = farbe
    return d


SAMMLUNGEN = [
    dict(id='haus', name='Aus Haus und Garten // From house and garden', funde=[
        f('pfanne', 'halbe_pfanne', 'Eine halbe Pfanne // Half a frying pan', 'Genau in der Mitte durch. Hier haben sich zwei getrennt und alles gerecht geteilt. // Straight down the middle. Two people parted here and divided everything fairly.', 2),
        f('deckel', 'topfdeckel', 'Ein Topfdeckel // A saucepan lid', 'Er passt auf keinen Topf. Das hat schon viele Deckel ins Wasser getrieben. // It fits no pan. That has driven many a lid into the water.', 1, wem='hedwig',
          dank=['Da ist er ja! Zwanzig Jahre koche ich die Kartoffeln mit einem Teller obendrauf. // There it is! For twenty years I have been boiling the potatoes with a plate on top.', '> Wie kommt er in den Kanal? // How did it get into the canal?', 'Albert hat damit Schlittschuhlaufen gelernt. Auf einem Bein hat er es bis zur Brücke geschafft. // Albert learned to skate on it. On one leg he made it as far as the bridge.'],
          falsch=dict(albert='Den kenne ich nicht. Und bitte zeigen Sie ihn nicht meiner Frau. // I have never seen it before. And please do not show it to my wife.')),
        f('gabel', 'bratgabel', 'Eine Bratgabel // A carving fork', 'Zwei Zinken. Neptun in der Ausbildung. // Two prongs. Neptune in training.'),
        f('teedose', 'teedose', 'Eine Teedose // A tea caddy', 'Darin ist Tee. Sehr dünner, sehr langer Tee. // There is tea in it. Very weak, very long tea.', 1, wem='lotte',
          dank=['Die war ein Geschenk von der blauen Tür! Und die blaue Tür sagt seit Jahren, sie sei nur geliehen gewesen. // That was a present from the blue door! And for years the blue door has been saying it was only a loan.', '# Sie riecht daran, überlegt und schreibt ein Schild: „Für alle. Bitte abwaschen.“ // She sniffs it, thinks and writes a label: “For everyone. Please wash up.”'],
          falsch=dict(tilo='Das ist Tee? Ich habe Gäste schon mit weniger verloren. // That is tea? I have lost customers over less.')),
        f('trichter', 'trichter', 'Ein Trichter // A funnel', 'Den ganzen Tag ging der Kanal durch ihn hindurch. Er hat nichts davon behalten. // All day long the canal went straight through it. It kept none of it.'),
        f('krummloeffel', 'loeffel', 'Ein krummer Löffel // A bent spoon', 'Jemand hat versucht, ihn mit Gedanken zu verbiegen, und vor Schreck losgelassen. // Someone tried to bend it with the power of thought and let go in alarm.'),
        f('schere', 'schere', 'Eine Blumenschere // Flower scissors', 'Sie schneidet noch. Als Erstes schneidet sie deine Angelleine an. // They still cut. The first thing they nick is your line.', 1, wem='elli',
          dank=['Meine Gute! Ich habe alles abgesucht. Den Stand, die Eimer, Pablo. // My good ones! I searched everything. The stall, the buckets, Pablo.', '> Warum Pablo? // Why Pablo?', 'Weil er so unschuldig geguckt hat. Er guckt immer so. Er kann nichts dafür. // Because he looked so innocent. He always looks like that. He cannot help it.'],
          falsch=dict(pablo='Endlich! Können Sie ihr bitte sagen, dass ich es nicht war? // At last! Could you please tell her it was not me?')),
        f('kanne', 'giesskanne', 'Eine Gießkanne // A watering can', 'Sie ist voll. Das ist da unten keine Leistung. // It is full. Down there that is no great achievement.', 2, wem='pablo',
          dank=['Die suche ich seit dem Sommer! Ich habe Elli erzählt, sie wäre in Reparatur. // I have been looking for that since the summer! I told Elli it was being repaired.', '> Was war denn kaputt? // What was wrong with it?', 'Ich. Ich war verliebt und habe das Geländer gegossen. // Me. I was in love and watered the railing.'],
          falsch=dict(elli='Nanu, die ist doch in Reparatur. // Goodness, I thought that was being repaired.')),
        f('harke', 'harke', 'Eine Harke // A rake', 'Sie liegt mit den Zinken nach oben. Sogar unter Wasser. // It was lying with its teeth up. Even under water.', 2),
        f('oeffner', 'oeffner', 'Ein Dosenöffner // A tin opener', 'Zwei Schritte weiter lag die Dose. Die beiden hätten nur miteinander reden müssen. // Two paces away lay the tin. If only the two of them had talked.', 1, wem='berta',
          dank=['Mein Öffner! Seit dem Hochwasser machen wir die Heringe mit gutem Zureden auf. // My opener! Since the flood we have been coaxing the herring tins open with kind words.', '# Der schwarze Kater kommt um die Ecke, als hätte jemand gerufen. // The black tomcat comes round the corner as if someone had called.'],
          falsch=dict(timo='Damit kann man bestimmt auch Tresore! // I bet that works on safes, too!')),
    ]),
    dict(id='werkstatt', name='Aus der Werkstatt // From the workshop', funde=[
        f('platte', 'eisenplatte', 'Eine kleine Eisenplatte // A small iron plate', 'Vier Schraubenlöcher, und in der Mitte eine Zahl: 23. // Four screw holes, and a number in the middle: 23.', 2, wem='wanda',
          dank=['Dreiundzwanzig. Das kann nicht sein. Es gibt zweiundzwanzig Laternen, ich kenne jede mit Vornamen. // Twenty-three. That cannot be. There are twenty-two lamps, and I know every one by its first name.', '# Sie dreht die Platte um, und dann noch einmal. // She turns the plate over, and then over again.',
                'Am Kanal ist es zwischen der zweiten und der dritten Bank immer dunkler als sonst. Ich dachte, das liegt am Wasser. // By the canal it is always darker between the second and third bench. I thought it was the water.', '> Da fehlt eine Laterne. // There is a lamp missing.',
                'Dann baue ich sie. Bringen Sie mir Schrott, alles, was der Magnet hergibt. Den Rest macht das Feuer. // Then I shall build it. Bring me scrap, anything the magnet gives up. The fire will do the rest.'],
          falsch=dict(gustl='Dreiundzwanzig? Fragen Sie Wanda. Bei Zahlen über zwanzig rufe ich immer Wanda. // Twenty-three? Ask Wanda. With numbers above twenty I always call Wanda.', emil='Hausnummer dreiundzwanzig gibt es in keiner Straße. Ich müsste es wissen. // There is no number twenty-three in any street. I should know.')),
        f('zahnrad', 'zahnrad', 'Ein Zahnrad // A cogwheel', 'Sechzehn Zähne, alle eigene. // Sixteen teeth, all its own.'),
        f('dreizehner', 'schraubenschluessel', 'Ein Dreizehnerschlüssel // A thirteen-millimetre spanner', 'Der Dreizehner fehlt in jedem Werkzeugkasten der Welt. Jetzt weißt du, wo er ist. // The thirteen is missing from every toolbox in the world. Now you know where it is.', 2, wem='oskar',
          dank=['Der ist aus Wagen dreizehn! Ohne den ging damals die Tür nicht mehr zu. Wir sind einen ganzen Winter mit Schal gefahren. // That is from tram thirteen! Without it the door would not close. We drove a whole winter wearing scarves.', '> Und die Fahrgäste? // And the passengers?', 'Die haben gewunken. Bei geschlossener Tür winkt ja keiner. // They waved. Nobody waves through a closed door.'],
          falsch=dict(wanda='Schöner Schlüssel. Meiner ist es nicht, meiner fehlt auch. // Nice spanner. It is not mine. Mine is missing, too.')),
        f('kurbel', 'kurbel', 'Eine Kurbel // A crank', 'Du drehst daran. Irgendwo in der Stadt geht eine Markise auf. Zufall. // You turn it. Somewhere in town an awning opens. Coincidence.'),
        f('gewicht', 'gewicht', 'Ein Gewicht // A weight', 'Fünf Kilo. Die Leine hat gestöhnt. Du auch. // Five kilos. The line groaned. So did you.', 3, wem='henk',
          dank=['Das gehört auf meine Presse. Seit es weg ist, setzt sich der Lehrling aus dem Buchladen auf die frisch geleimten Bücher. // That belongs on my press. Since it went missing, the apprentice from the bookshop has been sitting on the freshly glued books.', '> Den ganzen Tag? // All day?', 'Er liest dabei. Ich muss ihm jetzt schonend beibringen, dass er ersetzt wurde. // He reads while he does it. Now I have to break it to him gently that he has been replaced.'],
          falsch=dict(jonas='Bitte zeigen Sie das nicht Meister Henk. Ich sitze dort sehr gern. // Please do not show that to Master Henk. I like sitting there.')),
        f('karabiner', 'karabiner', 'Ein Karabinerhaken // A snap hook', 'Er schnappt zu, sobald man ihn berührt. Er hat lange allein gelebt. // It snaps as soon as you touch it. It has lived alone for a long time.'),
        f('spaten', 'spaten', 'Ein Spaten // A spade', 'Jemand hat im Kanal gegraben. Es war eine kurze, sehr nasse Idee. // Someone went digging in the canal. It was a short and very wet idea.', 2),
        f('lasthaken', 'lasthaken', 'Ein Haken, groß wie eine Hand // A hook the size of a hand', 'Damit hat man früher Klaviere in den dritten Stock gehoben. Das Klavier hast du noch nicht gefunden. // They used these to hoist pianos up to the third floor. You have not found the piano yet.', 3),
        f('hammer', 'silberhammer', 'Ein silberner Hammer // A silver hammer', 'Zu schön zum Hämmern. Wer so etwas besitzt, bittet den Nagel. // Too beautiful for hammering. Whoever owned this asked the nail politely.', 2),
        f('schloss', 'zahlenschloss', 'Ein Zahlenschloss // A combination lock', 'Es steht auf viermal null. Da hat sich jemand nicht viel Mühe gegeben. Es geht trotzdem nicht auf. // It is set to four zeros. Someone did not go to much trouble. It will not open all the same.'),
    ]),
    dict(id='buehne', name='Von Bühnen und Festen // From stages and parties', funde=[
        f('krone', 'krone', 'Eine Krone aus Blech // A tin crown', 'Innen steht „Kopfweite 12“. Ein sehr kleiner König. // Inside it says “Head size 12”. A very small king.', 1, 0.8, wem='viktor',
          dank=['Die Krone! Der König trägt seit zwei Jahren einen Topfuntersetzer und redet sich ein, das sei jetzt Mode. // The crown! For two years the king has been wearing a trivet and telling himself it is the fashion.', '# Aus dem Koffer kommt ein König, bekommt seine Krone und verbeugt sich vor dir. Dann haut ihn der Kasper. // A king comes out of the suitcase, gets his crown and bows to you. Then Punch whacks him.'],
          falsch=dict(tilo='Danke, wir haben schon eine. Sie hängt über der Tür. // Thank you, we already have one. It hangs above the door.')),
        f('dolch', 'theaterdolch', 'Ein Dolch aus dem Theater // A stage dagger', 'Die Klinge rutscht in den Griff, sobald es ernst wird. Der höflichste Dolch der Stadt. // The blade slides into the handle whenever things get serious. The politest dagger in town.'),
        f('pokal', 'pokal', 'Ein Pokal // A trophy', '„Dritter Platz“ steht darauf. Wofür, steht nicht da. Er lag sehr weit draußen, also vermutlich Weitwurf. // “Third place”, it says. It does not say what for. It was lying a long way out, so presumably throwing.', 2),
        f('spieluhr', 'spieluhr', 'Eine Spieluhr // A music box', 'Sie spielt noch. Drei Töne, dann kommt Wasser. // It still plays. Three notes, then water.', 2, wem='rosa',
          dank=['Nein. Das gibt es nicht. // No. It cannot be.', '# Sie dreht den Schlüssel. Drei Töne, ein Schluck Wasser, dann läuft der ganze Walzer. // She turns the key. Three notes, a gulp of water, and then the whole waltz plays.', 'Danach habe ich tanzen gelernt. Mit einem Küchenstuhl. Er war der beste Partner, den ich je hatte, er ist mir nie auf die Füße getreten. // I learned to dance to that. With a kitchen chair. It was the best partner I ever had, it never once trod on my toes.'],
          falsch=dict(ilja='Ein bisschen feucht im Bass. Aber sie gehört jemandem, der auf drei zählt. // A little damp in the bass. But it belongs to someone who counts in threes.')),
        f('tresenglocke', 'glocke', 'Eine kleine Glocke // A small bell', 'Du klingelst. Zwei Enten kommen und möchten bedient werden. // You ring it. Two ducks turn up and wish to be served.', 1, 0.8, wem='kolb',
          dank=['Die vom Tresen. Verloren gemeldet von mir, bei mir, vor vier Jahren. // The one from the counter. Reported lost by me, to me, four years ago.', '> Und wie haben sich die Leute seitdem gemeldet? // And how have people been calling you since then?', 'Gar nicht. Sie haben gehustet. Ich dachte die ganze Zeit, es geht etwas um. // They have not. They coughed. All this time I thought something was going around.'],
          falsch=dict(gustl='Die kenne ich vom Hören. Fundbüro, Tresen, links. // I know the sound of that. Lost property, counter, on the left.')),
        f('stimmgabel', 'stimmgabel', 'Eine Stimmgabel // A tuning fork', 'Du schlägst sie an und hältst sie ins Wasser. Der Kanal ist etwas zu tief. // You strike it and hold it to the water. The canal is a little flat.', 1, wem='ilja',
          dank=['Sie haben mein A gefunden! Ich spiele seit Monaten nach der Straßenbahn. // You have found my A! For months I have been tuning to the tram.', '# Er schlägt sie an und lauscht. Drüben auf der Mauer dreht die Katze ein Ohr. // He strikes it and listens. Over on the wall the cat turns one ear.', 'Sehen Sie. Die hört es auch. // You see. She can hear it, too.'],
          falsch=dict(rosa='Zum Tanzen braucht man keinen einzelnen Ton. Man braucht den nächsten. // For dancing you do not need one note. You need the next one.')),
        f('mikrofon', 'mikrofon', 'Ein Mikrofon // A microphone', 'Du sagst „Eins, zwei“. Am anderen Ufer antwortet ein Frosch. // You say “One, two”. On the far bank a frog answers.'),
        f('leuchter', 'leuchter', 'Ein Kerzenleuchter // A candlestick', 'Drei Arme, und mit keinem hat er sich festgehalten. // Three arms, and it did not hold on with any of them.', 2),
        f('puder', 'puderdose', 'Eine Puderdose // A powder compact', 'Im Deckel ist ein Spiegel. Zum ersten Mal siehst du, wie du beim Angeln aussiehst. // There is a mirror in the lid. For the first time you see what you look like when fishing.'),
        f('nadel', 'krawattennadel', 'Eine Krawattennadel // A tie pin', 'Ein winziger silberner Dackel. Er schaut, als wäre das Wasser unter seiner Würde gewesen. // A tiny silver dachshund. It looks as if the water had been beneath its dignity.', 1, 1.5, wem='wieland',
          dank=['Canis minimus! Die haben mir meine Schüler zum Abschied geschenkt. Achtundzwanzig Unterschriften und ein Dackel. // Canis minimus! My pupils gave me that when I retired. Twenty-eight signatures and one dachshund.', '> Und dann ist sie Ihnen hineingefallen? // And then you dropped it in?', 'Mir nicht. Baron hat sich im Wasser gesehen und den Kopf geschüttelt. Ich habe ihn dabei auf dem Arm gehabt. // I did not. Baron saw his reflection and shook his head. I was holding him at the time.'],
          falsch=dict(mila='Oh, ein Hund! Der ist ja noch kleiner als Baron! // Oh, a dog! It is even smaller than Baron!')),
    ]),
    dict(id='taschen', name='Aus fremden Taschen // From other people’s pockets', funde=[
        f('ring', 'silberring', 'Ein Ring // A ring', 'Innen steht: „Für immer. Oder bis Mittwoch.“ // Inside it says: “For ever. Or until Wednesday.”', 1, 1.3),
        f('taschenuhr', 'uhr', 'Eine Taschenuhr // A pocket watch', 'Sie ist um zehn nach vier stehen geblieben. Sie sieht erleichtert aus. // It stopped at ten past four. It looks relieved.', 1, wem='anton',
          dank=['Ah. Die habe ich nicht verloren, junger Mensch. Die habe ich geworfen. // Ah. I did not lose that, my young friend. I threw it.', '> Warum denn das? // Why would you do that?', 'Sie ging immer vor. Ich war überall zu früh und musste mit allen reden. Und so habe ich in dieser Stadt sämtliche Leute kennengelernt. // It was always fast. I was early everywhere and had to talk to everybody. That is how I came to know every soul in this town.', '# Er zieht sie auf. Sie geht vor. Er lächelt und steckt sie ein. // He winds it up. It is fast. He smiles and puts it in his pocket.'],
          falsch=dict(nora='Die Uhr kenne ich von Fotos. Auf allen ist es schon später. // I know that watch from photographs. In all of them it is already later.')),
        f('bund', 'schluesselbund', 'Ein Schlüsselbund // A bunch of keys', 'Elf Schlüssel. Du probierst sie an der nächsten Tür. Keiner passt, aber der elfte sieht aus, als wüsste er, wohin er gehört. // Eleven keys. You try them on the nearest door. None of them fits, but the eleventh looks as if it knew where it belonged.'),
        f('muenze', 'muenze', 'Eine Münze // A coin', 'Jemand hat sich etwas gewünscht und dabei das falsche Gewässer erwischt. // Someone made a wish and picked the wrong body of water.', 1, 1.3),
        f('armbanduhr', 'armbanduhr', 'Eine Armbanduhr // A wristwatch', 'Wasserdicht bis fünfzig Meter. Der Kanal hat zwei. Sie ist aus Prinzip stehen geblieben. // Waterproof to fifty metres. The canal has two. It stopped on principle.'),
        f('fingerhut', 'fingerhut', 'Ein Fingerhut // A thimble', 'Ein Helm für einen Finger, der viel erlebt hat. // A helmet for a finger that has seen a lot.', 1, 1.2),
        f('kamm', 'kamm', 'Ein Kamm aus Blech // A tin comb', 'Drei Zinken fehlen. Die Haare dazu vermutlich auch. // Three teeth are missing. So, presumably, is the hair.'),
        f('blechmarke', 'anhaenger', 'Ein Blechschild an einer Öse // A tin tag on a ring', '„Finderlohn: ein Lied“ steht darauf, und darunter eine Telefonnummer mit vier Ziffern. Du summst schon einmal. // “Reward: one song”, it says, and below it a telephone number with four digits. You start humming, just in case.'),
        f('nassfilm', 'filmdose', 'Eine Filmdose // A film can', 'Darin steckt ein Film. Darauf ist nur Wasser. Es ist aber sehr gut getroffen. // There is a film in it. It shows nothing but water. It is a very good likeness, though.', 1, wem='konrad',
          dank=['Die ist mir vor dreißig Jahren aus der Manteltasche gerutscht. Der Fall war danach übrigens gelöst. // That slipped out of my coat pocket thirty years ago. The case was solved after that, by the way.', '> Ohne Beweisbild? // Without the evidence?', 'Der Täter hat mir beim Suchen geholfen. Nach zwei Stunden im kalten Wasser hat er alles gestanden. // The culprit helped me look for it. After two hours in the cold water he confessed to everything.'],
          falsch=dict(marlies='Fragen Sie Konrad. Wenn irgendwo ein nasser Film liegt, ist Konrad nicht weit. // Ask Konrad. Wherever there is a wet film, Konrad is not far away.')),
        f('koffergriff', 'koffergriff', 'Ein Koffergriff // A suitcase handle', 'Den Rest vom Koffer hat jemand weitergetragen. Vermutlich im Arm. // Someone carried on with the rest of the suitcase. Presumably in their arms.'),
    ]),
    dict(id='raetsel', name='Kann niemand erklären // Nobody can explain it', funde=[
        f('daumen', 'messingdaumen', 'Ein Daumen aus Messing // A brass thumb', 'Nur der Daumen. Er zeigt nach oben, egal, wie du ihn hinlegst. // Only the thumb. It points up, whichever way you put it down.', 1, 1.2),
        f('telefon', 'telefon', 'Ein Telefon // A telephone', 'Du gehst ran. Man weiß ja nie. Es rauscht wie eine Muschel. // You answer it. You never know. It sounds like a seashell.', 3, 0.8, wem='marlies',
          dank=['Ach du liebe Zeit. Das alte Telefon der Detektei. // Good heavens. The agency’s old telephone.', '> Wie kommt das in den Kanal? // How did it get into the canal?', 'Ich habe es hineingeworfen. Es hat jeden Abend geklingelt, wenn der Kakao fertig war. // I threw it in. It rang every evening, just when the cocoa was ready.', '# Sie stellt es in den Schrank, ganz nach hinten, und legt vorsichtshalber eine Decke darüber. // She puts it in the cupboard, right at the back, and lays a blanket over it to be on the safe side.'],
          falsch=dict(konrad='Das Telefon! Marlies hat behauptet, es sei gestohlen worden. Ich habe drei Wochen ermittelt. // The telephone! Marlies claimed it had been stolen. I investigated for three weeks.')),
        f('schild', 'ladenschild', 'Ein Ladenschild // A shop sign', '„Bin gleich zurück.“ Es ist bewachsen. // “Back in a minute.” It is covered in weed.', 2, 0.9),
        f('lampe', 'grubenlampe', 'Eine Grubenlampe // A miner’s lamp', 'Weit und breit gibt es kein Bergwerk. Vielleicht hat jemand sehr gründlich seinen Keller aufgeräumt. // There is no mine for miles around. Perhaps someone was very thorough about clearing out the cellar.', 2),
        f('ritterhand', 'panzerhandschuh', 'Ein eiserner Handschuh // An iron glove', 'Nur der linke. Irgendwo reitet ein Ritter mit einer kalten Hand. // Only the left one. Somewhere a knight is riding about with one cold hand.', 2),
        f('zwerg', 'gartenzwerg', 'Ein Gartenzwerg mit Angel // A garden gnome with a rod', 'Die Angel ist aus Eisen, und daran hängt ein Gummifisch. Er hat mehr gefangen als der ganze Verein. // The rod is made of iron, and there is a rubber fish on it. He has caught more than the whole club.', 2),
        f('thermometer', 'thermometer', 'Ein Thermometer // A thermometer', 'Vier Grad. Es zeigt sie an, als wollte es sich beschweren. // Four degrees. It shows them as if it were making a complaint.'),
        f('klinke', 'klinke', 'Eine Türklinke // A door handle', 'Du drückst sie herunter. Der Wind hört auf. Du lässt los, und er weht wieder. // You press it down. The wind stops. You let go, and it blows again.'),
        f('helm', 'grubenhelm', 'Ein Helm mit Beule // A helmet with a dent', 'Die Beule ist innen. Darüber denkst du lieber nicht nach. // The dent is on the inside. You would rather not think about it.', 2),
        f('schachbauer', 'schachfigur', 'Ein Bauer aus Eisen // An iron pawn', 'Zwei Felder vor, noch eins, noch eins, und dann war das Brett zu Ende. // Two squares forward, one more, one more, and then it ran out of board.', 1, 1.2, wem='martha',
          dank=['Der ist aus unserem Reisespiel. Ich habe ihn neunzehnmal geopfert, und beim zwanzigsten Mal ist er gesprungen. // That is from our travelling set. I sacrificed him nineteen times, and the twentieth time he jumped.', '# Sie stellt ihn auf ihre flache Hand und sieht ihn streng an. // She stands him on the palm of her hand and gives him a stern look.', 'Willkommen zurück. Es ist dein Zug. // Welcome back. It is your move.'],
          falsch=dict(oskar='Meiner ist es nicht, ich verliere immer nur ganze Partien. // It is not mine. I only ever lose whole games.', timo='Der ist ja schwer! Mit dem würde ich auch gewinnen. // He is heavy! I could win with him, too.')),
    ]),
]

# Was sonst noch am Magneten hängt: (Zeichnung, Gewicht für die Leine, Stücke Schrott, Texte)
SCHROTT = [
    ('nagel', 1, 1, ['Ein krummer Nagel. Er hat sich Mühe gegeben. // A bent nail. It did its best.', 'Ein Nagel. Gerade! Du hebst ihn trotzdem auf. // A nail. A straight one! You keep it all the same.']),
    ('schraube', 1, 1, ['Eine Schraube. Locker war sie jedenfalls. // A screw. A loose one, at any rate.', 'Eine Schraube, links herum. Sie wollte immer schon anders sein. // A screw with a left-hand thread. It always wanted to be different.']),
    ('blechdose', 1, 1, ['Eine Blechdose. Leer, bis auf den, der darin wohnt. Du setzt ihn vorsichtig zurück. // A tin. Empty, except for whoever lives in it. You carefully put them back.', 'Eine Blechdose ohne Deckel. Der Inhalt ist geflohen. // A tin without a lid. The contents have escaped.']),
    ('draht', 1, 1, ['Ein Stück Draht. Es hat die Form von einem Fragezeichen. // A piece of wire. It is shaped like a question mark.', 'Draht. Viel Draht. Noch mehr Draht. // Wire. A lot of wire. Even more wire.']),
    ('buegel', 1, 1, ['Ein Kleiderbügel. Das Wasser hatte wieder nichts anzuziehen. // A coat hanger. Once again the water had nothing to wear.']),
    ('schlossblech', 1, 1, ['Ein Schlossblech. Die Tür dazu ist weitergezogen. // A lock plate. Its door has moved on.']),
    ('beschlag', 1, 1, ['Ein Beschlag von einer Kiste. Er hat die Kiste überlebt und redet nicht darüber. // A fitting from a crate. It outlived the crate and will not talk about it.']),
    ('eimer', 2, 2, ['Ein Eimer ohne Boden. Hier unten war er endlich einmal voll. // A bucket with no bottom. Down here it was full for once.', 'Ein Eimer mit einem Loch. Aus dem Loch schaut dich etwas an und schwimmt weg. // A bucket with a hole. Something looks at you through the hole and swims away.']),
    ('stecker', 1, 1, ['Ein Stecker. Gut, dass er hier nichts gefunden hat, wo er hineinpasst. // A plug. Just as well it found nothing down here to fit into.']),
    ('batterie', 1, 1, ['Eine alte Batterie. Die Enten schauen, als wollten sie Danke sagen. // An old battery. The ducks look as if they wanted to say thank you.']),
    ('kette', 1, 1, ['Eine Kette. Am anderen Ende hängt noch mehr Kette. // A chain. On the other end there is more chain.']),
    ('gluehbirne', 1, 1, ['Eine Glühbirne. Du hattest auf eine Idee gehofft. // A light bulb. You had been hoping for an idea.']),
]

# Aus dem Schrott schmiedet Wanda die dreiundzwanzigste Laterne: ab so vielen Stücken, und was man dann dort sieht.
LATERNE = [
    dict(ab=0, text='Ein Kreidekreis auf dem Pflaster. Daneben steht: „Hier kommt sie hin. W.“ // A chalk circle on the cobbles. Next to it: “This is where it goes. W.”'),
    dict(ab=10, text='Zwei lange Beine aus Rohr und Draht, sonst nichts. Der Reiher vom Kanal steht daneben und vergleicht. // Two long legs made of pipe and wire, nothing else. The heron from the canal stands beside them and compares.'),
    dict(ab=22, text='Jetzt hat sie einen Bauch, aus zwei Eimern und einer Teekanne. Kein Zweifel: Das wird ein Vogel. // Now it has a belly made of two buckets and a teapot. No doubt about it: it is going to be a bird.'),
    dict(ab=36, text='Flügel aus Topfdeckeln und Schlossblechen. Wenn der Wind weht, klappern sie leise. Nur der Kopf fehlt noch. // Wings made of lids and lock plates. When the wind blows, they rattle softly. Only the head is still missing.'),
    dict(ab=50, text='Ein Reiher aus lauter verlorenen Sachen. Im Schnabel hält er eine Laterne, und an seinem Fuß sitzt eine Platte mit vier Schrauben: 23. // A heron made of nothing but lost things. In its beak it holds a lamp, and on its foot is a plate with four screws: 23.'),
]

VEREIN = [
    dict(ab=1, text='Sehr geehrtes neues Mitglied! Uns ist zu Ohren gekommen, dass Sie etwas gefangen haben. Das kann jedem einmal passieren. Machen Sie sich keine Vorwürfe. // Dear new member! It has come to our attention that you have caught something. It can happen to anyone. Please do not blame yourself.'),
    dict(ab=8, text='Acht Stück! Im Verein wird geredet. Der Reiher hat sich beschwert. Er steht seit Jahren am Ufer, und so etwas hat er noch nicht erlebt. // Eight items! There is talk in the club. The heron has complained. He has been standing on the bank for years, and he has never seen anything like it.'),
    dict(ab=16, text='Der Vorstand hat über Ihren Ausschluss abgestimmt. Einer war dafür, einer dagegen, der Reiher hat sich enthalten. Sie dürfen bleiben. // The committee has voted on your expulsion. One in favour, one against, the heron abstained. You may stay.'),
    dict(ab=25, text='Hiermit ernennen wir Sie zum zweiten Vorsitzenden. Wir hoffen, dass Sie vor lauter Sitzungen nicht mehr zum Angeln kommen. // We hereby appoint you vice chairman. We hope that with all the meetings you will no longer have time to fish.'),
    dict(ab=36, text='Unser Wanderpokal für den kleinsten Fang geht dieses Jahr an niemanden. Sie wissen, warum. // This year our challenge cup for the smallest catch goes to nobody. You know why.'),
    dict(ab=50, text='Der Kanal ist leer. So viel Nichts war noch nie darin, und das verdankt der Verein Ihnen. Eine Bitte noch: An der dritten Bank liegt etwas Eisernes, an dem unsere Haken seit Jahren hängen bleiben. // The canal is empty. There has never been so much nothing in it, and the club owes that to you. One more request: by the third bench lies something made of iron on which our hooks have been snagging for years.'),
]

KASSETTE = dict(
    was='schatulle', name='Eine eiserne Kassette // An iron box', schwer=3, gross=1.1,
    text='Sie ist verschlossen. Du holst den Schlüsselbund aus der Tasche. Zehn passen nicht. Der elfte hat auf diesen Augenblick gewartet. // It is locked. You take the bunch of keys out of your pocket. Ten do not fit. The eleventh has been waiting for this moment.',
    blatt=[
        'Gründung des Angelvereins. Anwesend: vier Leute und ein Reiher. // Founding of the fishing club. Present: four people and a heron.',
        'Regel eins: Wir fangen nichts. Wer etwas fängt, geht nach Hause, und wir wollen noch ein bisschen bleiben. // Rule one: we catch nothing. Whoever catches something goes home, and we want to stay a little longer.',
        'Regel zwei: Wer doch etwas fängt, bringt es dem, dem es fehlt. // Rule two: whoever does catch something takes it to the person who is missing it.',
        'Regel drei: Es ist immer noch Platz auf der Bank. // Rule three: there is always room on the bench.',
    ],
    ende='Unten im Kasten liegt ein gefalteter Hut mit elf Angelhaken und keinem einzigen Köder. Er passt dir. // At the bottom of the box lies a folded hat with eleven fish hooks and not a single piece of bait. It fits you.',
    # Das Blatt gehört Tilo, dem Vorstand.
    fund=f('protokoll', 'papiere', 'Das Gründungsblatt // The founding sheet', 'Vier Unterschriften und der Abdruck von einem großen Vogelfuß. // Four signatures and the print of a large bird’s foot.', wem='tilo',
           dank=['# Er liest das Blatt zweimal. Beim zweiten Mal setzt er sich hin. // He reads the sheet twice. The second time he sits down.', 'Wer etwas fängt, geht nach Hause. Darum also. // Whoever catches something goes home. So that is why.',
                 '> Haben Sie das nicht gewusst? // Did you not know?', 'Ich habe den Verein von einem alten Mann mit Besen übernommen. Er hat gesagt: Es ist ganz einfach, Tilo, du musst nur sitzen bleiben. // I took the club over from an old man with a broom. He said: it is quite simple, Tilo, you just have to stay sitting.',
                 '# Er rückt ein Stück zur Seite. // He moves over a little.', 'Montags, ab zehn. Ich bringe Kakao mit. Sie bringen bitte nichts mit. // Mondays, from ten. I will bring cocoa. You, please, bring nothing.'],
           falsch=dict(gustl='Den mit dem Besen kenne ich! Das ist der, der vor mir gefegt hat. Zeigen Sie das Tilo. // I know the one with the broom! He is the man who swept before me. Show it to Tilo.')),
)

KLEID = dict(id='angler', name='Hut mit elf Haken // Hat with eleven hooks', text='Und eine Jacke, die nach Kanal riecht. Damit bist du offiziell ein Mitglied, das nichts fängt. // And a jacket that smells of canal. It makes you officially a member who catches nothing.',
             look=dict(coat='#6a7350', skin='#e8c2a4', hair='#4a3524', hat='cloche', build='normal', outfit='suit', gender='m', clothing='Olivgrüne Anglerjacke', headColor='#7d7a55'))

KANAL = dict(
    schild='Am Geländer hängt eine Leine mit einem Magneten. Auf dem Zettel daran steht: „Angelverein Altstadt. Wir fangen nichts. Mitglieder willkommen.“ // A line with a magnet hangs from the railing. The note on it says: “Old Town Fishing Club. We catch nothing. Members welcome.”',
    wieder='Die Leine hängt am Geländer. Unten im Wasser blinkt etwas. // The line is hanging from the railing. Down in the water something glints.',
    leer='Hier hast du eben schon alles herausgeholt. Das Wasser muss sich erst wieder beruhigen. Vielleicht an einer anderen Bank, oder später. // You have just pulled everything out here. The water needs to settle first. Perhaps by another bench, or later.',
    fertig='Das Wasser ist leer und sehr zufrieden. Du lässt den Magneten trotzdem hinunter. Nur so. // The water is empty and very content. You let the magnet down all the same. Just because.',
    sammlungen=SAMMLUNGEN, schrott=[dict(was=w, schwer=s, stueck=n, texte=t) for w, s, n, t in SCHROTT], laterne=LATERNE, verein=VEREIN, kassette=KASSETTE, kleid=KLEID,
    # Drei Stellen am Geländer; der Reiher aus Schrott steht zwischen der zweiten und der dritten Bank.
    stellen=[[10.4, 33.5], [16.6, 33.5], [27.6, 33.5]], reiher=[24.6, 33.2],
)
