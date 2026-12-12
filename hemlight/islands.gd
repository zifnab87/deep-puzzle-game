extends RefCounted

# Stone is [left, top, width, height]. Arches are [middle, sill, destination].
# A fourth arch field is the height of its power eye.
const ROOMS = [
	{"name":"BELL HARBOR","sky":"385980","hue":"51b4ad",
	"stone":[[0,224,480,60],[154,184,172,40],[193,96,94,18]],
	"doors":[[35,224,1],[445,224,4],[240,96,7]],
	"fixed":0,"note":"FIND THE SPINDLE IN THE WEST"},
	{"name":"WILLOW STEPS","sky":"325979","hue":"7cc293",
	"stone":[[0,216,96,68],[137,180,56,95],[232,148,48,18],[334,184,54,94],[404,216,76,80],[72,64,100,18]],
	"doors":[[445,216,0],[36,216,2],[114,64,3]],
	"fixed":0,"note":"TAP JUMP FOR A SHORTER LEAP"},
	{"name":"SILK NURSERY","sky":"604878","hue":"da8eac",
	"stone":[[0,224,480,64],[284,184,58,40],[168,144,74,16],[42,104,86,16]],
	"doors":[[442,224,1]],"item":[86,104],
	"fixed":0,"note":"CLIMB TO THE LITTLE GOLD SPOOL"},
	{"name":"THE WEST LANTERN","sky":"6d486b","hue":"e8a579",
	"stone":[[0,184,115,96],[174,152,50,16],[310,104,170,92],[310,248,170,35],[310,184,14,66]],
	"doors":[[44,184,1]],"flame":[401,104,152],"moon":[401,248],
	"fixed":0,"note":"SILK THROUGH THE RING FEEDS THE FLAME"},
	{"name":"THE LONG RAIN","sky":"284972","hue":"5b99d3",
	"stone":[[0,224,114,64],[136,184,59,96],[367,96,113,184]],
	"doors":[[40,224,0],[434,96,5,136]],"fixed":0,
	"note":"AT THE TOP OF A JUMP PRESS X"},
	{"name":"GLASS ESTUARY","sky":"345486","hue":"61d7ce",
	"stone":[[0,184,112,96],[140,144,62,136],[226,104,254,79],[226,164,18,98],[244,248,236,36]],
	"doors":[[36,184,4],[431,248,6]],"item":[312,104],
	"fixed":168,"note":"THE WATER KEEPS A SECOND YOU"},
	{"name":"THE EAST LANTERN","sky":"304266","hue":"76b6ee",
	"stone":[[0,232,480,58],[175,88,305,94],[300,182,14,50]],
	"doors":[[40,232,5]],"flame":[387,88,152],"moon":[395,232],
	"fixed":152,"note":"FOLD UP THROUGH STONE. WALK ABOVE IT."},
	{"name":"THE HOLLOW MAST","sky":"465880","hue":"aca9e0",
	"stone":[[0,224,480,58],[107,184,64,40],[194,0,42,174],[236,120,244,54]],
	"doors":[[43,224,0],[428,120,8,152]],
	"fixed":0,"note":"CAST HIGH. DROP LOW. FOLD UP."},
	{"name":"THE HIGH LANTERN","sky":"754067","hue":"e79381",
	"stone":[[0,224,117,60],[139,184,70,100],[257,144,55,18],[343,72,137,76],[343,148,14,106],[357,248,123,36]],
	"doors":[[38,224,7]],"flame":[414,72,112],"moon":[414,248],
	"fixed":0,"note":"STONE REFILLS THE SPINDLE"},
	{"name":"INSIDE THE BELL","sky":"704775","hue":"ebbf78",
	"stone":[[0,224,480,66],[94,184,75,40],[195,0,36,176],[231,112,249,64],[316,0,28,58]],
	"doors":[[42,224,0]],"flame":[420,112,80],"fixed":0,
	"note":"ONE THREAD TO ENTER. ONE TO WAKE."}
]
const ALTARS = [3,6,8]
const SONG = ["LR","LL","RL"]


