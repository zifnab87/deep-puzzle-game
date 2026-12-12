# Deep Puzzle Game

This repository contains four independent Godot 4.7.2 projects. Import a project file in Godot and press **F5**.

| Project | Game |
| --- | --- |
| [Chroma Canon Gestures](chroma-gestures/project.godot) | A 24-room materials workshop and 16 musical gesture lessons. [Play guide](chroma-gestures/README.md). |
| [Hemlight](hemlight/project.godot) | A pixel-art puzzle about sewing a night sky. [Controls](hemlight/README.md) and [research](hemlight/RESEARCH.md). |
| [Hushshell](hushshell/project.godot) | A two-depth exploration puzzle. See [controls and notes](hushshell/README.md). |
| [Tidebound](tidebound/project.godot) | A 3D tabletop deckbuilding prototype. Face three crews in a single voyage. |

## Playing Tidebound

Click an enemy card to aim or use **A / D**. Every hit damages the captain. Meet the targeted card’s break value to stop its attack. The surviving cards attack together.

Choose two cards with the mouse or **1–5**. The first has a 65% chance to rise. The other sinks first. Compare both outcomes, swap the odds with **X**, and press **Space** to cast. **S** spends the helm to guarantee the first Rise. Matching the remaining attack exactly with guard recharges it.

A rising card that matches the last sunken card’s suit repeats its Sink effect. After a duel, take a card or graft its Sink onto another card. **Tab** shows your deck. **Esc** backs out.

[Rules](tidebound/gameplay/) · [3D stage](tidebound/stage/) · [Interface](tidebound/interface/) · [Tests](tidebound/tests/) · [Art notes](tidebound/art/README.md)

This checkpoint has no Tidebound soundtrack yet. Hushshell includes its own audio.
