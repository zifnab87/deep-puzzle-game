extends RefCounted

# Every machine operates on a stream. Parameters are editable in place.
const PARTS = {
	"mine":["Counter","Mints consecutive integers, starting with the number on its casing.",[1,2,0]],
	"ship":["Dispatch","Packs the next number, then checks the corresponding manifest entry.",[]],
	"scale":["Scale","Multiply each number by the selected factor.",[2,3,4,0.5,-1]],
	"shift":["Offset","Add the selected constant to every crate.",[1,-1,2,-2,3,-3]],
	"sum":["Running sum","Keep a total. A new shipment contains the previous total plus the new input.",[]],
	"mix":["Combine","Pair the next A and B crates. A is the first belt you connect.",["+","*","/","-"]],
	"strike":["Sieve","Keep the divisor itself. Reject all larger multiples. Rejected crates flash red.",[2,3,5,7,11,13]],
	"gap":["Difference","Hold the first crate. Then send each new number minus its predecessor.",[]],
	"delay":["Memory","Send the seed once. After that, pass each input along. Useful for closed loops.",[1,0,2,3]],
	"inverse":["Invert","Turn x into 1/x. A zero denominator stalls this belt.",[]],
	"wave":["Alternate","Flip every second sign. The stream starts positive, then negative.",[]],
	"plan":["Policy","Send 0 for the first action or 1 for the second. Copy starts with 0, then echoes the rival's last move.",["First","Second","01 cycle","10 cycle","Copy","Grudge"]],
	"odds":["Mixer","Choose the probability of the first action. Deliver its expected value against either pure reply.",[0.25,0.5,0.75,0.0,1.0,1.0/3.0,2.0/3.0]],
	"north":["Mill A","Reads your decisions. In pure rounds even numbers choose action 0 and odd numbers choose action 1.",[]],
	"south":["Mill B","Reads the other mill's decisions for the same round.",[]],
	"rival":["Rival","This mill uses its own policy. It reacts after a completed round, never before.",[]]
}
const PD = [[3,3],[0,5],[5,0],[1,1]]
const CRANES = [[1,1],[0,4],[4,0],[-2,-2]]
const STAG = [[4,4],[0,2],[2,0],[2,2]]
const EVEN = [[1,-1],[-1,1],[-1,1],[1,-1]]
const LOADED = [[2,-2],[0,0],[0,0],[1,-1]]
const FREE = 18
const RIVAL = [12,15,16,17]
const MIXED = [15,16]
const MATH_TOOLS = ["scale","shift","sum","mix","strike","gap","delay","inverse","wave"]
const LEVELS = [
	["First shift","Ship the first eight even numbers.",[2,4,6,8,10,12,14,16],["scale"],
	"Drag from Counter to a x2 Scale, then drag from Scale to Dispatch. If you already built a direct belt, place Scale on that belt.",
	"Multiplication stretches a sequence. Doubling consecutive integers leaves a gap of two between every pair of outputs."],
	["Staircase","Make a growing stack of triangular numbers.",[1,3,6,10,15,21,28,36],["sum","scale"],
	"The next floor needs one more block than the previous one. Keep a running total.",
	"Floor n adds n blocks. Two opposite staircases fit into an n by (n + 1) rectangle. Each staircase holds n(n + 1)/2 blocks."],
	["Corner pieces","Build squares without a multiplication junction.",[1,4,9,16,25,36,49,64],["shift","scale","sum"],
	"Look at the gaps. Make the odd numbers by doubling and subtracting one. Feed those into a total.",
	"Each new square wraps an odd L around the last one. The first n odd numbers add up to n squared."],
	["Forklift","Multiply each integer by the next one.",[2,6,12,20,30,42,56,72],["mix","shift"],
	"A machine can supply two belts. Feed n directly into Combine and send a second copy through +1. Click Combine to multiply.",
	"A fork copies the same sequence. Combining two branches makes a product of functions. Here n times (n + 1) counts rectangles."],
	["Double take","Recover the staircase without a running total.",[1,3,6,10,15,21,28,36],["scale","mix","shift"],
	"Rebuild n times (n + 1). Click Scale until its factor is 0.5.",
	"A formula can replace memory. Half a rectangle is the same triangular count that your running sum produced."],
	["Two roots","Find a product that vanishes twice, then grows.",[0,0,2,6,12,20,30,42],["shift","mix","scale"],
	"The zeros are at n = 1 and n = 2. Multiply separate branches carrying n - 1 and n - 2.",
	"A product becomes zero whenever either factor is zero. Expanding (n - 1)(n - 2) gives n squared minus 3n plus 2."],
	["Prime quarry","Keep the first eleven primes. Counter starts at 2.",[2,3,5,7,11,13,17,19,23,29,31],["strike","shift"],
	"Use three sieves in series. Set them to 2, 3 and 5. Each keeps its own divisor.",
	"A composite up to 31 has a prime factor at most 5. This line is finite. At 49 it would also need a sieve for 7."],
	["Between primes","Ship the gaps between consecutive primes.",[1,2,2,4,2,4,2,4,6,2],["strike","gap","sum"],
	"Make primes as before. Difference compares two consecutive arrivals and waits for the second.",
	"Except for 2, every prime is odd. Subtracting two odd primes gives an even gap. The gaps vary as the primes arrive."],
	["The seed loop","Grow Fibonacci numbers. Two memories supply the first crates.",[1,1,2,3,5,8,13,21,34,55],["mix","delay"],
	"Use two memories P and Q seeded at 1. P feeds Q and Combine. Q feeds Combine and Dispatch. Combine adds back into P.",
	"The next number is the sum of the last two. The two seed crates get the loop moving. Removing either feedback belt stops the recurrence."],
	["Gold standard","Divide adjacent Fibonacci numbers.",[1,2,1.5,5.0/3.0,8.0/5.0,13.0/8.0,21.0/13.0,34.0/21.0],["mix","delay"],
	"Rebuild the loop. Add a second Combine on division. Feed P first and Q second. Dispatch the quotient.",
	"Adjacent ratios approach the golden ratio. Each new ratio is 1 plus the reciprocal of the last. Its positive fixed point is about 1.618034."],
	["Circle engine","Make the first six alternating estimates of pi.",[4,8.0/3,52.0/15,304.0/105,1052.0/315,10312.0/3465],["scale","shift","inverse","wave","sum"],
	"Double n, subtract one, invert, alternate signs, multiply by four and keep a running sum.",
	"Four times (1 - 1/3 + 1/5 - 1/7 + ...) approaches pi. Even partial sums undershoot and odd ones overshoot. This convergence is very slow."],
	["The cheap shortcut","Find a pair where neither mill gains by switching alone.",[],["plan"],
	"Try both mills on Share first. Check each one's gain from switching alone. Then change both policies.",
	"A Nash equilibrium resists unilateral changes. Both taking earns just one each. Both sharing yields three each but invites a profitable defection."],
	["A long memory","Earn at least 18 each over six rounds against Copy.",[],["plan"],
	"Copy shares first and repeats your previous move. See what happens after a single greedy round.",
	"Copy is tit for tat. Future responses can make cooperation rewarding. Meeting a six-round target alone does not prove equilibrium."],
	["One crane","Share one crane. Each mill needs 12 points in six rounds.",[],["plan","shift"],
	"Two simultaneous lifts jam the crane. Try opposite repeating policies so the two mills take turns.",
	"The two off-diagonal outcomes are pure equilibria. Alternating between them shares their surplus fairly across repeated rounds."],
	["Twin turbines","Run both stable outcomes in one six-round batch. Avoid unstable pairs.",[],["plan","shift"],
	"Both small and both large are stable. Synchronize two alternating policies so they meet on each option.",
	"This coordination game has two pure equilibria. The large project pays more together. The small project is safer if the partner might not join."],
	["Blind auction","Guarantee at least zero against either pure reply.",[],["odds"],
	"Your number sets the probability of choosing Left. Change the mixer until the two expected payoffs coincide.",
	"Matching pennies has no pure equilibrium. Mixing equally makes either opponent reply worth zero in expectation. Predictable alternation would be exploitable."],
	["Loaded auction","Guarantee at least 2/3 against either pure reply.",[],["odds"],
	"Against Left you earn 2p. Against Right you earn 1 - p. Equalize these two values.",
	"The strongest guarantee comes from balancing the two replies. Solving 2p = 1 - p gives p = 1/3. Optimal mixing need not be fifty-fifty."],
	["Trade summit","Use one policy to earn at least 59 across four six-round matches.",[],["plan"],
	"The rivals share, take, copy and hold a grudge. Reset memory between matches. A forgiving response can protect against takers.",
	"A strategy's value depends on opponents and match length. Copy scores 18, 5, 18 and 18 here. One successful tournament does not establish a universal best policy."],
	["Open works","Experiment freely. Place counters, machines and up to two dispatch docks.",[],["mine","scale","shift","sum","mix","strike","gap","delay","inverse","wave","ship"],
	"Split an output by adding another belt. Try drawing loops through seeded memories.",
	""]
]

static func strategic(i:int) -> bool:
	return i>=11 and i<FREE

static func matrix(i:int) -> Array:
	match i:
		13: return CRANES
		14: return STAG
		15: return EVEN
		16: return LOADED
	return PD

static func choices(i:int) -> Array:
	match i:
		13: return ["Wait","Lift"]
		14: return ["Large","Small"]
		15,16: return ["Left","Right"]
	return ["Share","Take"]

static func symbol(k:String,p:int) -> String:
	var vals:Array = PARTS[k][2]
	var v = vals[p] if not vals.is_empty() else 0
	match k:
		"mine": return "%d..."%v
		"scale": return "x"+str(v)
		"shift": return "%+d"%v
		"sum": return "SUM"
		"mix": return "A"+str(v)+"B"
		"strike": return "%%%d"%v
		"gap": return "GAP"
		"delay": return "M"+str(v)
		"inverse": return "1/x"
		"wave": return "+/-"
		"plan": return ["000","111","010","101","COPY","HOLD"][p]
		"odds": return ["25%","50%","75%","0%","100%","1/3","2/3"][p]
		"north": return "A"
		"south": return "B"
		"rival": return "BOT"
	return "OUT"

static func fmt(value:float,precision:=3) -> String:
	if absf(value-roundf(value))<0.0000001: return str(roundi(value))
	return ("%.*f"%[precision,value]).trim_suffix("0").trim_suffix("0").trim_suffix(".")
