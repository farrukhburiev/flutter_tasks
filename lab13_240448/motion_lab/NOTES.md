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

## Part 4 · Hero, Material motion and animated lists

What was built: Hero grid with labels, rounded corners kept in flight (same `ClipRRect` +
`borderRadius` on both routes) and a second `title-$i` Hero wrapped in a transparent `Material`
(T12). In the pre-canned demo, the app bar opens a three-step onboarding with
`SharedAxisTransition` (horizontal, Back slides the other way) and a dialog via `showModal` +
`FadeScaleTransitionConfiguration` (T13) — together with `FadeThroughTransition` and
`OpenContainer` that is all the Material motion patterns. The cart icon in the Animated list demo
opens the shopping list (T14).

**T14 — the same screen with `AnimatedGrid` (grid icon in the app bar).** What changed in the
code: a second key, `GlobalKey<AnimatedGridState>`, because `AnimatedListState` and
`AnimatedGridState` only share a private base class, so every `insertItem` / `removeItem` call
goes to whichever one is on screen; `AnimatedGrid` needs a `gridDelegate`
(`SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 2.4)`);
`itemBuilder`, `initialItemCount` and the insert/remove API are otherwise identical. Visible
difference: in a grid the `SizeTransition` only shrinks inside its cell, the remaining cells do
not slide smoothly into the gap — they jump to their new cell when the removal ends.

**Two Heroes on the same screen with the same tag.** Nothing happens while the screen is shown;
the error appears the moment a navigation starts (push or pop), when the `HeroController`
collects the heroes for the flight:
`There are multiple heroes that share the same tag within a subtree.`

**Why does `removeItem` need a builder?** The item is already gone from `_items`, so the
`itemBuilder` can no longer build it, but `AnimatedList` must keep *something* on screen for the
300 ms while it animates out. The builder gives it a widget built from the removed value (here:
the same tile, without its delete button, showing "removing…").

**`FadeThroughTransition` or `SharedAxisTransition`?** `SharedAxisTransition` tells the user that
the two screens are next to each other in space (step 1 → step 2 slides along the x axis). I use
it for the onboarding steps; `FadeThroughTransition` is for screens with no spatial relation —
the Inbox / Starred tabs of the bottom navigation bar.

## Part 5 · Custom and designer-made animations

What was built: `WavePainter` (sample), `RingPainter` in `lib/widgets/ring_painter.dart` animated
to 0.75 with `TweenAnimationBuilder<double>` + `Curves.easeOutCubic` and the percentage in the
middle (tap the ring to change target) (T16); `DotsPainter` — three dots, dot *i* radius from
`sin((progress + i / 3) · 2π)`, driven by the **same** repeating controller as the wave (T17);
a Lottie like button — tap plays forward, second tap plays it in reverse (T18); a Rive file with
its state machine attached in `onInit` via `StateMachineController.fromArtboard`, and
`findInput('Trigger 1')` fired from a Flutter button (T19). Tests: `RingPainter.shouldRepaint`
unit test and `CustomDemo` widget test (T20), plus a Lottie parsing test in
`test/designer_assets_test.dart`.

### Asset sources and licences

| File | What | Source | Licence |
|---|---|---|---|
| `assets/lottie/like.json` | "play and like it" heart animation (like button, T18) | LottieFiles community animation, taken from the official `lottie` Flutter package example: https://github.com/xvrh/lottie-flutter/blob/master/example/assets/lottiefiles/play_and_like_it.json | Lottie Simple License (free LottieFiles animation); redistributed in the MIT-licensed lottie-flutter repo |
| `assets/lottie/success.json` | "check pop" success tick (sample 5.2) | LottieFiles community animation, same repo: https://github.com/xvrh/lottie-flutter/blob/master/example/assets/lottiefiles/check_pop.json | Lottie Simple License; MIT-licensed repo |
| `assets/rive/little_machine.riv` | "little machine" with `State Machine 1` and trigger input `Trigger 1` (T19) | Rive community example shipped in the official Rive Flutter runtime: https://github.com/rive-app/rive-flutter/blob/master/example/assets/little_machine.riv | MIT (rive-flutter repository licence) |

**Remove `super(repaint: progress)`.** The wave stops moving (and so do the dots if their
painter loses it too): nothing tells the render object to repaint when the controller ticks, and
no widget is rebuilt either, so `paint` is never called again. Making `shouldRepaint` return
`true` does not help, because `shouldRepaint` is only asked when the widget is *rebuilt* with a
new painter object — animation frames never rebuild `CustomPaint`, so it is never called.

**`fr`, `ip`, `op` of my Lottie file.** `like.json`: `fr = 25`, `ip = 0`, `op = 77` →
(77 − 0) / 25 = **3.08 s**, and `composition.duration` is exactly 3080 ms (checked in a test).
`success.json`: `fr = 60`, `ip = 0`, `op = 43` → 43 / 60 ≈ 0.72 s.

**One thing a Rive state machine can do that a Lottie file cannot.** It reacts to input at run
time: inputs (bool / number / trigger) and pointer events move it between states with blended
transitions, so the same file is an interactive widget (here: `Trigger 1` from a Flutter button).
A Lottie file is a single fixed timeline that you can only play, reverse, seek or loop.

**When is a `CustomPainter` better than a Lottie file?** When the drawing depends on data or the
theme: a progress ring whose sweep comes from a value, a chart, a wave in the app's
`colorScheme.primary` that switches with dark mode. It costs no asset bytes and no parsing,
scales to any size, and is easy to change in code. Lottie is better for illustrative motion a
designer drew (characters, complex easing) that would be tedious to code by hand.

## Checkpoint questions

**1. One frame of the explicit demo, from screen refresh to rotated logo.**
1. The engine's vsync signal reaches `SchedulerBinding.handleBeginFrame`, which calls every
   active **`Ticker`**. The ticker was created by `SingleTickerProviderStateMixin.createTicker`
   when `AnimationController(vsync: this)` ran — in `lib/demos/explicit_demo.dart`
   (`_ExplicitDemoState`).
2. The ticker calls **`AnimationController._tick(elapsed)`**, which computes the new linear
   `value` (elapsed / 2 s) and notifies its listeners — created in `explicit_demo.dart`.
3. **`CurvedAnimation`** (`_turns`, also created in `explicit_demo.dart`) is a listener-proxy of
   the controller: when read it returns `Curves.easeInOut.transform(controller.value)`.
4. **`RotationTransition`** (built in `explicit_demo.dart`'s `build`; class from
   `flutter/widgets/transitions.dart`) listens to `_turns`; on notification it rebuilds only
   itself and sets the new rotation on its **`RenderTransform`** render object
   (`flutter/rendering/proxy_box.dart`), which marks itself for paint.
5. In the same frame's `drawFrame`, the pipeline owner paints `RenderTransform` with the new
   matrix around the `FlutterLogo`'s render object, the layer tree goes to the engine and the
   rotated logo appears.

**2. Implicit or explicit.** *Implicit:* `ImplicitDemo` — the box only ever moves between two
states (small / big) when a flag changes, so `AnimatedContainer` with a new end value is all that
is needed and Flutter owns the controller. *Explicit:* `ExplicitDemo` (and the staggered demo) —
I need to start, stop, reverse, repeat and scrub, and drive several properties from one timeline,
so I need the `AnimationController`. Switch from implicit to explicit when you need control over
time (repeat, pause, scrub, react to status) or to coordinate several animations; switch back
when the animation is just "go to this new value".

**3. Tween and Curve.** A `Tween` decides *which values* (maps t ∈ [0, 1] to begin…end); a `Curve`
decides *how t progresses in time* (maps real time fraction to t). For
`Tween<double>(begin: 100, end: 200)` at half the duration: with `Curves.linear` the value is
**150**; with `Curves.easeIn` it is **smaller** (easeIn(0.5) ≈ 0.32 → ≈ 132), because easeIn
starts slowly.

**4. Hero partner / AnimatedList in step.** A `Hero` needs another `Hero` with the **same `tag`**
on the destination route (and the tag must be unique within each route). Without a partner there
is simply no flight — the widget just appears with the page; with duplicate tags on one route the
"multiple heroes that share the same tag" assertion is thrown when navigation starts.
`AnimatedList` needs every change to the data list to be mirrored by `insertItem` / `removeItem`
with the **same index**, through its `GlobalKey`. If they disagree, the list shows the wrong item
for an index, builds an item that no longer exists, or throws a `RangeError`.

**5. Dispose and vsync.** Every `AnimationController` owns a `Ticker`; disposing stops and frees
it. Without `dispose()` the ticker keeps calling a dead State — the "was disposed with an active
Ticker" error in debug, a leak plus wasted CPU/battery (and possibly `setState() called after
dispose()`) in release. `vsync` is required so the controller only ticks when the screen
actually refreshes and **stops ticking while its route/widget is not visible** (`TickerMode`);
without it, animations on hidden screens would keep running and drain the battery, and the
frame timing would not be in sync with the display.

## Not done by me

- **Part 6 (Firebase, T21–T22)** is in `../firebase_check`: own Firebase project
  `firebase-check-240448` (ID `fir-check-240448`), Android + Web apps registered with
  `flutterfire configure`, `Firebase.initializeApp` before `runApp`. The two screenshots
  (console → Project settings → Your apps, and the running app) still have to be taken by the
  student and committed in `firebase_check/screenshots/`.
- **Screen recording** (under 60 s) has to be recorded on a device.
- Stretch goals were not attempted.
