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
