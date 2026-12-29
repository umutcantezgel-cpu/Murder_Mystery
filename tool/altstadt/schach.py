"""Schach in der Altstadt: wer mitspielt, wie er spielt und was er dabei sagt.

Wird mit `bauen.py` nach `content/altstadt/schach.json` geschrieben (Englisch: `en/schach.json`).

`stufe` 1 bis 5 steht für die Spielweise in `lib/altstadt/schachspiel.dart`. Eine Geschichte erzählt
jeder nach einer Partie, die zu Ende gespielt wurde, gleich wie sie ausging.
"""

SCHACH = {
    'gegner': [
        dict(
            id='timo', stufe=1, art='Lernt es gerade, erklärt es aber gern // Is still learning, but loves to explain',
            start=[
                'Ich habe das Brett von Opa. Zwei Bauern fehlen, da nehmen wir Knöpfe. Nein, doch nicht, sie waren im Schuh. // I have Grandpa’s board. Two pawns are missing, so we will use buttons. No, wait, they were in my shoe.',
                'Ich kann schon alles. Außer verlieren, das übe ich noch. // I can do everything already. Except losing, I am still practising that.',
                'Heute gewinne ich. Mila hat es geträumt. // Today I am going to win. Mila dreamed it.',
            ],
            denkt=['Moment. Ich rechne. Vier. // Wait. I am calculating. Four.', 'Nicht gucken, wo ich hingucke! // Do not look where I am looking!', '# Er legt den Kopf so schief, dass die Mütze herunterfällt. Er hat gar keine Mütze auf. // He tilts his head so far that his cap falls off. He is not wearing a cap.'],
            schlaegt=['Happs! // Gotcha!', 'Der war aber auch im Weg. // Well, it was in the way.', 'Den setze ich zu den anderen, dann ist er nicht allein. // I will put it with the others so it is not lonely.'],
            verliert=['Ach Menno. // Oh, bother.', 'Der wollte sowieso nach Hause. // It wanted to go home anyway.', 'Das war mit Absicht. Glaube ich. // That was on purpose. I think.'],
            dameweg=['Die Dame! Na gut. Sie muss jetzt aufs Klo. // The queen! Oh well. She needs the loo now.'],
            schach=['Schach! Darf ich das laut rufen? SCHACH! // Check! Am I allowed to shout it? CHECK!', 'Ihr König hat ein Problem. Ich bin das Problem. // Your king has a problem. I am the problem.'],
            imschach=['Oh. Mein König muss kurz weg. // Oh. My king has to pop out.', 'Rennen, König, rennen! // Run, king, run!'],
            zurueck=['Machen Sie ruhig zurück. Ich mache das auch immer, wenn keiner guckt. // Go on, take it back. I always do that when nobody is looking.'],
            rat=['Soll ich Ihnen helfen? Aber nur, wenn ich trotzdem gewinne. // Shall I help you? But only if I still win.', 'Den da! Den würde ich nehmen. // That one! I would use that one.'],
            gewonnen=['Schachmatt. Das heißt, wir spielen noch mal. // Checkmate. That means we play again.', 'Sie haben gewonnen, aber ich hatte die schöneren Züge. // You won, but I had the nicer moves.'],
            verloren=['Gewonnen! Ich habe einen Detektiv besiegt! Das glaubt mir wieder keiner. // I won! I beat a detective! Nobody is going to believe me again.', '# Er rennt einmal um den Brunnen und kommt außer Atem zurück. // He runs once round the fountain and comes back out of breath.'],
            remis=['Unentschieden? Dann haben wir beide gewonnen. So geht das bei mir. // A draw? Then we both won. That is how it works with me.'],
            aufgegeben=['Aufgeben gilt nicht als Verlieren. Es gilt als Abendessen. // Giving up does not count as losing. It counts as dinner time.'],
            geschichten=[
                ['Opa hat gesagt, beim Schach muss man immer drei Züge vorausdenken. Ich denke immer an drei Züge. An die Eins, die Zwei und die Vier. // Grandpa said in chess you always have to think three moves ahead. But I think of trams. Of the One, the Two and the Four.', '> Und die Drei? // And the Three?', 'Die kommt nicht mehr. Das weiß doch jeder. Außer dem Professor, aber dem sagen wir es nicht. // That one does not come any more. Everybody knows that. Except the professor, but we are not telling him.'],
                ['Mila spielt auch mit. Aber bei ihr reden die Figuren. Gestern hat der Läufer den Turm geheiratet, und dann war die Partie vorbei. // Mila plays too. But with her the pieces talk. Yesterday the bishop married the rook, and that was the end of the game.', '> Wer hat gewonnen? // Who won?', 'Die Hochzeit. // The wedding.'],
                ['Früher habe ich das Brett umgeworfen, wenn ich verloren habe. Opa hat dann alles wieder aufgestellt. Ganz langsam. Jede Figur. // I used to knock the board over when I lost. Grandpa would set everything up again. Very slowly. Every single piece.', '# Er stellt den König gerade, der schon gerade steht. // He straightens the king, which is already straight.', 'Jetzt stelle ich sie auf. Er guckt dann zu. Von da, wo er jetzt ist. // Now I set them up. And he watches. From where he is now.'],
            ],
        ),
        dict(
            id='wieland', stufe=2, art='Spielt zu zweit: mit seinem Dackel // Plays as a pair: with his dachshund',
            start=[
                'Eine Partie? Mit Vergnügen. Baron führt die schwarzen Steine. Ich bewege sie nur. // A game? With pleasure. Baron commands the black pieces. I only move them.',
                'Setzen Sie sich. Baron, der Gast fängt an. Sede. // Take a seat. Baron, our guest begins. Sede.',
                'Alea iacta est. Das ist zwar ein Würfelspiel, aber es klingt so gut. // Alea iacta est. That is about dice, admittedly, but it sounds so good.',
            ],
            denkt=['Baron bittet um einen Augenblick. // Baron asks for a moment.', '# Der Dackel sieht lange auf das Brett. Dann gähnt er. Herr Wieland nickt. // The dachshund looks at the board for a long time. Then he yawns. Mr Wieland nods.', 'Festina lente. // Festina lente.'],
            schlaegt=['Verzeihung. Das war Barons Idee. // I beg your pardon. That was Baron’s idea.', 'Veni, vidi. Den Rest kennen Sie. // Veni, vidi. You know the rest.', 'Er apportiert sonst nie etwas. // He never fetches anything otherwise.'],
            verliert=['O tempora. // O tempora.', 'Baron, wir hatten doch darüber gesprochen. // Baron, we talked about this.', 'Ein Bauernopfer. Hoffe ich. // A sacrifice. I hope.'],
            dameweg=['Die Dame. Baron steht auf und setzt sich wieder. Mehr Gefühl zeigt er nie. // The queen. Baron stands up and sits down again. He never shows more emotion than that.'],
            schach=['Schach. Baron wedelt. Einmal. // Check. Baron wags his tail. Once.', 'Schach, wenn Sie gestatten. // Check, if you will allow me.'],
            imschach=['Aha. Da müssen wir ein wenig beiseite. // Aha. We shall have to step aside a little.', 'Baron, komm. Der König auch. // Come along, Baron. You too, king.'],
            zurueck=['Aber bitte. Errare humanum est. Hunde irren sich nie, das macht sie so anstrengend. // By all means. Errare humanum est. Dogs are never wrong, that is what makes them so exhausting.'],
            rat=['Darf ein alter Lehrer etwas vorsagen? // May an old teacher whisper the answer?', 'Baron sieht die ganze Zeit dorthin. Das hat sicher etwas zu bedeuten. // Baron keeps looking over there. I am sure it means something.'],
            gewonnen=['Matt. Wir gratulieren. Baron gibt Ihnen die Pfote. Nein. Er überlegt es sich. // Mate. Our congratulations. Baron will give you his paw. No. He is thinking it over.', 'Gewonnen! Setzen, sehr gut. // You win! Sit down, very good.'],
            verloren=['Matt. Baron möchte betonen, dass es knapp war. Das stimmt nicht, aber er ist höflich. // Mate. Baron wishes to stress that it was close. It was not, but he is polite.', 'Vicimus! Er bekommt heute die größere Hälfte vom Käse. // Vicimus! He gets the bigger half of the cheese today.'],
            remis=['Remis. Von remittere, zurückschicken. Baron schickt uns nach Hause, meint er. // A draw. The Romans would have shaken hands. Baron thinks it is time to go home.'],
            aufgegeben=['Ein ehrenvoller Rückzug. Xenophon hat darüber sieben Bücher geschrieben. // An honourable retreat. Xenophon wrote seven books about one.'],
            geschichten=[
                ['Meine Schüler haben mich einmal gefragt, wozu man Latein braucht. Ich habe gesagt: für nichts. Es ist das einzige Fach, in dem man nichts brauchen muss. // My pupils once asked me what Latin is good for. I said: nothing. It is the only subject where nothing has to be good for anything.', '> Und was haben sie gesagt? // And what did they say?', 'Sie haben mir zum Abschied ein Schachspiel geschenkt. Mit einer Karte: „Auch für nichts.“ // When I retired they gave me a chess set. With a card: “Also good for nothing.”'],
                ['Meine Frau hat nie gespielt. Aber sie stand immer hinter mir und hat leise ausgeatmet, wenn ich einen Fehler machen wollte. // My wife never played. But she always stood behind me and breathed out very quietly whenever I was about to make a mistake.', '> Und jetzt? // And now?', '# Er sieht zu dem Dackel hinunter. // He looks down at the dachshund.', 'Jetzt seufzt er. Er hat es von ihr. // Now he sighs. He has it from her.'],
                ['Elfriede hieß sie. Auf dem Brett habe ich ihr immer die Dame gegeben und gesagt: Du darfst alles. Da hat sie die Dame genommen und mitten auf die Fensterbank gestellt. In die Sonne. // Her name was Elfriede. I always handed her the queen and said: you may do anything. So she took the queen and put it on the windowsill. In the sun.', '> Ist sie noch da? // Is it still there?', 'Baron und ich spielen seit vier Jahren mit einem Salzstreuer. // Baron and I have been playing with a salt cellar for four years.'],
            ],
        ),
        dict(
            id='anton', stufe=3, art='Spielt gern, solange die Bahn nicht kommt // Likes to play as long as the tram is not coming',
            start=[
                'Aber gern. Wir haben ja noch Zeit. Die Linie drei ist noch nicht da. // But gladly. We still have time. Line three is not here yet.',
                'Vierundsechzig Felder. So viele Sterne sehen Sie von hier, wenn die Laterne aus ist. // Sixty-four squares. That is how many stars you can see from here when the lamp is off.',
                'Haben wir schon einmal gespielt? Dann kennen Sie meine Fehler. Ich leider nicht. // Have we played before? Then you know my mistakes. I am afraid I do not.',
            ],
            denkt=['War die Bahn schon da? Ach so, ich bin dran. // Has the tram been yet? Oh, it is my turn.', 'Augenblick. Die Lösung ist unterwegs, sie braucht nur etwas. Wie das Licht. // One moment. The answer is on its way, it just needs a while. Like starlight.', '# Er sucht seine Brille und findet sie auf der Nase. // He looks for his glasses and finds them on his nose.'],
            schlaegt=['So. Eine kleine Finsternis. // There. A small eclipse.', 'Der ist jetzt außer Sichtweite. Weg ist er deshalb nicht. // It is out of sight now. That does not mean it is gone.', 'Verzeihen Sie. Er stand auf meiner Umlaufbahn. // Forgive me. It was in my orbit.'],
            verliert=['Oh. Den habe ich nicht kommen sehen. Und ich habe mein Leben lang geschaut. // Oh. I did not see that one coming. And I have been looking all my life.', 'Wie hieß er noch? Gleichviel. Er war tapfer. // What was its name? Never mind. It was brave.', 'Auch Sterne gehen unter. Am nächsten Abend sind sie wieder da. // Stars set too. The next evening they are back.'],
            dameweg=['Die Dame. Nun. Dann warte ich eben auf die nächste. Warten kann ich. // The queen. Well. Then I shall wait for the next one. I am good at waiting.'],
            schach=['Schach. Ich hoffe, ich störe nicht. // Check. I hope I am not intruding.', 'Schach. Es kam mir plötzlich, wie ein Komet. // Check. It came to me suddenly, like a comet.'],
            imschach=['Ein Schach, wahrhaftig. Dann rücken wir ein wenig weiter. // A check, indeed. Then we shall move along a little.', 'Der König friert ohnehin. Bewegung tut ihm gut. // The king is cold anyway. Exercise will do him good.'],
            zurueck=['Zurück? Selbstverständlich. Ich habe schon vergessen, was Sie eben gezogen haben. // Take it back? Naturally. I have already forgotten what you just played.'],
            rat=['Wenn ich etwas zeigen darf: Dort oben, links vom Turm, leuchtet etwas. // If I may point something out: up there, to the left of the rook, something is shining.', 'Schauen Sie ein wenig daneben. So findet man die schwachen Sterne. // Look a little to one side. That is how you find the faint stars.'],
            gewonnen=['Matt! Großartig. Das schreibe ich auf. Wo ist mein Stift? Ach, ich schreibe ja damit. // Mate! Splendid. I shall write that down. Where is my pen? Ah, I am writing with it.', 'Sie haben gewonnen, und die Bahn war trotzdem nicht da. Ein vollkommener Nachmittag. // You have won, and the tram has still not come. A perfect afternoon.'],
            verloren=['Matt, glaube ich. Schauen Sie lieber noch einmal nach. // Mate, I believe. You had better check.', 'Gewonnen? Ich? Das muss ich meiner Frau erzählen. // I won? Me? I must tell my wife.'],
            remis=['Unentschieden. Wie Tag und Nacht im März. // A draw. Like day and night in March.'],
            aufgegeben=['Sie müssen los? Ist das Ihre Bahn? Grüßen Sie, wen immer Sie treffen. // You have to go? Is that your tram? Give my regards to whomever you meet.'],
            geschichten=[
                ['Wissen Sie, was ein schwarzes Loch ist? Ein Stern, der niemanden mehr weglässt. Ich habe Kollegen gehabt, die waren so. // Do you know what a black hole is? A star that will not let anyone leave. I had colleagues like that.', '# Er lacht so, dass sein Schal mitlacht. // He laughs so hard that his scarf laughs too.'],
                ['Ich habe einmal einen kleinen Planeten entdeckt. Einen sehr kleinen. Man durfte ihm einen Namen geben. // I once discovered a minor planet. A very minor one. You were allowed to name it.', '> Wie heißt er? // What is it called?', '„Halb sieben.“ Die Kommission hat zweimal nachgefragt. // “Half past six.” The committee asked twice whether I was sure.'],
                ['Sie war besser als ich, meine Frau. In vierzig Jahren habe ich zweimal gewonnen. Einmal hatte sie Fieber. // She was better than me, my wife. In forty years I won twice. Once she had a fever.', '> Und das andere Mal? // And the other time?', '# Er sieht die Schienen entlang. // He looks along the rails.', 'Da wollte sie, dass ich gut gelaunt bin. Sie hatte die Dame stehen lassen und so getan, als sähe sie aus dem Fenster. Ich habe es ihr nie gesagt. // That time she wanted me to be in a good mood. She had left her queen standing there and pretended to look out of the window. I never told her I knew.'],
            ],
        ),
        dict(
            id='oskar', stufe=4, art='War Lokführer. Spielt am Kanal, sonst gegen sich selbst // Used to be a tram driver. Plays by the canal, usually against himself',
            start=[
                'Eine Partie? Mit jemandem? Rücken Sie den Turm beiseite, dann passt es auf die Bank. // A game? With somebody? Push the rook aside, then it will fit on the bench.',
                'Gut. Bisher hat hier immer derselbe gewonnen. Ich war auch der, der verloren hat. // Good. So far the same man has always won here. I was also the one who lost.',
                'Einsteigen, bitte. // All aboard, please.',
            ],
            denkt=['Pst. Der Läufer denkt nach. // Shh. The bishop is thinking.', '# Er sieht auf das Wasser, als läge die Partie dort noch einmal. // He looks at the water as if the same game were lying there again.', 'Signal steht auf Halt. Gleich. // The signal is at stop. Just a moment.'],
            schlaegt=['Endstation. Alle aussteigen. // Last stop. All change.', 'Den nehme ich mit. // I will take that one along.', 'Es tut mir leid. Das sage ich jedes Mal, und ich meine es jedes Mal. // I am sorry. I say that every time, and every time I mean it.'],
            verliert=['Hm. Den hätte ich sehen müssen. Einunddreißig Jahre freie Sicht nach vorn, und dann das. // Hm. I should have seen that. Thirty-one years with a clear view ahead, and then this.', 'Ein guter Zug. Ich sage das nicht oft. Ich sage überhaupt nicht oft etwas. // A good move. I do not say that often. I do not say anything often.', 'Und wenn schon. // And what of it.'],
            dameweg=['Die Dame. Gut. Es wird stiller auf dem Brett. // The queen. All right. The board is growing quieter.'],
            schach=['Schach. Bitte zurücktreten. // Check. Please stand clear.', 'Schach. In aller Freundlichkeit. // Check. In all friendliness.'],
            imschach=['Das hat gesessen. Der König steigt um. // That struck home. The king is changing trams.', 'Aha. Umleitung. // Aha. A diversion.'],
            zurueck=['Nehmen Sie ihn zurück. Ich habe einmal auf so einem Zug bestanden. Es hat elf Jahre gedauert. // Take it back. I once insisted on a move like that. It took eleven years.'],
            rat=['Ich sage nichts. Aber wenn ich etwas sagte, sähe ich dorthin. // I am not saying anything. But if I were, I would be looking over there.', 'Auf Schienen gäbe es jetzt nur einen Weg. Hier auch. // On rails there would be only one way now. Here too.'],
            gewonnen=['Matt. Ich habe es drei Züge vorher gesehen und wollte wissen, ob Sie es auch sehen. Schön. // Mate. I saw it three moves ago and wanted to know whether you would see it too. Lovely.', '# Er legt den König sehr behutsam auf die Seite, als wäre er eingeschlafen. // He lays the king on its side, very gently, as if it had fallen asleep.'],
            verloren=['Matt. Sie haben gut gespielt. Ich habe nur länger geübt, und immer mit dem schwierigsten Gegner. // Mate. You played well. I have only practised longer, and always with the most difficult opponent.', 'Matt. Bleiben Sie sitzen. Es ist noch hell. // Mate. Stay where you are. It is still light.'],
            remis=['Unentschieden. Zwei, die beide sitzen bleiben. Es gibt schlechtere Nachmittage. // A draw. Two people who both stay seated. There are worse afternoons.'],
            aufgegeben=['Nächster Halt: nächstes Mal. // Next stop: next time.'],
            geschichten=[
                ['Die letzte Fahrt der Linie drei bin ich gefahren. Es saß nur eine Frau darin. An jeder Haltestelle habe ich geklingelt, obwohl niemand stand. // I drove the last run of line three. There was only one woman on board. I rang the bell at every stop, although nobody was standing there.', '> Warum? // Why?', 'Damit die Haltestellen es wissen. // So that the stops would know.'],
                ['Ich habe alle Partien aufgeschrieben, die ich hier gegen mich gespielt habe. Neun Hefte. // I have written down all the games I played here against myself. Nine notebooks.', '> Wer führt? // Who is ahead?', 'Der auf der linken Seite der Bank. Er hat die Sonne im Rücken. // The one on the left side of the bench. He has the sun behind him.'],
                ['Heute schreibe ich in das Heft zum ersten Mal zwei Namen. Ihren und meinen. // Today, for the first time, I am writing two names in the notebook. Yours and mine.', '# Er schreibt langsam. Danach bläst er auf die Tinte, viel länger als nötig. // He writes slowly. Then he blows on the ink, for much longer than he needs to.', 'Es sieht gut aus. Finden Sie nicht? So nebeneinander. // It looks good. Do you not think? Side by side like that.'],
            ],
        ),
        dict(
            id='martha', stufe=5, art='Hat Mathematik unterrichtet und gewinnt meistens // Taught mathematics and usually wins',
            start=[
                'Setzen Sie sich gerade hin. Und keine Angst. Angst rechnet schlecht. // Sit up straight. And do not be afraid. Fear is bad at sums.',
                'Eine Partie? Schön. Sie dürfen kichern, wenn etwas aufgeht. // A game? Lovely. You may giggle when something works out.',
                'Ich spiele nicht gegen Sie. Ich spiele mit Ihnen. Gewinnen werde ich trotzdem. // I am not playing against you. I am playing with you. I shall win all the same.',
            ],
            denkt=['Augenblick. Das geht auf. // One moment. This works out.', '# Sie kichert leise. Das ist kein gutes Zeichen. // She giggles quietly. That is not a good sign.', 'Ich weiß es schon. Ich wollte nur den Moment nicht drängen. // I know already. I only did not want to rush the moment.'],
            schlaegt=['Minus eins. // Minus one.', 'Der war schon lange übrig. // That one has been left over for a while.', 'Sie haben ihn aus den Augen gelassen. Das passiert den Besten, und zwar genau einmal. // You took your eyes off it. It happens to the best, and exactly once.'],
            verliert=['Sieh an. Volle Punktzahl. // Well, well. Full marks.', 'Den habe ich Ihnen hingestellt. Oder habe ich das? Rechnen Sie nach. // I put that one there for you. Or did I? Check your working.', 'Hm. Das stand nicht in meiner Formel. // Hm. That was not in my formula.'],
            dameweg=['Die Dame. Sehr gut. Jetzt wird es interessant, für uns beide. // The queen. Very good. Now it is getting interesting, for both of us.'],
            schach=['Schach. Beweis durch Hinsehen. // Check. Proof by looking.', 'Schach. Nehmen Sie sich Zeit. Ich habe Tee. // Check. Take your time. I have tea.'],
            imschach=['Ein Schach! Wie lebendig. // A check! How lively.', 'Darauf habe ich gehofft. Sagt man so. // I was hoping for that. As they say.'],
            zurueck=['Sie haben ihn nicht gezogen. Sie haben ihn nur getröstet. Das zählt nicht. // You did not move it. You were only comforting it. That does not count.'],
            rat=['Sie wissen es. Sie trauen sich nur nicht. Dort. // You know it. You just do not dare. There.', 'Fangen Sie bei dem an, was sicher ist. Das ist bei jeder Aufgabe so. // Start with what you are sure of. It is the same with every problem.'],
            gewonnen=['Matt. Ich habe verloren. Lassen Sie mich das noch einmal sagen, ich habe so wenig Übung: Ich habe verloren. // Mate. I have lost. Let me say that again, I have had so little practice: I have lost.', '# Sie lacht so laut, dass in der Domgasse ein Fenster aufgeht. // She laughs so loudly that a window opens in Domgasse.'],
            verloren=['Matt. Eins mit Stern für den elften Zug. Der war fast richtig. // Mate. A gold star for move eleven. It was almost right.', 'Ich verliere nicht. Ich gebe Unterricht. Und Sie passen auf. // I do not lose. I teach. And you pay attention.'],
            remis=['Unentschieden. Beide Seiten gleich. Das ist der Grundgedanke jeder Gleichung. // A draw. Both sides equal. That is the whole idea of an equation.'],
            aufgegeben=['Man darf eine Aufgabe weglegen. Man muss sie nur wieder aufnehmen. // You may put a problem down. You only have to pick it up again.'],
            geschichten=[
                ['In der dritten Bank saß einmal ein Junge, der konnte nicht rechnen. Aber er hat jeden Tag die Tafel gewischt, ehe ich hereinkam. In Kreisen. Man sah sie noch, wenn die Sonne schräg stand. // There was once a boy in the third row who could not do sums. But every day he wiped the board before I came in. In circles. You could still see them when the sun was low.', '> Was ist aus ihm geworden? // What became of him?', 'Er macht Brezeln. Sehr runde. // He makes pretzels. Very round ones.'],
                ['Ich kichere beim Rechnen, seit ich sechs bin. Mein Vater hat gesagt, das gehöre sich nicht, eine Rechnung sei kein Witz. // I have giggled at sums since I was six. My father said it was not proper, a sum was not a joke.', 'Ich habe gesagt: doch. Man wartet, und am Ende kommt etwas heraus, womit keiner gerechnet hat. // I said: but it is. You wait, and at the end something comes out that nobody had counted on.'],
                ['Elf Jahre habe ich mit niemandem an einem Tisch gespielt. Ich dachte, es läge an den anderen. // For eleven years I did not play at a table with anyone. I thought it was the others’ fault.', '# Sie stellt einen weißen Bauern zurück auf E vier und lässt den Finger einen Augenblick darauf liegen. // She puts a white pawn back on E four and lets her finger rest on it for a moment.', 'Es ist nur ein Spiel. Das habe ich achtunddreißig Jahre lang jedem Kind gesagt. Ich hätte einmal zuhören sollen. // It is only a game. I told every child that for thirty-eight years. I ought to have listened once.'],
            ],
        ),
    ],
    # Wer eine Figur zum ersten Mal anfasst, hört beim ersten Gegner, was sie kann.
    'lehre': {
        'bauer': 'Der Bauer geht geradeaus, am Anfang auch zwei Schritte. Schlagen darf er nur schräg. Warum, weiß keiner. // The pawn walks straight ahead, two steps on its first go. It may only capture diagonally. Nobody knows why.',
        'springer': 'Das Pferd! Zwei vor, eins zur Seite. Und es darf über alle drüberhüpfen. // The horse! Two forward, one to the side. And it can jump over everybody.',
        'laeufer': 'Der Läufer rennt nur schräg. Er hat es immer eilig. // The bishop only runs diagonally. He is always in a hurry.',
        'turm': 'Der Turm fährt geradeaus, so weit er will. Wie die Straßenbahn. // The rook goes straight, as far as it likes. Like the tram.',
        'dame': 'Die Dame darf alles. Außer hüpfen. // The queen can do everything. Except jump.',
        'koenig': 'Der König geht nur einen Schritt. Wenn er nirgends mehr hinkann, ist Schluss. Man muss auf ihn aufpassen wie auf eine kleine Schwester. // The king only goes one step. When he has nowhere left to go, it is over. You have to look after him like a little sister.',
    },
    # Bertas Rätselheft am Kiosk
    'heft': {
        'wer': 'berta',
        'start': [
            'Die Schachecke, Seite zwölf. Weiß zieht und gewinnt. Wenn Sie es herausbekommen, sagen Sie es mir nicht. Ich kaufe das Heft selbst. // The chess corner, page twelve. White moves and wins. If you work it out, do not tell me. I buy the magazine myself.',
            'Noch eine? Von mir aus. Aber das Heft bleibt auf der Theke, die Leute lesen mit. // Another one? If you like. But the magazine stays on the counter, people read along.',
            'Die letzte hat Frau Lund gelöst, während sie das Wechselgeld gezählt hat. Nur damit Sie Bescheid wissen. // Mrs Lund solved the last one while counting her change. Just so you know.',
        ],
        'richtig': [
            'Matt! Und ich hätte schwören können, es ist der Turm. // Mate! And I could have sworn it was the rook.',
            'Stimmt. Es steht hinten drin, ich habe nachgesehen. // Correct. It says so at the back, I looked.',
            'Bravo. Dafür gibt es eine Brezel. Eine krumme. // Bravo. You get a pretzel for that. A crooked one.',
            'Der Herr hinter Ihnen hat geklatscht. Ganz leise, aber ich habe es gehört. // The gentleman behind you clapped. Very quietly, but I heard it.',
        ],
        'falsch': [
            'So entwischt er. Noch einmal von vorn. // He slips away like that. Once more from the top.',
            'Fast. Der König hat noch ein Schlupfloch. // Almost. The king still has a bolt-hole.',
            'Das habe ich auch zuerst gedacht. Genau dafür haben die das hineingeschrieben. // That was my first thought too. That is exactly why they put it in.',
        ],
        'vierzehn': 'Nummer vierzehn. Ich sage es gleich: Die Lösung hinten im Heft stimmt nicht. Es gibt aber eine. // Number fourteen. I will tell you now: the answer at the back of the magazine is wrong. But there is one.',
        'fertig': 'Das war die letzte. Sie haben das ganze Heft leer gelöst. Ich hänge Sie neben die Kasse. Also, Ihren Namen. // That was the last one. You have solved the whole magazine. I am going to hang you up next to the till. Your name, I mean.',
    },
}
