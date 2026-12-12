extends RefCounted

# A replayable event log keeps a player's first decision separate from later
# experiments. Building a new scene from the log also makes undo deterministic.
const EXTRA = [
	["Movie night","Framing effect"],
	["The last carriage","Sunk cost fallacy"],
	["Front page","Availability bias"],
	["The pastry trial","Halo effect"],
	["After five reds","Gambler's fallacy"],
	["The bell tower","Correlation and causation"],
	["Tea for eight","False consensus effect"],
	["The fortune press","Barnum effect"],
	["The late courier","Fundamental attribution error"],
	["The exchange","Loss aversion"],
	["The listening booth","Bandwagon effect"],
	["The maker's mark","IKEA effect"],
	["Encore","Peak-end rule"],
	["The repair shop","Maslow's hammer"],
	["The silent lobby","Bystander effect"],
	["The pearl sorter","Base rate neglect"],
	["Breakfast rush","Planning fallacy"],
	["Lost in transit","Survivorship bias"],
	["The casting call","Conjunction fallacy"],
	["One last door","Monty Hall problem"]
]
const BEDS = ["Cloud","Linen","Cot"]
const TAGS = [2400,950,480]
const DRINKS = ["Small","Regular","Large"]
const ML = [300,450,600]
const COST = [3.0,5.5,6.0]
var path:Array
var objects := []
var goal := ""
var help := ""
var status := ""
var hint := ""
var result := ""
var solved := false
var focus := -1
var tune := -1
var seed_door:int
var name := ""
var principle := ""

static func custom(i:int) -> bool:
	return i==2 or i==4 or i>=8

func _init(index:int,actions:Array,prize:int):
	path = actions
	seed_door = prize
	if index>=8:
		name = EXTRA[index-8][0]
		principle = EXTRA[index-8][1]
	elif index==2:
		name = "A good night's sleep"
		principle = "Anchoring"
	else:
		name = "The third pour"
		principle = "Decoy effect"
	match index:
		2: beds()
		4: drinks()
		8: popcorn()
		9: railway()
		10: news()
		11: ovens()
		12: coins()
		13: tower()
		14: tea()
		15: fortune()
		16: couriers()
		17: exchange()
		18: music()
		19: workshop()
		20: showtime()
		21: tools()
		22: lobby()
		23: pearls()
		24: breakfast()
		25: transit()
		26: casting()
		27: doors()
	if hint=="": hint = "Choose what you prefer. Your first choice cannot lock you out."

func item(kind:String,title:String,badge:String="",value:int=0,id:int=-1):
	objects.append([kind,title,badge,value,objects.size() if id==-1 else id])

func brief(task:String,controls:String,readout:String="",clue:String=""):
	goal = task
	help = controls
	status = readout
	hint = clue

func finish(text:String):
	solved = true
	result = text

func beds():
	# First try the flagship. Allow each bed to be tested again before buying.
	var trials := [0,0,0]
	var testing := -1
	var buy := -1
	for id in path:
		if id<3: testing = id
		elif id<6:
			trials[testing] = id-2
			testing = -1
		else: buy = id-6
	var left:int = trials.count(0)
	if testing!=-1:
		focus = testing
		brief("How does the %s feel?"%BEDS[testing],"Choose your comfort rating. Compare how far you sink and how quickly it springs back.","%s     /     $%d"%[["Deep, slow rebound","Medium spring","Firm, shallow padding"][testing],TAGS[testing]])
		for i in 3: item("rating",["Poor","Fine","Lovely"][i],"%d / 3"%(i+1),i,3+i)
		return
	if left==0:
		brief("Which bed would you buy with your own money?","Click a bed to buy it. You keep the difference from $2,400.","Comfort scores are yours. Choose the trade-off that suits you.")
	else:
		brief("The showroom is open. Try the %s."%BEDS[3-left],"Click the next bed to test its cushioning. Try all three before you buy.","Overnight showroom     /     %d of 3 tried"%(3-left))
	for i in 3:
		var active:bool = left==0 or i==3-left
		var text := "$%d"%TAGS[i] if active or trials[i]>0 else "Untested"
		if trials[i]>0: text += "   %d/3"%trials[i]
		item("bed",BEDS[i] if buy!=i else "Bought",text,i,(i+6 if left==0 else i) if active else -2)
	if buy!=-1:
		var extra:int = TAGS[buy]-TAGS[2]
		var spent := "$%d more than the cot"%extra if extra>0 else "the least"
		finish("Your %s cost %s. You rated it %d/3. Starting at $2,400 can shift what feels reasonable. Comfort also differed. Would you buy it if you had tried the cot first?"%[BEDS[buy],spent,trials[buy]])

func drinks():
	var n := path.size()
	if n<2:
		brief("What would you order for yourself?" if n==0 else "The full menu is here. Place your final order.","Click the drink you want. Pay attention to how thirsty you are.","Cinema kiosk    /    Two sizes today" if n==0 else "Regular is back in stock. You can keep your original order.")
	else:
		brief("Four Regulars cost $22. Serve four drinks with the same total volume for $4 less.","Choose one cup per guest. Click the flask to drain it and start over.","","Two small cups and two large cups give you exactly 1,800 ml.")
	var volume := 0
	var cents := 0
	var guests := 0
	if n>=2:
		for id in path.slice(2):
			if id==3 or guests==4:
				guests = 0
				volume = 0
				cents = 0
			if id!=3:
				guests += 1
				volume += ML[id]
				cents += int(100*COST[id])
		status = "%d / 4 guests     ·     %d / 1,800 ml     ·     $%.2f / $18.00"%[guests,volume,cents/100.0]
		if guests==4: status += "     ·     Next pour resets."
	for i in 3:
		if i==1 and n==0: continue
		item("cup","%d ml"%ML[i],"$%.2f"%COST[i],i,i)
	if n>=2:
		item("flask","Drain","%d ml"%volume,mini(100,roundi(volume/18.0)),3)
		if guests==4 and volume==1800 and cents==1800:
			finish("First you picked %s, then %s. Next to Regular, Large seems a bargain for 50 cents more. Yet two Smalls give the same 600 ml for the same $6."%[DRINKS[path[0]],DRINKS[path[1]]])

func popcorn():
	if path.is_empty():
		brief("Which popcorn would you take to your seat?","Click a bucket. Both cost $4 and contain ten kernels.","Two new labels for tonight's film")
		item("corn","80% popped","$4",0)
		item("corn","20% hard","$4",1)
		return
	var count := 0
	var scoops := 0
	for id in path.slice(1):
		if id==3 or scoops==3:
			count = 0
			scoops = 0
		if id!=3:
			count += [2,5,7][id]
			scoops += 1
	brief("Scoop the popped kernels from both ten-kernel buckets in three scoops.","Use the scoops as often as you like. Click the tub to empty it.","%d collected     ·     %d / 3 scoops     ·     80%% popped and 20%% hard"%[count,scoops],"Each bucket has eight popped kernels. Two big scoops leave two kernels.")
	for i in [2,5,7]: item("scoop","+%d"%i,"kernels",i)
	item("corn","Empty","%d total"%count,count+2)
	if scoops==3:
		if count==16: finish("You took the %s bucket. Each contained eight popped and two hard kernels. A gain or a loss can sound very different even when you get the same snack."%["80% popped","20% hard"][path[0]])
		else: status += "     ·     Next scoop starts a fresh tub."

func railway():
	var n := path.size()
	if n<3:
		brief("Lay a line to the mountain station.","Click the locomotive to spend one rail and advance.","Tunnel track     /     %d lengths installed"%n)
		item("train","Lay rail","%d / 3"%n,n)
		return
	var trip := path.slice(3)
	var paid := 0
	var fork := 0
	for i in trip:
		if fork==2 or paid>=4:
			paid = 0
			fork = 0
		paid += [[4,2],[3,2]][fork][i]
		fork += 1
	brief("The tunnel flooded. Reach the station with four spare rails.","Pick a line at each fork. Installed rails cannot be recovered.","Three rails sunk in the tunnel     ·     %d / 4 more spent"%paid,"Take the coast. At the second fork, the ferry needs two rails.")
	if (fork==2 and paid>4) or (fork<2 and paid>=4):
		status = "Out of rails. The engine is back at the first fork."
		fork = 0
	item("train","Tunnel" if fork==0 else "Bridge","4 rails" if fork==0 else "3 rails",0)
	item("train","Coast" if fork==0 else "Ferry","2 rails",1)
	if fork==2 and paid<=4:
		finish("Your first route was the %s. The three installed rails were gone either way. Only future costs mattered at the fork. Would you still pick that route if you arrived today?"%["tunnel","coast"][trip[0]])

func news():
	if path.is_empty():
		brief("What delayed more shows this month?","Choose which problem deserves the repair crew.","On air     /     Flood closes theatre!   •   Flood replay   •   A late reel   •   Flood special")
		item("radio","Floods","Headlines",0)
		item("reel","Late reels","Dispatch",1)
		return
	var dates := ["02 MAY","04 MAY","02 MAY","08 MAY","17 MAY"]
	var picks := []
	for id in path.slice(1):
		if id in picks: picks.erase(id)
		else: picks.append(id)
	var counted := {}
	for i in picks: counted[dates[i]] = true
	brief("Archive one report per incident. Replays share a date.","Click a reel to file it or remove it. Each date had just one incident.","%d reports     /     %d different dates"%[picks.size(),counted.size()],"Keep either flood recording, plus each of the three late deliveries.")
	for i in 5: item("reel",dates[i],("Filed" if i in picks else ("Flood" if i%2==0 and i<3 else "Late")),int(i in picks))
	if picks.size()==4 and counted.size()==4:
		finish("You sent the crew to %s. Three late reels delayed shows, compared with just one flood. A vivid story told repeatedly can be easier to recall than three ordinary events."%["floods","late reels"][path[0]])

func ovens():
	if path.is_empty():
		brief("Hire a pastry chef for opening night.","Click the chef you would trust with the most delicate pastry.","Gilt has a polished gold finish. Tin is wearing a dented old apron.")
		item("bot","Gilt","Applicant A",0)
		item("bot","Tin","Applicant B",1)
		return
	var t := path.slice(1)
	var batch := t.slice(t.size()-((t.size()-1)%3+1)) if not t.is_empty() else []
	var heat:int = batch.count(0)*2+batch.count(1)*3
	brief("Bake a seven-layer cake in exactly three shifts.","Click a chef for each shift. Each chef adds a different number of layers.","%d layers     ·     %d / 3 shifts     ·     A fourth click starts over"%[heat,batch.size()],"Let Gilt work twice and Tin once. Compare layers per shift.")
	for i in 2: item("bot",["Gilt","Tin"][i],"+%d layers"%(i+2),i)
	item("cake","Cake","%d layers"%heat,heat,-2)
	if heat==7 and batch.size()==3:
		finish("You hired %s. Tin actually built more layers per shift. A striking finish can spill over into an expectation of skill. A work sample lets you judge that skill directly."%["Gilt","Tin"][path[0]])

func coins():
	if path.is_empty():
		brief("Five red flips in a row. Call the next fair toss.","Pick a side. There is no penalty for guessing.","RED     RED     RED     RED     RED")
		item("coin","Red","Call",0)
		item("coin","Blue","Call",1)
		return
	var seq := ""
	var found := []
	var msg := ""
	for id in path.slice(1):
		seq += "R" if id==0 else "B"
		msg = ""
		if seq.length()==3:
			if seq.count("R")==2 and not seq in found: found.append(seq)
			else: msg = "Try a different order."
			seq = ""
	brief("Build every three-flip future containing exactly two reds.","Click coins to record three flips. Each completed sequence goes in the ledger.","%s     /     %s     %s"%[seq.rpad(3,"_"),"   ".join(found),msg],"Move the blue flip through all three positions.")
	item("coin","Red","R",0)
	item("coin","Blue","B",1)
	if found.size()==3:
		finish("You called %s. A fair independent toss still gives each side half the chances. In the full tree of eight three-toss futures, four start red and four start blue."%["red","blue"][path[0]])

func tower():
	if path.is_empty():
		brief("At six, the bell rings and the lamp glows. What starts the light?","Select your working theory before opening the clockwork.","Every night this week, both happened together.")
		item("bell","Bell","Sound",0)
		item("clock","Clock","Time",1)
		return
	var night := false
	var mute := false
	var cut := false
	var lit_only := false
	var bell_only := false
	for id in path.slice(1):
		if id==0: night = not night
		elif id==1: mute = not mute
		else: cut = not cut
		if night and mute and not cut: lit_only = true
		if night and not mute and cut: bell_only = true
	brief("Get light alone, then sound alone, in either order.","Toggle the clock, the bell clutch and the lamp cable. Both run at night.","Light alone   %s       /       Bell alone   %s"%[mark(lit_only),mark(bell_only)],"Set night. Disconnect one output, reconnect it, then disconnect the other.")
	item("clock","Night" if night else "Day","Change",int(night))
	item("bell","Muted" if mute else "Coupled","Ring!" if night and not mute else "Quiet",int(night and not mute))
	item("lamp","Unplugged" if cut else "Plugged","On" if night and not cut else "Off",int(night and not cut))
	if lit_only and bell_only:
		finish("You first suspected the %s. You broke the link in both directions. The clock drives both circuits. Things that happen together can have a common cause."%["bell","clock"][path[0]])

func mark(ok:bool) -> String:
	return "done" if ok else "open"

func tea():
	if path.is_empty():
		brief("What would you drink after the show?","Pick a tea for yourself. The other guests have ordered separately.")
		item("tea","Mint","Fresh",0)
		item("tea","Berry","Sweet",1)
		return
	if path.size()==1:
		brief("How many of the eight guests ordered your favourite?","Make your best estimate.","Your tea     /     "+["Mint","Berry"][path[0]])
		for i in [2,4,6]: item("people","%d guests"%i,"Estimate",i)
		return
	var level := [0,0]
	var wanted := 3 if path[0]==0 else 5
	for id in path.slice(2):
		if id<2: level[id] = 0 if level[id]!=0 else [5,2][id]
		else:
			var a:int = id-2
			var b:int = 1-a
			var amount := mini(level[a],[5,2][b]-level[b])
			level[a] -= amount
			level[b] += amount
	brief("Brew exactly %d cups of %s in the big pot. Empty the little one."%[wanted,["mint","berry"][path[0]]],"Click a pot to fill or empty it. Use the levers to transfer as much tea as fits.","Actual tickets     /     3 mint     ·     5 berry","For mint, fill five, pour two into the small pot, then empty it. For berry, fill five.")
	item("flask","Big pot","%d / 5"%level[0],level[0]*20)
	item("flask","Small pot","%d / 2"%level[1],level[1]*50)
	item("switch","Big to small","Pour",1)
	item("switch","Small to big","Pour",0)
	if level==[wanted,0]:
		finish("You guessed %d people shared your taste. In this fictional party, %d did. We can use our own preferences as a shortcut when estimating other people's. Asking beats guessing."%[[2,4,6][path[1]],wanted])

func fortune():
	if path.is_empty():
		brief("Choose a seal for your private reading.","Pick the emblem that suits you.")
		for i in 3: item("seal",["Dawn","River","Forest"][i],"Choose",i)
		return
	if path.size()==1:
		brief("You enjoy company but sometimes need time alone. You have untapped talent.","How closely does the reading fit you?","Reading for the "+["Dawn","River","Forest"][path[0]]+" seal")
		for i in 3: item("rating",["Hardly","A little","Exactly"][i],"Rate fit",i)
		return
	var wheels := [2,1,2]
	for id in path.slice(2):
		for k in [id,(id+1)%3]: wheels[k] = (wheels[k]+1)%3
	brief("Line up all three printing wheels on plate 1.","Each wheel turns itself and its neighbour to the right. The last wraps around.","Three readers ordered three different seals. Which plate printed the words?","Click the first wheel once, then the second once.")
	for i in 3: item("seal",["Dawn","River","Forest"][i],"Plate %d"%(wheels[i]+1),wheels[i])
	if wheels==[0,0,0]:
		finish("You rated the reading “%s”. All three seals print the same sentence. A broad description can feel personal when it arrives with your chosen symbol."%["hardly","a little","exactly"][path[1]])

func couriers():
	if path.is_empty():
		brief("Ada took 9 minutes. Bo took 5. Who should get the fast route?","Choose a courier. You will be able to change the assignment.","Both carried the same parcel weight.")
		for i in 2: item("bot",["Ada","Bo"][i],["9 min","5 min"][i],i)
		return
	var route := [0,1]
	var tested := false
	var msg := "Try another assignment and run both deliveries."
	for id in path.slice(1):
		if id<2: route[id] = 1-route[id]
		elif route==[1,0]: tested = true
		elif route[0]==route[1]: msg = "One bike per lane. Give each rider a separate lane."
		else: msg = "These are the original routes. What if the road is the problem?"
	brief("Test whether the delay follows a rider or the road.","Click each rider to change roads. Dispatch when you have a fair swap.",msg,"Swap both riders' routes, then ring Dispatch.")
	for i in 2: item("bot",["Ada","Bo"][i],["Hill","Quay"][route[i]]+("  %d min"%[9,5][route[i]] if tested else ""),i)
	item("bell","Dispatch","Run",int(tested))
	if tested: finish("You picked %s. With the routes swapped, Ada took 5 minutes and Bo took 9. Both were slow on the hill. It is easy to credit a person for what the situation caused."%["Ada","Bo"][path[0]])

func exchange():
	if path.is_empty():
		brief("Your six tokens are safe. Would you risk two for a chance to win three?","Choose whether to play this one-off, equally likely coin toss.","Keep 6     /     Play for 4 or 9")
		item("coin","Keep","6 tokens",0)
		item("coin","Play","4 or 9",1)
		return
	var amount := 1
	var odds := 1
	for id in path.slice(1):
		if id==0: amount = amount%6+1
		else: odds = odds%3+1
	var total := amount*odds-2*(4-odds)
	brief("Build a break-even wheel with one winning sector and three losses.","Click the prize to raise it. Click the wheel to change how many sectors win.","Each loss costs 2. Net over all four sectors     /     %+d"%total,"Three losses cost six. A single winning sector must pay six.")
	item("coin","Win","+%d"%amount,0)
	item("wheel","Four sectors","%d win"%odds,odds)
	item("coin","Each loss","-2",1,-2)
	if total==0 and odds==1:
		finish("You chose to %s. Losing two can weigh more than gaining three. The first gamble averaged +0.5 tokens, but a single play could lose. Risk tolerance matters too."%["keep six","play"][path[0]])

func music():
	if path.size()<2:
		brief("Pick a record for the lobby." if path.is_empty() else "The fans have voted. Which record gets the encore?","Click the record you would put on.","Three local artists" if path.is_empty() else "Live fan poll     /     Includes reposts")
		for i in 3: item("record",["June","Orbit","Echo"][i],["Folk","Jazz","Pop"][i] if path.is_empty() else ["12 votes","94 votes","8 votes"][i],i)
		return
	var active := toggles(2)
	brief("Keep only the independent recommendations.","A name after an arrow is the source that this person copied. Click to keep a report.","%d of 5 reports retained"%active.size(),"Keep A and D. All the others copied someone.")
	for i in 5: item("record",["A","B → A","C → B","D","E → D"][i],"Keep" if i in active else "Listen",i%3)
	if active==[0,3]:
		finish("Your picks were %s and %s. A visible crowd can shift a choice. Five endorsements here traced back to just two independent listeners."%[["June","Orbit","Echo"][path[0]],["June","Orbit","Echo"][path[1]]])

func toggles(start:int) -> Array:
	var a := []
	for id in path.slice(start):
		if id in a: a.erase(id)
		else: a.append(id)
	a.sort()
	return a

func workshop():
	var order := []
	var chosen := -1
	for id in path:
		if order.size()==3: chosen = id
		elif id==[1,2,0][order.size()]: order.append(id)
		else: order.clear()
	if order.size()<3:
		brief("Assemble the reading chair on the workshop floor.","Fit the parts in a stable order. A loose joint returns the parts to the bench.","%d / 3 joints secured"%order.size(),"Start with the legs, add the seat, then attach the back.")
		for i in 3: item("chair",["Back","Legs","Seat"][i],"Fitted" if i in order else "Fit",i+1,-2 if i in order else i)
		item("chair","Assembly","%d / 3"%order.size(),4+order.size(),-2)
		return
	brief("Which chair would you take home?","Both passed the same test. Click one to put your name on it.","Identical materials     /     The same $40 price")
	item("chair","Yours","$40",7)
	item("chair","Studio","$40",7)
	if chosen>=0: finish("You chose %s. Completing an object ourselves can add value in our eyes. If you had watched someone else build yours, would you still pick it?"%["your build","the studio chair"][chosen])

func showtime():
	if path.size()<3:
		var step := path.size()
		if step<2:
			brief("Play the %s music box."%["first","second"][step],"Listen to the five notes, or follow their heights on the box.","One short performance each")
			item("score",["Velvet","Spark"][step],"Play",step)
		else:
			brief("Which performance left the stronger impression?","Click the box you would bring back for an encore.","Both shows had five notes.")
			item("score","Velvet","Encore",0)
			item("score","Spark","Encore",1)
		if step>0: tune = step-1
		return
	var notes := [5,1,1,3,2]
	var previous := -1
	for id in path.slice(3):
		if previous==-1: previous = id
		else:
			var temp:int = notes[id]
			notes[id] = notes[previous]
			notes[previous] = temp
			previous = -1
	brief("Keep the peak in the middle and give the ending the next highest note.","Click two pipes to exchange them. Catch a peak and a strong finish.","Same five notes     ·     %s"%("Pick another pipe" if previous!=-1 else "Choose two to swap"),"Move 5 to the middle. Move 3 to the end.")
	for i in 5: item("pipe",str(notes[i]),"Selected" if previous==i else str(i+1),notes[i])
	if notes[2]==5 and notes[4]==3:
		finish("You picked %s. Both tunes totalled twelve steps. Peaks and endings can weigh heavily in a memory. Pitch is a playable analogy here, and your musical taste is your own."%["Velvet","Spark"][path[2]])

func tools():
	var done := 0
	var strikes := 0
	for id in path:
		if id==[0,0,1,2][done]: done += 1
		elif id==0: strikes += 1
	brief("Release the lock on the repair case.","Tap a tool. Read the next fitting before using the same tool again.","%d of 4 released     /     %s"%[done,["Flat pin","Flat pin","Threaded screw","Bent wire","Open"][done]],"Strike the pins, twist the screw and pull out the wire.")
	for i in 3: item("tool",["Mallet","Driver","Pliers"][i],["Strike","Twist","Pull"][i],i)
	item("lock","Tool case","%d / 4"%done,done,-2)
	if done==4: finish("You tried the mallet %d extra times. A familiar tool can narrow the solutions we notice. Changing the tool changed which part of the lock you could move."%strikes)

func lobby():
	var assigned := [-1,-1]
	var duty := 0
	for id in path:
		if id==3: continue
		assigned[duty] = id
		duty = 1-duty
	brief("A guest is stuck upstairs. Get one person to call and another to guide.","Click a person to assign the current task. Each new pair replaces the previous one.","%s     /     %s"%[("Everyone waited." if path.has(3) else "Lobby staff"),"Assign the call" if duty==0 else "Assign the guide"],"Only Lin can call. Give the guiding job to Jo, who has the key.")
	item("people","Jo","Key",1)
	item("people","Lin","Phone",1)
	item("people","Sam","No tools",1)
	item("bell","Everyone","Call out",0)
	if assigned==[1,0]: finish("You %s. In a group, responsibility can feel spread thin. Naming a person and a concrete task makes ownership clear. Crowds can also help."%("called for everyone first" if path[0]==3 else "addressed a person first"))
	elif duty==0 and assigned[0]!=-1: status = "A tool is missing. Reassign the call, then the guide."

func pearls():
	if path.is_empty():
		brief("A sorter flags every real pearl and 1 in 10 imitations. It just rang.","Guess the chance that the flagged pearl is real.","One real pearl for every 40 imitations")
		for i in 3: item("pearl",["20%","50%","90%"][i],"Guess",i)
		return
	var real := 0
	var fake := 0
	for id in path.slice(1):
		if id==0: real = (real+1)%3
		elif id==1: fake = (fake+1)%6
		else:
			real = 0
			fake = 0
	brief("Rebuild the flagged tray from one real pearl and 40 imitations.","Tap either pile to add a flagged pearl. The bell clears the tray.","Real   %d     ·     Imitations   %d     /     All real and 1 in 10 fakes ring"%[real,fake],"Include the one real pearl and four false alarms.")
	item("pearl","Real","%d"%real,real)
	item("pearl","Imitation","%d"%fake,fake)
	item("bell","Clear","Reset tray",0)
	if real==1 and fake==4: finish("Your estimate was %s. Only 1 of 5 flagged pearls was real. The starting mix matters just as much as the detector's accuracy."%["20%","50%","90%"][path[0]])

func breakfast():
	if path.is_empty():
		brief("How soon can you promise breakfast?","Choose a delivery time. You have one pair of hands and a toaster.","Load 1 min     ·     Automatic toast 3 min     ·     Tea 2 min     ·     Plate 1 min")
		for i in 3: item("clock",["4 min","5 min","7 min"][i],"Promise",i)
		return
	var clock := 0
	var toast := -1
	var tea_ready := false
	var served := false
	var message := ""
	for id in path.slice(1):
		if clock>5 or id==3:
			clock = 0
			toast = -1
			tea_ready = false
			message = ""
		if id==0:
			clock += 1
			toast = clock+3
		if id==1:
			clock += 2
			tea_ready = true
		if id==2:
			if toast!=-1 and tea_ready:
				clock = maxi(toast,clock)+1
				served = clock==5
			else: message = "You need both tea and toast."
	brief("Serve the full breakfast in five minutes.","Start tasks in order. Plating waits for the toaster. The clock restarts the kitchen.","%d min     ·     %s     ·     %s"%[clock,"Toast ready at %d"%toast if toast!=-1 else "Toaster idle","Tea ready" if tea_ready else "Tea missing"],"Load the toaster first. Brew tea while it runs, then plate.")
	if clock>5: status = "Late by %d min. The next task starts a fresh morning."%(clock-5)
	elif message!="": status += "   "+message
	item("cake","Toast","1 + 3 auto",2)
	item("tea","Tea","2 minutes",0)
	item("plate","Plate","1 minute",0)
	item("clock","Restart","0 min",0)
	if served: finish("You promised %d minutes. Five was possible with overlap and no delays. Planning fallacy is the tendency to underestimate completion times. Check past mornings before promising the best case."%[4,5,7][path[0]])

func transit():
	if path.is_empty():
		brief("Returned delivery carts have scratched wheels but intact motors.","Choose what to reinforce before tomorrow's run.","Repair bay     /     Six carts made it back")
		item("wheel","Wheels","6 scratched",2)
		item("motor","Motors","0 damaged",0)
		return
	var on := toggles(1)
	var sum := 0
	for i in on: sum += [2,3,4,1][i]
	brief("Find the missing carts. Ten left the depot and six returned.","Combine the call logs that cover every missing cart once. Repeated IDs count twice.","%d / 4 locations selected     ·     Cart IDs 7, 8, 9 and 10"%sum,"The north report covers 7, 8 and 9. Only one report includes cart 10.")
	for i in 4: item("radio",["7 + 8","7 + 8 + 9","7 + 7 + 8 + 9","10"][i],"Marked" if i in on else ["West","North","Relay","East"][i],int(i in on))
	if on==[1,3]: finish("You first reinforced the %s. All four missing carts had failed motors. Only checking the repair bay hid the failures that kept carts from returning."%["wheels","motors"][path[0]])

func casting():
	if path.is_empty():
		brief("Ren writes plays and loves costumes. Which description is more likely?","Cast your vote. Ren was picked at random from the guest book.","A baker may also perform.")
		item("book","Baker","Any baker",0)
		item("book","Baker + actor","Both",1)
		return
	var bakers := 0
	var actors := 0
	for id in path.slice(1):
		if id==0: bakers = (bakers+1)%7
		elif id==1: actors = (actors+1)%5
		else:
			bakers = 0
			actors = 0
	brief("Stamp one bakery pass per baker and one stage pass per performing baker.","Click a stamp to issue a pass. The ledger clears both stacks.","Three only bake, two do both, one only acts.     /     Bakery  %d     Stage  %d"%[bakers,actors],"Both performers who bake need two passes. Issue five bakery and two stage passes.")
	item("seal","Bakery","+1",0)
	item("seal","Stage","+1",1)
	item("book","Ledger","Clear",0)
	if bakers==5 and actors==2: finish("You picked “%s”. Two guests do both, and both are among the five bakers. Adding a detail can make a story more convincing without making it more probable."%["any baker","baker and actor"][path[0]])

func doors():
	var n := path.size()
	var choice:int = path[0] if n else -1
	var opened := -1
	if n:
		for i in 3:
			if i!=choice and i!=seed_door:
				opened = i
				break
	if n<2:
		brief("A key is behind one door. Pick your door." if n==0 else "The host knew where the key was and opened an empty door.","Click a door to reserve it." if n==0 else "Click your original door to stay, or the other shut door to switch.","The host always opens an unchosen empty door and always offers a switch.")
		for i in 3: item("door","Door %d"%(i+1),"Empty" if i==opened else ("Yours" if i==choice else "Shut"),int(i==opened),-2 if i==opened else i)
		return
	var winners := toggles(2)
	brief("In which key placements would switching win? Mark them all.","Keep your first pick fixed. Each model puts the key behind a different door.","You %s. The key was in door %d.     /     Original pick   %d"%["won" if path[1]==seed_door else "missed",seed_door+1,choice+1],"Switching wins whenever the first pick was empty. Mark the other two placements.")
	for i in 3: item("door","Key in %d"%(i+1),"Switch wins" if i in winners else "Test",int(i in winners))
	if winners.size()==2 and not choice in winners:
		finish("You %s and %s this time. With a uniformly placed key and this host's rules, switching wins in two of three placements. A single outcome cannot tell you the better strategy."%["stayed" if choice==path[1] else "switched","won" if path[1]==seed_door else "lost"])
