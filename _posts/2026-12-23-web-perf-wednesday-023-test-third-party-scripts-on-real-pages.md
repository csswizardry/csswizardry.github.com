---
layout: post
title: "Web-Perf Wednesday 023 – Test Third-Party Scripts on Real Pages"
seo_title: "Test Third-Party Scripts on Real Pages"
date: 2026-12-23 12:00:00 +0000
categories:
  - Web Performance
tags:
  - Web-Perf Wednesdays
  - Browsers
  - JavaScript
  - Third Parties
  - DevTools
show_taxonomy: true
meta: "TalksMedia shows why third-party scripts need testing on the publisher pages where they run; Prebid and Safari provide practical follow-ups."
---

This week has been busy enough to offer one unusually useful third-party
performance result and several practical follow-ups. TalksMedia has shown how
it tests candidate advertising scripts on the publisher pages where they’ll
actually run, then backed the work with lab and field data. Prebid has already
followed its earlier yielding work with another fix, while WebKit is bringing
native lazy loading to media and correcting a cross-tab back/forward
cache failure. The common thread is context: an improvement needs to survive
the page, browser, and competing work around it.

## Test Third-Party Scripts on Real Pages

TalksMedia supplies publishers with a third-party script that coordinates
Prebid.js, Google Publisher Tag, and a video player. Its difficult testing
problem will be familiar to anyone who owns code that runs on other people’s
sites: a clean demo can’t reproduce every publisher’s CSS, scripts, device
mix, or auction setup, while releasing each experiment to production is a
rather expensive way to find out what it breaks.

The team’s [new case
study](https://developer.chrome.com/blog/talksmedia-devtools-agents-script-yield/)
describes using Chrome DevTools for agents to replace its production script
with a local candidate build inside the test browser. The publisher page and
its other resources remain real, but ordinary visitors continue to receive
the published script. The team could then repeat an interaction, record a
trace, inspect layout shifts, and compare the two builds on several sites.

This isn’t a magic clean room. Enabling the network mock disables the page’s
HTTP cache, intercepts every request, and may be bypassed by service workers.
Both sides of a comparison therefore need the same setup, and the browser must
confirm which script it received before anyone trusts the result. That
discipline is more important than the agent: the useful method is substituting
one controlled component while keeping the host page realistic.

One investigation found that Prebid called every bid adapter in one
uninterrupted task. In a narrow test with 17 bidders, desktop Chrome at 4× CPU
throttling, and about six auctions per configuration, yielding between
adapters cut the median loop from 65.0 ms to 24.1 ms. The test showed that the
work could be split into shorter tasks; it did not claim a field INP result.
TalksMedia took the evidence to [Prebid’s public
issue](https://github.com/prebid/Prebid.js/issues/15625), and [Prebid
11.41](https://github.com/prebid/Prebid.js/releases/tag/11.41.0) added the
opt-in `auctionOptions.yield` setting.

Across a matched group of publisher origins, the later results are encouraging.
HTTP Archive data comparing August and December showed TalksMedia’s script
stack using 45.3% less main-thread time on mobile and 58.2% less on desktop.
Median page Total Blocking Time fell by 33.2% and 70.7%, respectively. CrUX
windows ending 19 September and 14 November showed median INP improving by
12.0% on mobile and 8.5% on desktop. Those periods include several releases
and natural traffic changes, so they support the overall direction rather than
attributing every improvement to yielding.

For teams buying or supplying third-party JavaScript, the practical lesson is
to test the integration, not only the bundle. Pick representative host pages,
devices, and user journeys; keep the baseline and candidate conditions equal;
then check responsiveness, layout, network behaviour, and the commercial
signals the script exists to produce. A [third-party performance
review](/consultancy/) can turn that comparison into evidence both suppliers
and site owners can act on.

## Prebid Keeps Yielded Auctions in Order

[Prebid 11.61](https://github.com/prebid/Prebid.js/releases/tag/11.61.0)
corrects a consequence of yielding when two auctions start together. While the
first auction paused between adapters, the second could begin without seeing
the network capacity that the first was about to use.

The [merged fix](https://github.com/prebid/Prebid.js/pull/16630) holds the
second auction until the first has queued all of its network requests,
restoring the ordering used when yielding is disabled. Publishers using
`auctionOptions.yield` should include overlapping initial and refresh auctions
in their upgrade test, then compare request timing, timeouts, and revenue as
well as main-thread tasks. Giving the browser room to respond still has to
leave the auction machinery internally consistent.

## Audio and Video Gain Native Lazy Loading

[Safari Technology Preview
259](https://webkit.org/blog/18688/release-notes-for-safari-technology-preview-259/)
adds `loading="lazy"` support to `<audio>` and `<video>`. Chromium introduced
the same feature in [Chrome
148](https://developer.chrome.com/blog/chrome-148-beta), and WebKit’s work is
a welcome step towards using one declarative hint instead of maintaining an
`IntersectionObserver` loader for each browser.

For off-screen media, lazy loading can defer the poster and media request until
the element approaches the viewport; `preload` still controls how much media
the browser then fetches. Don’t apply it to an above-the-fold video whose
poster is the Largest Contentful Paint candidate. Start below the fold, retain
the existing fallback while support is incomplete, and check the waterfall on
a slow connection before removing custom code.

## Safari Stops One Tab Evicting Another

The same Safari Technology Preview release fixes a case where navigating back
in one tab could evict another tab’s page from the back/forward cache. Returning
to that second tab then caused a full reload instead of the near-instant restore
the user should have received.

Cross-tab behaviour is easy to miss in a single-page test script, yet it can
change return-navigation speed, network traffic, and application state. If a
support report describes an unexpected reload after moving between tabs,
reproduce that sequence in the preview and compare it with the current Safari
release. The fix is preview evidence, not a promise that every user already
has it, but it can separate browser work from an application regression.

## Need Help Testing Third-Party JavaScript?

Third-party performance work gets difficult when the code behaves perfectly
in isolation and poorly on the page that pays for it. I can help build a
repeatable comparison around representative integrations, trace the work that
blocks input or shifts content, and keep consent, auction, and commercial
behaviour in view while the script changes.

You don’t need a polished test harness before we begin. A slow publisher page,
an awkward integration, or a trace that points at someone else’s script is
enough for a [performance audit](/performance-audits/) to start from. If you’d
like a second pair of eyes, [get in touch](/contact/).

{% include web-perf-wednesdays.md %}
