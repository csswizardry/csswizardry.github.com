---
layout: post
title: "Time to First Byte: What It Is and How to Improve It"
seo_title: "What Is TTFB and How Can You Improve It?"
date: 2019-08-08 02:06:56
categories:
  - Web Performance
tags:
  - Measurement
  - Networking
show_taxonomy: true
meta: "What goes into Time to First Byte? Separate server work from network delays and use the Server-Timing header to understand why a browser waits for a response."
reading-time: 6
faq:
  - question: "What is Time to First Byte?"
    answer: "Time to First Byte measures how long it takes from making a request until the first byte of the response arrives back from the server."
  - question: "Why does TTFB matter?"
    answer: "TTFB matters because every downstream task depends on it. A slow first byte delays rendering, resource discovery, and other performance milestones."
  - question: "What causes a slow TTFB?"
    answer: "Slow TTFB can come from network latency, redirects, slow application logic, overloaded infrastructure, or cache misses closer to origin."
  - question: "How can I improve TTFB?"
    answer: "Common improvements include reducing server work, caching more effectively, cutting redirects, using a CDN, and bringing content physically closer to users."
main: "/wp-content/uploads/2019/08/ttfb-main.png"
last_modified_at: 2026-12-16T18:19:32+00:00
---

<p class="c-highlight">Got gaps in your TTFB reports? That might be <a
href="/2026/08/uno-is-underrated/">Unattributed Navigation Overhead</a>.</p>

I’m working on a client project at the moment and, as they’re an ecommerce site,
there are a lot of facets of performance I’m keen to look into for them: load
times are a good start, start render is key for customers who want to see
information quickly (hint: that’s all of them), and client-specific metrics like
<q>how quickly did the key product image load?</q> can all provide valuable
insights.

However, one metric I feel that front-end developers overlook all too quickly is
_Time to First Byte_ (TTFB). This is understandable — forgivable, almost — when you
consider that TTFB begins to move into back-end territory, but if I was to sum
up the problem as succinctly as possible, I’d say:

**While a good TTFB doesn’t necessarily mean you will have a fast website, a bad
TTFB almost certainly guarantees a slow one.**

Even though, as a front-end developer, you might not be in the position to make
improvements to TTFB yourself, it’s important to know that any problems with
a high TTFB will leave you on the back foot, and any efforts you make to
optimises images, clear the critical path, and asynchronously load your webfonts
will all be made in the spirit of playing catchup. That’s not to say that more
front-end oriented optimisations should be forgone, but there is, unfortunately,
an air of  [closing the stable door after the horse has
bolted](https://www.collinsdictionary.com/dictionary/english/to-close-the-stable-door-after-the-horse-has-bolted).
You really want to squish those TTFB bugs as soon as you can.

{% include promo.html %}

## What is TTFB?

<figure>
<img src="/wp-content/uploads/2019/08/screenshot-ttfb.png" alt="" loading="lazy" />
<figcaption>The TTFB timing entry isn’t particularly insightful. <a
href="/wp-content/uploads/2019/08/screenshot-ttfb-full.png">View full
size/quality (375KB)</a></figcaption>
</figure>

TTFB is a little opaque to say the least. It comprises so many different things
that I often think we tend to just gloss over it. A lot of people surmise that
TTFB is merely time spent on the server, but that is only a small fraction of
the true extent of things.

The first — and often most surprising for people to learn — thing that I want to
draw your attention to is that **TTFB counts one whole round trip of latency**.
TTFB isn’t just time spent on the server, it is also the time spent getting from
our device to the sever and back again (carrying, that’s right, the first byte
of data!).

Armed with this knowledge, we can soon understand why TTFB can often increase so
dramatically on mobile. Surely, you’ve wondered before, <q>the server has no
idea that I’m on a mobile device — how can it be increasing its TTFB?!</q> The
reason is because mobile networks are, as a rule, high latency connections. If
your Round Trip Time (RTT) from your phone to a server and back again is, say,
250ms, you’ll immediately see a corresponding increase in TTFB.

If there is one key thing I’m keen for your to take from this post, its is that
**TTFB is affected by latency**.

But what else is TTFB? Strap yourself in; here is a non-exhaustive list
presented in no particular order:

* **Latency:** As above, we’re counting a trip out to and a return trip from the
  server. A trip from a device in London to a server in New York has
  a theoretical best-case speed of 28ms over fibre, but this makes lots of very
  optimistic assumptions. Expect [closer to
  75ms](https://wondernetwork.com/pings/London/New+York).
  * This is why serving your content from a CDN is so important: even in the
    internet age, being geographically closer to your customers is advantageous.
* **Routing:** If you are using a CDN — and you should be! — a customer in Leeds
  might get routed to the [MAN
  datacentre](https://blog.cloudflare.com/manchester-uk-cloudflares-63rd-data-center/)
  only to find that the resource they’re requesting isn’t in that
  [PoP](https://en.wikipedia.org/wiki/Point_of_presence)’s cache. Accordingly,
  they’ll get routed all the way back to your origin server to retrieve it from
  there. If your origin is in, say, Virginia, that’s going to be a large and
  invisible increase in TTFB.
* **Filesystem reads:** The server simply reading static files such as images or
  stylesheets from the filesystem has a cost. It all gets added to your TTFB.
* **Prioritisation:** HTTP/2 has a (re)prioritisation mechanism whereby it may
  choose to [stall lower-priority
  responses](https://github.com/pmeenan/http2priorities#readme) on the server
  while sending higher-priority responses down the wire. H/2 prioritisation
  issues aside, even when H/2 is running smoothly, these expected delays will
  contribute to your TTFB.
* **Application runtime:** It’s kind of obvious really, but the time it takes to
  run your actual application code is going to be a large contributor to your
  TTFB.
* **Database queries:** Pages that require data from a database will incur
  a cost when searching over it. More TTFB.
* **API calls:** If you need to call any APIs (internal or otherwise) in order
  to populate a page, the overhead will be counted in your TTFB.
* **Server-Side Rendering:** The cost of server-rendering a page could be
  trivial, but it will still contribute to your TTFB.
* **Cheap hosting:** Hosting that is optimised for cost over performance usually
  means you’re sharing a server with any number of other websites, so expect
  degraded server performance which could affect your ability to fulfil
  requests, or may simply mean underpowered hardware trying to run your
  application.
* **DDoS or heavy load:** In a similar vein to the previous point, increased
  load with no way of auto-scaling your application will lead to degraded
  performance where you begin to probe the limits of your infrastructure.
* **WAFs and load balancers:** Services such as [web application
  firewalls](https://en.wikipedia.org/wiki/Web_application_firewall) or load
  balancers that sit in front of your application will also contribute to your
  TTFB.
* **CDN features:** Although a CDN is a huge net win, in certain scenarios,
  their features could lead to additional TTFB. For example, [request
  collapsing](https://docs.fastly.com/guides/performance-tuning/request-collapsing),
  [edge-side includes](https://en.wikipedia.org/wiki/Edge_Side_Includes), etc.).
* **Last-mile latency:** When we think of a computer in London visiting a server
  in New York, we tend to oversimplify that journey quite drastically, almost
  imagining that the two were directly connected. The reality is that there’s
  a much more complex series of intermediaries from our own router to our ISP;
  from a cell tower to an undersea cable. [Last mile
  latency](https://en.wikipedia.org/wiki/Last_mile) deals with the
  disproportionate complexity toward the terminus of a connection.

It’s impossible to have a 0ms TTFB, so it’s important to note that the list
above does not represent things that are necessarily bad or slowing your TTFB
down. Rather, your TTFB represents any number of the items present above. My aim
here is not to point fingers at any particular part of the stack, but instead to
help you understand what exactly TTFB can entail. And with so much potentially
taking place in our TTFB phase, it’s almost a miracle that websites load at all!

So. Much. Stuff!

{% include promo.html %}

## Demystifying TTFB

Thankfully, it’s not all so unclear anymore! With a little bit of extra work
spent implementing the [Server Timing
API](https://www.w3.org/TR/server-timing/), we can begin to measure and surface
intricate timings to the front-end, allowing web developers to identify and
debug potential bottlenecks previously obscured from view.

The Server Timing API allows developers to augment their responses with an
additional `Server-Timing` HTTP header which contains timing information that
the application has measured itself.

This is exactly what we did at BBC iPlayer last year:

<figure>
<img src="/wp-content/uploads/2019/08/screenshot-server-timing.png" alt="" loading="lazy" />
<figcaption>The newly-available <code>Server-Timing</code> header can be added
to any response. <a
href="/wp-content/uploads/2019/08/screenshot-server-timing-full.png">View full
size/quality (533KB)</a></figcaption>
</figure>

**N.B.** Server Timing doesn’t come for free: you need to actually measure the
aspects listed above yourself and then populate your `Server-Timing` header with
the relevant data. All the browser does is display the data in the relevant
tooling, making it available on the front-end:

<figure>
<img src="/wp-content/uploads/2019/08/screenshot-ttfb-iplayer.png" alt="" loading="lazy" />
<figcaption>Now we can see, right there in the browser, how long certain aspects
of our TTFB took. <a
href="/wp-content/uploads/2019/08/screenshot-ttfb-iplayer-full.png">View full
size/quality (419KB)</a></figcaption>
</figure>

To help you get started, Christopher Sidebottom wrote up [his implementation of
the Server Timing
API](https://medium.com/bbc-design-engineering/server-timing-in-the-wild-bfb34816322e)
during our time optimising iPlayer.

{% include cross-sell.html %}

It’s vital that we understand just what TTFB can cover, and just how critical it
can be to overall performance. TTFB has knock-on effects, which can be a good
thing or a bad thing depending on whether it’s starting off low or high.

**If you’re slow out of the gate, you’ll spend the rest of the race playing
catchup.**
