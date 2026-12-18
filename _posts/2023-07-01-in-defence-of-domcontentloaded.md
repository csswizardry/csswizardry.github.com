---
layout: post
title: "In Defence of DOM­Content­Loaded"
seo_title: "What Does DOMContentLoaded Actually Measure?"
date: 2023-07-01 00:01:19
categories:
  - Web Performance
tags:
  - Measurement
  - Browser APIs
  - RUM
show_taxonomy: true
meta: "DOMContentLoaded still tells us something useful about a slow page. Use Navigation Timing to narrow down what the browser was doing before the event fired."
reading-time: 10
faq:
  - question: "What is DOMContentLoaded?"
    answer: "The browser fires DOMContentLoaded after it has parsed the HTML and processed the deferred scripts."
  - question: "Is DOMContentLoaded useful?"
    answer: "DOMContentLoaded can help diagnose delays on pages that rely on deferred JavaScript. To find out when a feature is usable, record that milestone in the application."
main: "/wp-content/uploads/2023/07/domcontentloaded-main.png"
last_modified_at: 2026-12-18T12:17:59+00:00
---

Honestly, I started writing this article for no real reason, and somewhat
without context, in December 2022 — over half a year ago! But, I left it in
`_drafts/` until today, when a genuinely compelling scenario came up that gives
real opportunity for explanation. It no longer feels like
trivia-for-the-sake-of-it thanks to a recent client project.

I never thought I’d write an article in defence of `DOMContentLoaded`, but here
it is…

_**Want actionable timings and not just trivia?** [Explore my consultancy
services](/consultancy/)._

{% include promo.html %}

For many, many years now, performance engineers have been making a concerted
effort to move away from technical metrics such as `Load`, and toward more
user-facing, UX metrics such as [Speed
Index](https://developer.chrome.com/en/docs/lighthouse/performance/speed-index/)
or [Largest Contentful
Paint](https://developer.chrome.com/docs/lighthouse/performance/lighthouse-largest-contentful-paint/).
However, as an internal benchmark, there are compelling reasons why some of you
may actually want to keep tracking these ‘outdated’ metrics…

## Measure the User Experience

The problem with using diagnostic metrics like `Load` or `DOMContentLoaded` to
measure site-speed is that it has no bearing on how a user might actually
experience your site. Sure, if you have `Load` times of 18 seconds, your site
probably isn’t very fast, but a good `Load` time doesn’t mean your site is
necessarily very fast, either.

<figure>
<img src="{{ site.cloudinary }}/wp-content/uploads/2023/06/dcl.gif" alt="" width="904" height="680">
<figcaption>Which do you think provides the better user experience?</figcaption>
</figure>

In the comparison above, which do you think provides the better user experience?
I’m willing to bet you’d all say B, right? But, based on `DOMContentLoaded`,
A is actually over 11s faster!

`Load` and `DOMContentLoaded` are internal browser events — your users have no
idea what a `Load` time even is. I bet half of your colleagues don’t either. As
metrics themselves, they have little to no reflection on the real user
experience, which is exactly why we’ve moved away from them in the first
place — they’re a poor proxy for UX as they’re not emitted when anything useful to
the user happens.

Or are they…?

## Technically Meaningful

Not all metrics _need_ to be user-centric. I’m willing to bet you still [monitor
TTFB](/2019/08/time-to-first-byte-what-it-is-and-why-it-matters/), even though
you know your customers will have no concept of a first byte whatsoever. This is
because some metrics are still useful to developers. TTFB is a good measure of
your server response times and general back-end health, and issues here may have
knock-on effects later down the line (namely with Largest Contentful Paint).

Equally, both `DOMContentLoaded` and `Load` aren’t just meaningless browser
events, and once you understand what they actually signify, you can get some
real insights as to your site’s runtime behaviour from each of them. Diagnostic
metrics such as these can highlight bottlenecks, and how they might ultimately
impact the user experience in other ways, even if not directly.

This is particularly true in the case of `DOMContentLoaded`.

{% include cross-sell.html %}

## What Does It Actually Mean?

**[The `DOMContentLoaded`
event](https://developer.mozilla.org/en-US/docs/Web/API/Document/DOMContentLoaded_event)
fires after the browser has parsed the HTML and processed the deferred scripts.**

Therefore, anyone leaning heavily on `defer` — or frameworks that utilise
it — should immediately see the significance of this metric.

If you aren’t (able to) monitoring custom metrics around your application’s
interactivity, hydration state, etc., then `DOMContentLoaded` immediately
becomes a very useful proxy. Knowing when your main bundles have run is great
insight in lieu of more forensic runtime data, and it’s something I look at with
any client that leans heavily on (frameworks that lean heavily on) `defer` or
`type=module`.

<small>This includes classic scripts marked `defer` and module scripts, which
are deferred by default. The event alone can’t tell you whether the scripts
ran successfully or whether the application is ready.</small>

## Putting It to Use

In 2023, I was working with a client who was using [Nuxt](https://nuxt.com/)
and had their client-side JavaScript split into an eyewatering 121 `defer`red
files:

<figure>
  <img src="{{ site.cloudinary }}/wp-content/uploads/2023/06/defer-waterfall-abridged.png" alt="" width="930" height="522" loading="lazy">
  <figcaption><a href="/wp-content/uploads/2023/06/defer-waterfall-full.png">View unabridged.</a></figcaption>
</figure>

Above, the vertical pink line at 12.201s signifies the `DOMContentLoaded` event.
That’s late! The client didn’t have any [RUM](/sentinel/) or custom monitoring
in place at the time, so beyond Core Web Vitals we didn’t have much visibility into how
the site performed in the wild.

In 2023, [First Input Delay](https://web.dev/fid/) was the Core Web Vital for
interaction responsiveness. [Interaction to Next Paint](https://web.dev/articles/inp)
has since replaced it. Both measure what happens when a user interacts with the
page. My question here was <q>with 121 `defer`red files, when is there something
to actually interact with?!</q> To see what was happening for real users, we
had two sources of field data for `DOMContentLoaded`…

### Chrome User Experience Report (CrUX)

<figure>
  <img src="{{ site.cloudinary }}/wp-content/uploads/2023/06/defer-crux-dashboard.png" alt="" width="1800" height="1360" loading="lazy">
  <figcaption>Things got a lot worse between March and April 2023</figcaption>
</figure>

The [CrUX Dashboard](https://developer.chrome.com/docs/crux/dashboard/) showed
`DOMContentLoaded` timings for the client’s origin. In that 2023 snapshot,
almost 90% of Chrome visits reached `DOMContentLoaded` after 1.5s, and almost
half took over 3.5s.

<figure>
  <img src="{{ site.cloudinary }}/wp-content/uploads/2023/06/treo-dcl.png" alt="" width="1500" height="534" loading="lazy">
  <figcaption>75% of Chrome visits reached <code>DOMContentLoaded</code> within
4.7s in May 2023.</figcaption>
</figure>

It would also seem that [Treo](https://treo.sh/) (which is a truly amazing tool)
surfaces `DOMContentLoaded` data [for a given
origin](https://treo.sh/sitespeed/csswizardry.com?metrics=dcl%2Col).

### Google Analytics

[Universal Analytics](https://support.google.com/analytics/answer/11583528?hl=en)
also surfaced `DOMContentLoaded` timings in 2023. This gave us data from
outside Chrome too, although in much coarser buckets:

<figure>
  <img src="{{ site.cloudinary }}/wp-content/uploads/2023/06/defer-google-analytics.png" alt="" width="1726" height="535" loading="lazy">
  <figcaption>Huge and non-linear buckets make interrogating the data much more difficult.</figcaption>
</figure>

After a bit of adding up (<kbd>2.15 + 10.26 + 45.28 + 25.68 + 13.07</kbd>
= <samp>96.44</samp>), we see that the 95th percentile of `DOMContentLoaded`
events for the same time period (May 2023) is somewhere between five and 10
seconds. Not massively helpful, but an insight nonetheless, and at least shows
us that the lab-based 12s is unlikely to be felt by anyone other than extreme
outliers in the field.

Takeaways here are:

1. In the CrUX snapshot, **only 11% of Chrome visits reached
   `DOMContentLoaded` within 1.5s**.
2. In the Universal Analytics sample, **3.56% of measured visits took over 10s
   to reach `DOMContentLoaded`**.

<small>Given that the `DOMContentLoaded` event fires after the last of our
`defer`red files has run, there’s every possibility that key functionality from
any preceding files has already become available, but that’s not something we
have any visibility over without looking into custom monitoring, which is
exactly the situation we’re in here. Remember, this is still a proxy metric — just
a much more useful one than you may have realised.</small>

## Digging Deeper: The Navigation Timing API

If we want to capture this data more deliberately ourselves, we need to lean on
the [Navigation Timing
API](https://developer.mozilla.org/en-US/docs/Web/API/Performance_API/Navigation_timing),
which gives us access to a suite of milestone timings, many of which you may
have heard of before.

Navigation Timing gives us two timestamps for `DOMContentLoaded`:

1. **`domContentLoadedEventStart`** records when the browser starts dispatching
   the event, after any deferred scripts it was waiting for.
2. **`domContentLoadedEventEnd`** records when the browser finishes dispatching
   the event, including the synchronous work done by its listeners.

Run this after the page has loaded so both timestamps are available. These
values are already in milliseconds from the start of navigation:

```js
const [navigation] = performance.getEntriesByType('navigation');

console.log('DOMContentLoaded:', navigation.domContentLoadedEventStart, 'ms');
console.log('DOMContentLoaded dispatch:',
  navigation.domContentLoadedEventEnd - navigation.domContentLoadedEventStart, 'ms');
```

And of course, we should be very used to seeing `DOMContentLoaded` at the bottom
of DevTools’ _Network_ panel:

<figure>
  <img src="{{ site.cloudinary }}/wp-content/uploads/2023/06/devtools-dcl.png" alt="" width="1500" height="813" loading="lazy">
  <figcaption>They’re some satisfying numbers.</figcaption>
</figure>

## Even More Insights

`DOMContentLoaded` gives us the end of this part of the load. To see how much
of the time came after parsing, there’s another marker in the waterfall.

<figure>
  <img src="{{ site.cloudinary }}/wp-content/uploads/2023/06/defer-waterfall-minimal.png" alt="" width="930" height="522" loading="lazy">
  <figcaption><a href="/wp-content/uploads/2023/06/defer-waterfall-full.png">View unabridged.</a></figcaption>
</figure>

In the above waterfall, which is the same one from earlier, only even shorter,
we still have the vertical pink line around 12s, which is `DOMContentLoaded`,
but we also have a vertical sort-of yellow line around 3.5s (actually, it’s at
3.52s exactly). That’s `domInteractive`, the point at which the browser has
finished parsing the HTML and running the scripts that block the parser.
It can now run deferred scripts as they become ready.

One very important thing to note is that the browser recorded `domInteractive`
long before it dispatched the request for file 133. Immediately this tells
us that the delta between `domInteractive` and `DOMContentLoaded` includes code
execution **and any remaining fetch**.

The browser can fetch these files in parallel. It still runs deferred classic
scripts in document order, so a later file can arrive first and wait its turn.

This measures the time between the end of parsing and the start of
`DOMContentLoaded`:

```js
const [navigation] = performance.getEntriesByType('navigation');

console.log(navigation.domContentLoadedEventStart - navigation.domInteractive);
```

This demo below contains:

1. A slow-to-load, fast-to-run `defer`red JavaScript file.
2. A fast-to-load, slow-to-run inline script set to run at `DOMContentLoaded`.
3. Logging that out to the console at the `Load` event.

```html
<!-- [1] -->
<script src="https://slowfil.es/file?type=js&delay=2000" defer></script>

<!-- [2] -->
<script>
  window.addEventListener('DOMContentLoaded', (event) => {

    // Hang the browser for 1s at the `DOMContentLoaded` event.
    function wait(ms) {
      var start = Date.now(),
      now = start;
      while (now - start < ms) {
        now = Date.now();
      }
    }

    wait(1000);

  });
</script>

<!-- [3] -->
<script>
  window.addEventListener('load', () => {
    const [navigation] = performance.getEntriesByType('navigation');
    const {
      domInteractive,
      domContentLoadedEventStart,
      domContentLoadedEventEnd,
    } = navigation;

    console.log('HTML parsed:', domInteractive, 'ms');
    console.log('DOMContentLoaded:', domContentLoadedEventStart, 'ms');
    console.log('From parsing to DOMContentLoaded:',
      domContentLoadedEventStart - domInteractive, 'ms');
    console.log('DOMContentLoaded dispatch:',
      domContentLoadedEventEnd - domContentLoadedEventStart, 'ms');
  });
</script>
```

In one run, the console showed these times, rounded to the nearest millisecond:

```text
HTML parsed: 24 ms
DOMContentLoaded: 2201 ms
From parsing to DOMContentLoaded: 2177 ms
DOMContentLoaded dispatch: 1000 ms
```

The one-second wait in the listener shows up in the dispatch time.

{% include promo.html %}

## A Better Way?

This is all genuinely exciting and interesting to me, but we’re running into
issues already:

* `DOMContentLoaded` is a proxy for when all your `defer`red JavaScript has run,
  but it doesn’t notify you if things ran successfully, or highlight any key
  milestones as functionality is constantly becoming available for the duration.
* The gap from `domInteractive` to `DOMContentLoaded` can include fetching and
  execution. Use the waterfall or a performance trace to see where the time went.
* If you’re capturing these technical timings, you might as well use the User
  Timing API.

I want to expand on the last point.

If we’re going to go to the effort of measuring Navigation Timing events, we
might as well use the much more useful [User Timing
API](https://developer.mozilla.org/en-US/docs/Web/API/Performance_API/User_timing).
With this, we can emit high-resolution timestamps at arbitrary points in our
application’s lifecycle, so instead of proxying availability via a Navigation
Timing, we can drop, for example, `performance.mark('app booted')` in our code.
In fact, [this is what Next.js
does](https://nextjs.org/docs/pages/building-your-application/optimizing/analytics#custom-metrics)
to let you know when the app has hydrated, and how long it took. These User
Timings automatically appear in the _Performance_ panel:

<figure>
  <img src="{{ site.cloudinary }}/wp-content/uploads/2023/06/devtools-user-timing.png" alt="" width="1500" height="813" loading="lazy">
  <figcaption></figcaption>
</figure>

I use `performance.mark()` and `performance.measure()` in [a few places on this
site](https://github.com/csswizardry/csswizardry.github.com/blob/515d5428c1c816a86064739d1a74d77032d520af/_includes/head.html#L115-L118),
chiefly to monitor how long it takes to parse the `<head>` and its CSS.

The User Timing API is far more suited to this kind of monitoring than something
like `DOMContentLoaded` — I would only look at `DOMContentLoaded` if we don’t yet
have appropriate metrics in place.

Still, the key and most interesting takeaway for me is that if all we have
access to is `DOMContentLoaded` (or we aren’t already using something more
suitable), then we do actually have some visibility on app state and
availability. If you are using `defer` or `type=module`, then `DOMContentLoaded`
might be more useful to you than you realise.

{% include cross-sell.html %}

## Back to Work

I mentioned previously that the `DOMContentLoaded` event fires once all
`defer`red JavaScript has run, which means that we could potentially be
trickling functionality throughout the entire time between `domInteractive` and
`DOMContentLoaded`.

In my client’s case, however, the site is completely nonfunctional until the
very last file (response 133 in the waterfall) has successfully executed. In
fact, blocking the request for file 133 has the exact same effect as disabling
JavaScript entirely. That made `DOMContentLoaded` a useful proxy for this app.
Getting that last file to run sooner should make the app available sooner, and
`DOMContentLoaded` gives us a way to track the change until we have an app-ready
mark.

### Improving `DOMContentLoaded`

Given that `DOMContentLoaded` marks the point at which all synchronous HTML and
JavaScript has been dealt with, and all `defer`red JavaScript has been fetched
and run, this leaves us many different opportunities to improve the metric: we
could reduce the size of our HTML, we could remove or reduce expensive
synchronous JavaScript, we could inline small scripts to remove any network
cost, and we can reduce the amount of `defer`red JavaScript.

Further, as `DOMContentLoaded` is a milestone timing, any time we can shave from
preceding timings should be realised later on. For example, all things being
equal, a 500ms improvement in TTFB will yield a 500ms improvement in subsequent
milestones, such as First Contentful Paint or, in our case, `DOMContentLoaded`.

However, _in our_ case, the delta between `domInteractive` and
`DOMContentLoaded` was 8.681s, or about 70%. And while their TTFB certainly does
need improvement, I don’t think it would be the most effective place to spend
time while tackling this particular problem.

Almost all of that 8.7s was lost to queuing and fetching that sheer number of
bundles. Not necessarily the size of the bundles — just the sheer quantity of
files that need scheduling, and which each carry their own latency cost.

My advice in this case is to tweak their build to output maybe 8–10 bundles and
record the same waterfall again. That gives us a way to see whether fewer
requests bring the last bundle forward while still balancing bundle size and
caching.

With that done, we should be able to improve `DOMContentLoaded`, thus having
a noticeable impact on functionality and therefore customer experience.

`DOMContentLoaded` has proved to be a very, very useful metric for us.
