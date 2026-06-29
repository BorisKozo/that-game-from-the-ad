# That Game From The Ad

You know the ads. You're scrolling through a video and see a satisfying little
game — balls dropping into a jar, merging into bigger balls, a neat physics
puzzle. You tap install. You open it. It's a match-3 with five energy bars and
a battle pass.

This project exists because that game in the ad never actually existed. So
we're building it.

## What it is

A merge-2, Suika/Watermelon-style physics puzzle game: drop a ball, it falls
into a container, and when two balls of the same rank touch they merge into
the next rank up. Eight ranks in total, each modeled after a real ball —
ping pong, golf, tennis, cannonball, bowling, basketball, beach ball, and a
physio ball at the top. Drop too many and let them pile up past the red line,
and it's game over.

## Tech

Built with [Godot Engine 4.7](https://godotengine.org/) using GDScript.

## Running it

Open `game/project.godot` in the Godot editor and press Play (F5), or run it
directly:

```
tools/Godot_v4.7-stable_win64.exe --path game
```

## Controls

Move the mouse (or touch, on mobile) to aim, click/tap to drop a ball.
