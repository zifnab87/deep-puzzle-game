extends SceneTree

const Game = preload("res://gameplay/voyage.gd")
const C = Game.C

func _init():
	var g = Game.new()
	g.start(17)
	var ink = C.make(C.KRAKEN)
	var marlin = C.make(C.BILL)
	assert(g.predict(ink, marlin).damage == 10)
	var spiral = C.make(C.SPIRAL)
	assert(g.predict(C.make(C.TWINS), spiral).damage == 8)
	assert(spiral.depth == 0)
	g.wake = marlin
	g.wake.graft = C.PYRE
	assert(g.predict(ink, C.make(C.SHELL)).damage == 20)
	g.begin_encounter(2)
	g.wake = marlin
	assert(g.predict(ink, C.make(C.SHELL)).damage == 56)
	g.start(23)
	var a = g.cast(0, 1, true)
	assert(a.first and a.perfect and g.helm and g.life == 19)
	assert(g.hand.size() == 5 and g.wake.depth == 1)
	assert(g.predict(spiral, ink).echo)
	g.life = 1
	g.cast(1, 0, true)
	assert(g.phase == "salvage")
	var graft = g.prizes[0]
	assert(g.salvage(0, 2))
	assert(g.deck[2].graft == graft and g.deck[2].depth == 1)
	g.hull = 1
	g.life = 1
	g.hand = [C.make(C.PYRE), C.make(C.BILL)]
	g.cast(0, 1, true)
	assert(g.phase == "lost")
	for style in [0, 1, 2]:
		var victories = 0
		var reached = [0, 0, 0]
		for s in 100:
			g.start(131 * s + 5)
			while g.phase in ["battle", "salvage"]:
				if g.phase == "salvage":
					var index = g.stage if s % 2 == 0 else -1
					assert(g.salvage(0, index))
					continue
				assert(g.hand.size() == 5)
				assert(g.deck.size() == g.hand.size() + g.draw_pile.size() + g.discard.size())
				var best = -9999.0
				var choice = [0, 1, false]
				for i in (5 if style > 0 else 1):
					for j in 5:
						if i == j:
							continue
						var a1 = g.predict(g.hand[i], g.hand[j])
						var a2 = g.predict(g.hand[j], g.hand[i])
						var p1 = score(a1, g)
						var p2 = score(a2, g)
						var steer = style == 2 and g.helm and (p1 - p2 > 4 or a1.perfect or a1.life == 0)
						var value = p1 if steer else 0.65 * p1 + 0.35 * p2
						if value > best:
							choice = [i, j, steer]
							best = value
						if style == 0:
							break
				var expected_a = g.predict(g.hand[choice[0]], g.hand[choice[1]])
				var expected_b = g.predict(g.hand[choice[1]], g.hand[choice[0]])
				var result = g.cast(choice[0], choice[1], choice[2])
				var expected = expected_a if result.first else expected_b
				assert(g.life == expected.life and g.hull == expected.hull and g.wake == expected.wake)
				assert(g.casts < 100)
			if g.phase == "won":
				victories += 1
			reached[g.stage] += 1
		print("Style ", style, " wins ", victories, "/100. Finished by encounter ", reached)
	print("PASS | combinations, grafts, hull costs, forecasts and 300 seeded voyages")
	quit()

func score(outcome, g):
	return mini(outcome.damage, g.life) + 1.45 * outcome.change + 1.5 * (outcome.rot - g.rot) + (9 if outcome.life == 0 else 0) - (100 if outcome.hull <= 0 else 0)
