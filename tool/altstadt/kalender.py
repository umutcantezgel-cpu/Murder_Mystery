"""Vierzehn Tage in der Altstadt, danach beginnt es von vorn."""
GEGENDEN = {
    'faerbergasse': 'Färbergasse',
    'domgasse': 'Domgasse',
    'katzengasse': 'Katzengasse',
    'markt': 'Markt // Market square',
    'lindenallee': 'Lindenallee',
    'park': 'Stadtpark // Town park',
    'kai': 'Am Kanal // Canal side',
    'buchgasse': 'Buchgasse',
    'buchladen': 'Buchladen // Bookshop',
    'cafe': 'Café // Café',
}

NAMEN = dict(mo='Montag // Monday', di='Dienstag // Tuesday', mi='Mittwoch // Wednesday', do='Donnerstag // Thursday', fr='Freitag // Friday', sa='Samstag // Saturday', so='Sonntag // Sunday')


def tag(t, wetter, satz):
    w = wetter.split()
    return dict(tag=t, name=NAMEN[t], wetter=w if len(w) == 3 else w * 3, satz=satz)


KALENDER = [
    tag('mo', 'clear', 'Montag. Der Markt riecht nach nassem Holz und frischem Brot, und jeder tut, als hätte er gut geschlafen. // Monday. The market smells of wet wood and fresh bread, and everyone pretends to have slept well.'),
    tag('di', 'fog clear clear', 'Nebel liegt in den Gassen. In der Domgasse klappert ein Briefkasten. Dienstags klappert er immer. // Fog lies in the lanes. In Domgasse a letterbox rattles. On Tuesdays it always does.'),
    tag('mi', 'clear', 'Mittwoch. Aus dem Park hört man jemanden bis drei zählen, immer wieder. // Wednesday. From the park you can hear someone counting to three, over and over.'),
    tag('do', 'rain rain clear', 'Es regnet, und zwar so, als hätte der Regen einen Vertrag. Jemand in Gelb geht zufrieden durch die Pfützen. // It is raining as if the rain had a contract. Someone in yellow walks happily through the puddles.'),
    tag('fr', 'clear', 'Freitag. In der Domgasse steht vor drei Türen eine Rose. // Friday. In Domgasse there is a rose outside three of the doors.'),
    tag('sa', 'clear', 'Samstag. Der Markt ist voll, das Café auch, und am Kanal sitzt, wer weder das eine noch das andere mag. // Saturday. The market is full, so is the café, and by the canal sit those who like neither.'),
    tag('so', 'fog clear clear', 'Sonntag. Der Kiosk hat zu, die Glocken haben Dienst. // Sunday. The kiosk is closed, the bells are on duty.'),
    tag('mo', 'rain clear clear', 'Montag, und es nieselt. Gustl sagt, das spart ihm den halben Markt. // Monday, and it is drizzling. Gustl says that saves him half the market.'),
    tag('di', 'clear', 'Ein klarer, kalter Dienstag. Man sieht den Leuten beim Reden zu, auch wenn man sie nicht hört. // A clear, cold Tuesday. You can watch people talking even when you cannot hear them.'),
    tag('mi', 'fog fog clear', 'Der Nebel ist zurück und hat die Dächer mitgenommen. Unten geht alles weiter. // The fog is back and has taken the roofs with it. Down below, life goes on.'),
    tag('do', 'clear', 'Donnerstag. Um vier kommt ein Zug, und an der Haltestelle rückt jemand seinen Schal gerade. // Thursday. A train comes in at four, and at the tram stop someone straightens their scarf.'),
    tag('fr', 'snow', 'In der Nacht hat es geschneit. Die Stadt spricht leiser, nur die Kinder nicht. // It snowed in the night. The town speaks more softly, except for the children.'),
    tag('sa', 'snow clear clear', 'Schnee auf den Ständen, Schnee auf den Hüten. Wanda streut, und die Tauben gehen zu Fuß. // Snow on the stalls, snow on the hats. Wanda is gritting, and the pigeons go on foot.'),
    tag('so', 'snow snow clear', 'Sonntag im Schnee. Auf dem Markt steht seit heute früh jemand mit einer Möhre im Gesicht. // Sunday in the snow. Since early this morning someone has been standing in the market with a carrot in his face.'),
]

PASSANTEN = [
    'Schönes Licht heute. Man sollte es aufheben. // Lovely light today. One ought to keep some.',
    'Wenn Sie zum Kiosk wollen: Sie hat noch genau zwei Brezeln. Jetzt noch eine. // If you are going to the kiosk: she has exactly two pretzels left. One, now.',
    'Ich bin nicht zu spät. Der Tag ist zu früh. // I am not late. The day is early.',
    'Haben Sie die Katze gesehen? Nein, ich suche sie nicht. Ich wollte es nur jemandem erzählen. // Have you seen the cat? No, I am not looking for her. I only wanted to tell someone.',
    'Früher war hier alles besser, sagt mein Vater. Der ist aber erst letztes Jahr hergezogen. // Everything used to be better here, says my father. But he only moved here last year.',
    'Pst. Ich habe eine Überraschung in der Tasche. Es ist ein Kohlkopf, aber sie weiß es noch nicht. // Shh. I have a surprise in my bag. It is a cabbage, but she does not know yet.',
    'Man geht einmal um den Brunnen und trifft vier Leute. Man geht zweimal herum und trifft sie wieder. // Walk around the fountain once and you meet four people. Walk around twice and you meet them again.',
    'Sind Sie von der Zeitung? Schade. Ich hätte etwas zu sagen. Nicht viel, aber gut. // Are you from the newspaper? Pity. I would have something to say. Not much, but good.',
    'Der Mann mit dem Besen hat mich gegrüßt. Jetzt muss ich den ganzen Weg nett sein. // The man with the broom said hello to me. Now I have to be nice all the way home.',
    'Wissen Sie, wie spät es ist? Ich frage nur, weil meine Uhr recht hat und es mir keiner glaubt. // Do you know what time it is? I only ask because my watch is right and nobody believes me.',
    'Ich laufe extra durch die Katzengasse. Da müssen einen die Leute grüßen, es ist zu schmal für etwas anderes. // I take Katzengasse on purpose. People have to say hello there, it is too narrow for anything else.',
    'Entschuldigung, ich rede mit mir selbst. Wir waren gerade beim Wichtigen. // Excuse me, I am talking to myself. We had just got to the important part.',
    'Am Kanal sitzt einer und angelt, seit ich hier wohne. Gefangen hat er noch nie etwas. Er sagt, das ist nicht der Punkt. // There is a man by the canal who has been fishing for as long as I have lived here. He has never caught anything. He says that is not the point.',
    'Meine Tochter hat gesagt, ich soll an die frische Luft. Da bin ich nun. Was macht man hier? // My daughter told me to get some fresh air. So here I am. What does one do here?',
    'Drei Knöpfe habe ich diese Woche verloren. Irgendwo in dieser Stadt entsteht ein neuer Mantel. // I have lost three buttons this week. Somewhere in this town a new coat is being made.',
    'Gehen Sie ruhig vor. Ich gehe nur langsam, damit es länger dauert. // Do go ahead. I only walk slowly so that it lasts longer.',
]
