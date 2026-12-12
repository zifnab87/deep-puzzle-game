# Sumworks

A 2D factory game in Godot 4.7. Open [project.godot](project.godot) in Godot and press **F5**. The project includes its own drawn machinery and synthesized sound.

## Start a line

1. Click the gold pad in **First shift** to place a Scale set to ×2.
2. Drag from **Counter** on the left to **Scale**. Watch the numbers arrive. Hover over the Scale to see the last calculation and the start of the predicted batch.
3. Drag from **Scale** to **Dispatch** on the right. The order fills automatically. Choose **Next contract** when it arrives.

The gold **Connect input** and **Connect output** buttons can lay these belts for you in the first contract. If a belt already runs straight to Dispatch, place Scale on that belt to insert it.

## Read the factory

| What you see | What to do |
| --- | --- |
| NO INPUT | Drag from the machine that makes the numbers to the machine that needs them. |
| NO FEED | Trace the grey belt back. Its source produces no crates in this batch. |
| NO BELT or NOT SHIPPED | The machine has no outgoing belt. Drag from it to its destination. |
| NEED B | Connect a second source to Combine. It pairs the next arrivals on A and B in order. |
| A full single input | Drag a new source onto the receiver. This replaces its input. Use **Z** to undo. |
| Red number in the order | Compare that crate with the required value. Every edit starts a new batch, even when the previous batch ended. |

Dragging again **from** a machine copies its output to another belt. Crossing belts stay separate. Placing a processor on a crossing inserts it into the top belt. Combine uses connection order for A and B, which matters for subtraction and division. A policy feeds one mill.

The board has 10 × 6 pads and fits 24 machines including terminals. A Counter sends up to 64 numbers per batch. A batch stops on success, a fault, an idle line or 512 ticks. The simulation compares unrounded numbers with a tolerance of 0.000001. The display rounds for readability. **Restart** runs the same layout again. **Clear** removes the movable parts. Layouts and progress save locally in `user://sumworks_v1.cfg`.

## Controls

| Input | Action |
| --- | --- |
| Click a tool and a pad, or drag from the toolbar | Build. Hold Shift to keep placing the same tool. |
| Click a placed machine or Shift-click | Cycle its setting forward or backward. |
| Right-click | Cancel placement, or remove a belt or machine. |
| Z / R | Undo an edit / restart the batch. |
| Space / right arrow / F | Pause or resume / advance one tick / change speed. |
| Tab / L / H | Contracts / interactive lab / hint. |
| Esc / M / F11 | Close or cancel / mute / fullscreen. |

## Experiments

Open **Contracts** to start any of the three tracks or the open workshop. Use **Lab** to experiment without changing your layout.

- **Production** starts at 01. Build functions in stages. Compare a running total with a geometric construction of [triangular numbers](https://mathworld.wolfram.com/TriangularNumber.html).
- **Number lab** starts at 07. Change the strikes in a [prime sieve](https://mathworld.wolfram.com/SieveofEratosthenes.html), feed two memories back into a [Fibonacci recurrence](https://mathworld.wolfram.com/FibonacciNumber.html), then compare successive estimates of π using the [Gregory series](https://mathworld.wolfram.com/GregorySeries.html).
- **Game theory** starts at 12. Read each box as the row player's payoff followed by the column player's. Try changing one decision while holding the other fixed, compare repeated play in the [prisoner's dilemma](https://plato.stanford.edu/entries/prisoner-dilemma/index.html), and drag the probability marker in the mixing lab. Yale's lectures on [Nash equilibrium](https://oyc.yale.edu/economics/econ-159/lecture-6) and [mixed strategies](https://oyc.yale.edu/economics/econ-159/lecture-9) provide further examples.
- **Open workshop** gives you the number machines and two possible docks. Try making the same sequence two ways and compare the results side by side.

## Verification

Run from the Sumworks directory with Godot on your PATH.

```sh
godot --headless --path . --script res://tests/simulation.gd
godot --headless --path . --script res://tests/play.gd
```

The first test builds every contract and checks numeric results, feedback, strategy scores and wiring. The second runs the game with an isolated in-memory save and simulates mouse actions, including a disconnected first-level chain, replacing its input, undoing the repair and inserting a Scale into a running belt. Run the second command without `--headless` to exercise rendered button hitboxes and capture screenshots in `.godot/`. The test fixtures contain solutions.
