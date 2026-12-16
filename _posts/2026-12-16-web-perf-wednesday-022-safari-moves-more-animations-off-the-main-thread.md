---
layout: post
title: "Web-Perf Wednesday 022 – Safari Moves More Animations off the Main Thread"
seo_title: "More Safari Animations Leave the Main Thread"
date: 2026-12-16 12:00:00 +0000
categories:
  - Web Performance
tags:
  - Web-Perf Wednesdays
  - Browsers
  - JavaScript
  - Third Parties
  - DevTools
show_taxonomy: true
meta: "Safari 27.3 moves more animations off the main thread, while Prebid reduces auction cloning and Chromium expands prerendering."
---

There’s been plenty of useful change since last Wednesday, with Safari
accounting for most of it. Safari 27.3 moves more animations off the main
thread without asking developers to rewrite them, and finally gives Web
Inspector network throttling. Prebid has also cut a chunk
of repeated auction work, while Chromium can now include opted-in cross-origin
frames in a prerender. These changes move work, remove it, or make its cost
easier to see, but none is a reason to skip measuring the result on your own
pages.

## Safari Moves More Animations off the Main Thread

[Safari 27.3](https://webkit.org/blog/18661/webkit-features-for-safari-27-3/)
introduces Threaded Animations, a new system that can run more animation work
away from the main thread. Safari already accelerated common animations of
properties such as `transform`, `opacity`, and `filter`, but several less
straightforward cases still ran on the main thread alongside a page’s
JavaScript, style, layout, and input handling.

The new system expands acceleration to `offset` animations, animations whose
`playbackRate` isn’t 1, `cubic-bezier()` easing values outside the 0–1 range,
and animations that use `add` or `accumulate` composition. Safari can also
accelerate an element that combines a scroll-driven animation with a
time-based one. Existing pages get these changes without altering their code.

That last point is both the appeal and the trap. A Safari update may make an
animation smoother, use less power, or keep it updating at 120 Hz while the
main thread is busy, even though the site itself hasn’t changed. If an
animation problem appears to improve after users install Safari 27.3, separate
the browser-version effect from your own releases before closing the ticket or
claiming the win.

Off-main-thread doesn’t mean free, either. The browser still needs to composite
frames, and the page can still ask it to animate too much, cover a large area,
or compete for GPU and memory resources. An animation becoming eligible for a
faster execution route tells us where it may run; it doesn’t tell us how much
the device has to draw, how stable the frame rate is, or whether the motion
helps the user.

For teams with animation-heavy interfaces, the useful test is a before-and-
after comparison on the same Safari device and the same interaction. Record
frame rate, main-thread activity, and power or thermal behaviour where those
are important, then repeat the journey while the page is doing realistic work.
A quiet demo can make almost any animation look good; checkout, search, or a
busy application view is where the new scheduling has to earn its keep.

This is also a good reason to keep browser version alongside performance data.
A [field-data review](/consultancy/) can show whether an apparent improvement
lines up with Safari 27.3 adoption, while a [performance audit](/performance-audits/)
can test whether the main thread work that remains is still delaying input or
frames. The browser has created more headroom; teams still need to decide what
to spend it on.

## Prebid Clones Less Auction Data

[Prebid 11.56](https://github.com/prebid/Prebid.js/releases/tag/11.56.0)
changes how `makeBidRequests` copies ad-unit data for each bidder. Previously,
it deep-cloned every ad unit and every bidder’s bids, then removed the bids that
didn’t belong to the bidder receiving the copy. The new implementation copies
only ad units that contain a bid for that bidder, and only that bidder’s bids.

The [pull request’s live-site
benchmark](https://github.com/prebid/Prebid.js/pull/16408) used 4× CPU
throttling and found that cloning fell from 120–140 ms to 35–50 ms over a
55-second article journey: about 85 ms saved. That result belongs to one busy
news site, but the scaling problem is clear. Publishers with many bidders
should compare auction CPU time before and after the upgrade, especially on
mid-range mobile hardware, rather than assuming a library update is too small
to reach users.

## Chromium Can Prerender Cross-Origin Frames

[Chrome
159](https://chromestatus.com/release-notes/159#prerendering-cross-origin-iframes)
and [Edge
159](https://learn.microsoft.com/en-us/microsoft-edge/web-platform/release-notes/159#prerendering-cross-origin-iframes)
can now include cross-origin iframes in a prerender when the top-level response
opts in with
`Supports-Loading-Mode: prerender-cross-origin-frames`. Without that header,
the browser waits until activation before loading those frames, which can leave
an otherwise prerendered page waiting for an important embedded application,
payment flow, or other cross-origin component.

The header deserves a narrow rollout. Prerendering does work before the user
commits to visiting, and cross-origin frames add their own network, CPU, and
third-party costs. Start with a journey where the frame is genuinely critical,
check how often the prediction is used, and compare activation time against the
extra work from prerenders that are abandoned. A [team workshop](/workshops/)
can help turn that trade-off into an experiment rather than a site-wide rule.

## Safari’s Inspector Can Finally Throttle the Network

Safari 27.3 also adds [network throttling to Web
Inspector](https://webkit.org/blog/18661/webkit-features-for-safari-27-3/#web-inspector),
so developers can inspect how a page behaves when the connection is slow. This
fills an awkward gap for teams that could reproduce a layout or JavaScript
problem in Safari but had to move elsewhere to apply an ordinary network
constraint.

Throttling is a controlled approximation, not a recording of someone’s mobile
connection, so keep the profile and test conditions with the result. Its value
is repeatability: the same delayed resources, loading states, and race
conditions can now be examined in Safari, using Safari’s own networking and
rendering behaviour. Web Inspector also reports per-element `Layout
Invalidated` events, which should make it easier to connect a change to the
amount of layout work it caused.

## Need Help Testing Safari Performance?

Browser improvements can change a chart without a deployment, and they can
hide as much as they reveal if every Safari version is combined into one line.
I can help separate a browser update from a site change, profile the animation
and main-thread work that remains, and build a repeatable test around the
journey users actually take.

You don’t need to arrive with a diagnosis. A screen recording that judders, a
trace that looks different in Safari, or a metric that moved without an obvious
release is enough to begin. If you’d like a second pair of eyes on it, [get in
touch](/contact/).

{% include web-perf-wednesdays.md %}
