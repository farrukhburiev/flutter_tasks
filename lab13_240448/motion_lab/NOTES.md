# Lab 13 · Motion Lab — notes

Student: 240448

Run: `flutter run`. Test: `flutter test` (no phone needed). Every demo is on the home list,
numbered by its type from T2.

## Part 1 · Setup and the ten types

**First question of the decision tree on docs.flutter.dev/ui/animations.**
"Is the animation more like a drawing?" — i.e. is it something a designer drew (vector
animation, think Lottie / Rive) rather than a widget changing. If not, the tree goes on to
"does the value change on its own / do you need to control it?", which separates implicit
(`AnimatedFoo`, `TweenAnimationBuilder`) from explicit (`AnimationController` + `FooTransition`).

**Which three rows of T2 are really uses of a controller although you may never create one?**
- **3 · Pre-canned** (`OpenContainer`, `PageTransitionSwitcher`) — the package owns the controller.
- **8 · Shared element** (`Hero`) — the flight is driven by the route's transition animation,
  i.e. the `AnimationController` that `MaterialPageRoute` creates.
- **10 · Animated list** (`AnimatedList`) — every `insertItem` / `removeItem` creates a
  controller inside `AnimatedListState`.

(Implicit widgets also use a controller internally, in `ImplicitlyAnimatedWidgetState`, but you
never see it.)

**With `timeDilation = 5.0`, which built-in animation that I did not write became slow?**
The page transition of `MaterialPageRoute` when a demo is pushed and popped (the
slide/zoom between home list and demo), plus the ink ripple on the `ListTile`.

## Part 2 · Implicit and tween animations

**T4 — what `Curves.easeOutBack` adds.** On the `AnimatedAlign` star it runs slightly *past*
the right edge and then settles back, a small overshoot that makes the move feel springy and
"physical" instead of mechanical.

**T5 — removing the `ValueKey(count)`.** Without the key, `Text('1')` and `Text('2')` have the
same type and no key, so `AnimatedSwitcher` thinks it is the *same* child: it just updates the
text in place and the fade/scale never runs. The key makes each number a new child, so the old
one animates out while the new one animates in.

**Tap the FAB twice quickly while the box is growing.** It does not jump and does not restart
from 100: it turns around smoothly from the size it has right now. An implicit animation always
starts from the *current* animated value, not from the old target.

**`begin: 0` → `begin: 0.5` in the tween demo.** When the screen is opened the logo is drawn at
0.5 and animates to the end (0) on the first build. After that `begin` is ignored: each new end
animates from the current value. `begin` is used only once, on the first build (or when the
`TweenAnimationBuilder` is recreated).

**Which curve goes past its end and comes back?** `elasticOut` (it overshoots and wobbles;
`bounceOut` bounces *under* the end value instead). It is still a tween between two values: the
tween maps t to a value, the curve just returns t > 1 for a moment, so the value briefly goes
beyond `end`.

## Part 3 · Explicit, staggered and physics animations

What was built: Slider scrubbing + Ping-pong (`repeat(reverse: true)`) + live `AnimationStatus`
in the explicit demo (T8); a second staggered screen, opened from the list icon in the staggered
demo's app bar, where five tiles slide in on one controller (T9); a **Drop** button in the physics
demo that runs `GravitySimulation(2.0, 0, 1, 0)` on a second, bounded controller and, on
`completed`, a short `SpringSimulation` so the ball bounces (T10, `TickerProviderStateMixin`).

**Press Repeat, comment out `_controller.dispose()`, go back.** The console shows

```
_ExplicitDemoState#… (ticker active) was disposed with an active Ticker.
_ExplicitDemoState created a Ticker via its SingleTickerProviderStateMixin, but at the time
dispose() was called on the mixin, that Ticker was still active. All Tickers must be disposed
before calling super.dispose().
```

It is thrown from my `super.dispose()` line in `_ExplicitDemoState.dispose` (the mixin's
dispose checks the ticker); the ticker itself was created by `vsync: this` in the
`late final _controller = AnimationController(...)` line.

**`damping: 12` → `damping: 30`.** With 12 the card overshoots the centre and wobbles a few
times; with 30 it glides back without any wobble, a bit more slowly. Critical damping is
2 × √(180 × 1) ≈ **26.8**, so any damping ≥ 26.8 gives no overshoot at all (30 is overdamped).

**Which parts of the staggered animation run at the same time?** Width (0.25–0.6) overlaps
border radius (0.5–0.8) between 0.5 and 0.6, and radius overlaps colour (0.75–1.0) between 0.75
and 0.8. Strictly one after another: opacity `Interval(0.0, 0.25)`, width `Interval(0.25, 0.5)`,
radius `Interval(0.5, 0.75)`, colour `Interval(0.75, 1.0)`.

**Why `AnimatedBuilder` and not `setState` in `addListener`?** `AnimatedBuilder` listens to the
animation itself and rebuilds only its `builder` subtree (the `Opacity` + `Container`) each frame.
`setState` in a listener marks the whole State dirty, so the entire `build` — `Scaffold`,
`AppBar`, FAB, everything — is rebuilt 60 times a second for one moving box.
