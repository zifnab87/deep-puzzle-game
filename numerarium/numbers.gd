extends RefCounted

# Clockwise, starting on the left of the north wall.
const HEAD = {
	"prime":["Primes", "Exactly two divisors", "Only 1 and the number itself divide it. The first prime is 2."],
	"tri":["Triangular", "1 + 2 + … + k", "Arrange dots in equal steps, starting at one and adding one more per row."],
	"sq":["Squares", "k × k", "Equal rows and columns. For example, 4 rows of 4 make 16."],
	"cube":["Cubes", "k × k × k", "Stack identical squares as high as they are wide. Three layers of 9 make 27."],
	"pronic":["Pronic", "k × (k + 1)", "Multiply neighboring positive integers. A 3 by 4 rectangle gives 12."],
	"pent":["Pentagonal", "k × (3k − 1) / 2", "Start at 1. Add 4, then 7, then 10. Each new rim adds three more dots than the last."],
	"two":["Powers of 2", "Double from 1", "Start with 1 (two to the power zero). Double repeatedly to reach 2, 4, 8 and beyond."],
	"fibo":["Fibonacci", "Add the last two", "Start with 1 and 1. Add the previous pair for each new term. The next three are 2, 3 and 5."],
	"perfect":["Perfect", "Divisor sum = number", "Add every positive divisor below the number. For 6 that is 1 + 2 + 3 = 6."],
	"semi":["Semiprimes", "2 prime factors", "Multiply exactly two primes, allowing repeats. Both 3 × 3 and 2 × 7 qualify."],
	"triprime":["3-almost primes", "3 prime factors", "Multiply exactly three primes, counting repeats. For example, 2 × 2 × 3 gives 12."],
	"abundant":["Abundant", "Divisor sum > number", "Add the positive divisors below the number. Their sum must exceed the number itself."],
	"four":["4 prime factors","Count repeats","Break it into exactly four primes. For instance, 16 = 2 × 2 × 2 × 2."],
	"five":["5 prime factors","Count repeats","Multiply exactly five primes. Start with five twos to get 32."],
	"six":["6+ prime factors","Count repeats","Six or more prime factors. Count each prime every time it appears."],
	"lucas":["Lucas","Start at 2 and 1","Like Fibonacci, add the previous two. Begin at 2 and 1 to get 3, 4, 7, 11 …"],
	"cat":["Catalan","Ways to pair","Count ways to pair dots around a circle without crossing lines. Four dots give 2 ways, six give 5."],
	"fact":["Factorials","1 × 2 × … × k","Multiply the first few positive integers. 4! = 1 × 2 × 3 × 4 counts ways to order four different objects."],
	"hex":["Hexagonal","k × (2k − 1)","Take every other triangular number starting at 1. Its dots can also form a hexagon."],
	"tet":["Tetrahedral","Add triangles","Build a triangular pyramid. The first three layers contain 1, 3 and 6 dots, for a total of 10."],
	"pyramid":["Square pyramids","Add squares","Add one square layer at a time. The first three give 1 + 4 + 9 = 14."],
	"sphenic":["Sphenic","3 distinct primes","Multiply three different primes. The smallest example is 2 × 3 × 5."],
	"high":["Highly composite","Divisor records","Count all positive divisors, including the number. The count must beat every smaller positive integer."],
	"special":["Constants","π, e, φ and friends","Six fixed values from geometry and growth. Turn the pages below to see what each one measures."]
}

const WALLS = ["North", "East", "South", "West"]
const FIB = [1,2,3,5,8,13,21,34,55,89,144,233,377,610,987,1597]
const LUCAS = [2,1,3,4,7,11,18,29,47,76,123,199,322,521,843,1364]
const CATALAN = [1,2,5,14,42,132,429,1430]
const FACTORIAL = [1,2,6,24,120,720]
const RECORDS = [1,2,4,6,12,24,36,48,60,120,180,240,360,720,840,1260,1680]
const LIMIT := 1900
const SPECIAL := [
	["π","3.14159","Divide the distance around a circle by its diameter."],
	["e","2.71828","At a continuous growth rate of 100% a year, 1 becomes e in one year."],
	["φ","1.61803","The golden ratio. Its square is exactly one more than itself."],
	["τ","6.28319","A full turn in radians. Twice π."],
	["√2","1.41421","The diagonal of a square whose sides have length 1."],
	["√3","1.73205","The distance between opposite corners of a cube with sides of length 1."]
]
const TALES := {
	153:"Cube each digit. 1 + 125 + 27 gives 153 again.",
	1729:"Two pairs of cubes give the same total. 1³ + 12³ = 9³ + 10³.",
	220:"Add the proper divisors of 220 and you get 284. Try it in reverse!",
	284:"Its proper divisors add to 220. The pair are called amicable numbers."
}

static func face(n:int) -> String:
	return SPECIAL[n-LIMIT-1][0] if n>LIMIT else str(n)

static func story(n:int) -> String:
	if n<=LIMIT: return TALES.get(n,"")
	var data:Array = SPECIAL[n-LIMIT-1]
	return "%s ≈ %s    ·    %s"%[data[0],data[1],data[2]]

static func divisors(n:int) -> Array:
	var result := []
	for d in range(1,n/2+1):
		if n%d==0: result.append(d)
	return result

static func total(n:int) -> int:
	var s := 0
	for d in divisors(n): s += d
	return s

static func root(n:int) -> int:
	var r := roundi(sqrt(n))
	return r if r*r==n else 0

static func triangle(n:int) -> int:
	var r := root(8*n+1)
	return (r-1)/2 if r>0 else 0

static func prime(n:int) -> bool:
	if n<2: return false
	for i in range(2,floori(sqrt(n))+1):
		if n%i==0: return false
	return true

static func factors(n:int) -> Array:
	var result := []
	var p := 2
	while p*p<=n:
		while n%p==0:
			result.append(p)
			n /= p
		p += 1
	if n>1: result.append(n)
	return result

static func polygon(k:String,i:int) -> int:
	match k:
		"tri": return i*(i+1)/2
		"sq": return i*i
		"cube": return i*i*i
		"pent": return i*(3*i-1)/2
		"pronic": return i*(i+1)
		"two": return 1<<i
		"hex": return i*(2*i-1)
		"tet": return i*(i+1)*(i+2)/6
		"pyramid": return i*(i+1)*(2*i+1)/6
	return 0

static func term(k:String,n:int) -> int:
	var i := 0 if k=="two" else 1
	while i<=100 and polygon(k,i)<n: i += 1
	return i

static func fits(k:String,n:int) -> bool:
	if n<1 or n>LIMIT+SPECIAL.size(): return false
	if n>LIMIT: return k=="special"
	match k:
		"prime": return prime(n)
		"semi": return factors(n).size()==2
		"triprime": return factors(n).size()==3
		"tri","sq","cube","pent","pronic","two","hex","tet","pyramid": return polygon(k,term(k,n))==n
		"fibo": return n in FIB
		"lucas": return n in LUCAS
		"cat": return n in CATALAN
		"fact": return n in FACTORIAL
		"high": return n in RECORDS
		"four": return factors(n).size()==4
		"five": return factors(n).size()==5
		"six": return factors(n).size()>=6
		"sphenic":
			var f := factors(n)
			return f.size()==3 and f[0]!=f[1] and f[1]!=f[2]
		"perfect": return total(n)==n
		"abundant": return total(n)>n
	return false

static func explain(k:String,n:int) -> String:
	if n>LIMIT: return story(n)
	match k:
		"special": return "%d is a whole number. Look for a symbol here."%n
		"lucas","cat","fact","high":
			var series:Array = {"lucas":LUCAS,"cat":CATALAN,"fact":FACTORIAL,"high":RECORDS}[k]
			var j := series.find(n)
			if j<0: return "%d is outside this sequence. Check its examples in the guide."%n
			if k=="lucas" and j>1: return "%d + %d = %d"%[series[j-2],series[j-1],n]
			if k=="fact": return "%d! = %d"%[j+1,n]
			if k=="high": return "%d sets a record of %d divisors."%[n,divisors(n).size()+1]
			if k=="cat": return "%d dots give %d noncrossing pairings."%[2*(j+1),n]
			return "Lucas starts at 2 and 1."
		"prime","semi","triprime","four","five","six","sphenic":
			if n==1: return "1 has only one divisor and no prime factors."
			if prime(n): return "Only 1 and %d divide %d."%[n,n]
			return "%d = %s   ·   %d prime factors"%[n," × ".join(factors(n)),factors(n).size()]
		"perfect","abundant":
			var s := total(n)
			return "Proper divisors of %d sum to %d   ·   %d %s %d"%[n,s,s,("=" if s==n else ("<" if s<n else ">")),n]
		"fibo":
			if n==1: return "1 starts the sequence   ·   1, 1, 2, 3, 5 …"
			var a := 1
			var b := 1
			while a+b<n:
				var previous := a
				a = b
				b += previous
			if a+b==n: return "%d + %d = %d"%[a,b,n]
			return "The sequence jumps from %d to %d, skipping %d."%[b,a+b,n]
	var i := term(k,n)
	if polygon(k,i)!=n:
		return "%d falls between %d and %d in this family."%[n,polygon(k,i-1),polygon(k,i)]
	match k:
		"sq": return "%d × %d = %d"%[i,i,n]
		"tri": return "%d rows   ·   %d × %d / 2 = %d"%[i,i,i+1,n]
		"cube": return "%d × %d × %d = %d"%[i,i,i,n]
		"pent": return "Pentagon %d   ·   %d × %d / 2 = %d"%[i,i,i*3-1,n]
		"pronic": return "%d × %d = %d"%[i,i+1,n]
		"two": return "2 ^ %d = %d"%[i,n]
		"hex": return "%d × %d = %d"%[i,2*i-1,n]
		"tet": return "%d triangular layers give %d"%[i,n]
		"pyramid": return "%d square layers give %d"%[i,n]
	return ""
