---
last_modified_at: 2026-12-10T15:12:06+00:00
layout: page
title: Web Performance Audits for Engineering Teams
page-class: page--services  page--code-reviews
meta: "Commission a web performance audit from Harry Roberts. Get a prioritised backlog for your engineers, an executive summary, a half-day handover, and a follow-up review."
main: "https://res.cloudinary.com/csswizardry/image/fetch/f_auto,q_auto/https://csswizardry.com/img/content/audit-trello.png"
permalink: /performance-audits/
lux: "Services / Audits"
---

<p class="c-pre-heading">Investigate · Bespoke</p>

**Understand what’s slowing your website down and what to tackle first.**

<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "Service",
  "@id": {{ page.url | absolute_url | append: '#service' | jsonify }},
  "name": {{ page.title | jsonify }},
  "serviceType": "Web Performance Audit",
  "description": {{ page.meta | jsonify }},
  "url": {{ page.url | absolute_url | jsonify }},
  "provider": {
    "@id": {{ '/#org' | absolute_url | jsonify }},
    "@type": "Organization",
    "name": "CSS Wizardry Ltd",
    "url": {{ '/' | absolute_url | jsonify }}
  }
}
</script>

A website performance audit tells you what’s slowing your site down for your
customers, and what to fix first. I’ll audit your website remotely, wherever
your team is based, and give your engineers a prioritised backlog of fixes.
You’ll also get an executive summary to share with the business. We’ll spend
half a day working through the findings together, and I’ll check back in one to
three months later to review what’s shipped.

At ISO.org, the team started shipping fixes while the audit was still under
way. Largest Contentful Paint fell from 2.8 seconds to 2 seconds, Cumulative
Layout Shift fell from 0.18 to 0.01, and ISO.org passed all three Core Web
Vitals for the first time. [Read the ISO.org performance audit case
study](/case-studies/iso-org/).

I’ve also carried out performance audits for **<cite>The Economist</cite>**,
**Rapha**, and **UEFA**.

<a href="mailto:csswizardry@gmail.com?subject=Performance%20Audit" class="btn  btn--full">Arrange an Audit</a>

## What I Look At

<blockquote class="pull-quote  pull-quote--context-alt" id="quote:rich-fogarty">
<p>Harry’s focused, practical approach allowed us to implement significant
changes which improved our user experience and overall performance
dramatically. I recommend him wholeheartedly.</p>
<b class="source  pull-quote__source">Rich Fogarty, <a href="http://concreteplayground.com">Concrete Playground</a></b>
</blockquote>

Every audit starts from the problems your customers experience, so the focus
changes from site to site. Across most audits, I’ll look at:

* **Core Web Vitals:** where [Largest Contentful
  Paint](/2022/03/optimising-largest-contentful-paint/), Interaction to Next
Paint, and Cumulative Layout Shift fall short, which pages and devices are
affected, and why.
* **Server response and CDN:** how long your server and CDN take to start
  sending each page, or its [Time to First
Byte](/2019/08/time-to-first-byte-what-it-is-and-why-it-matters/), including
redirects and cache misses at the edge.
* **Caching:** whether your [`Cache-Control`
  headers](/2019/03/cache-control-for-civilians/) let returning visitors reuse
what they’ve already downloaded. On one client’s site, I found that
[Cloudinary was marking unversioned images as `immutable`](/case-studies/cloudinary/).
* **Render-blocking resources:** the CSS, synchronous JavaScript, and fonts that
  hold up the first paint.
* **Images and fonts:** how early the browser finds your most important images,
  and how your [web fonts](/2020/05/the-fastest-google-fonts/) load.
* **Third parties:** what your [tag manager, analytics, and other third-party
  scripts](/2018/05/identifying-auditing-discussing-third-parties/) cost your
customers.
* **JavaScript and interactions:** the [long
  tasks](/2026/06/front-ends-missing-metric-the-tbt-window/) that leave
customers waiting after they tap or click.
* **Measurement and monitoring:** whether the data you collect from real users
  tells you where to look.
* **Much, much more:** No stone is left unturned.

As well as fixing what’s already slowing you down, I’ll recommend newer web
platform features and different approaches that could make your site faster
still. **Instead of just making your site better, let’s make it
a class-leader.**

## How It Works

<blockquote class="pull-quote  pull-quote--context" id="quote:peter-gibb">
<p>Harry’s performance audit gave comprehensive, forensic insight across the full delivery pipeline. Clearly highlighted priorities brought rapid benefits and a plan for continued improvement. Genius.</p>
<b class="source  pull-quote__source">Peter Gibb, <a href="https://www.icaew.com/">ICAEW</a></b>
</blockquote>

When you enquire, tell me which pages or customer journeys matter most, what
your team has already tried, and any deadline you’re working towards. If the
problem occurs on staging or behind a login, we’ll agree how I can reproduce
it. I price each audit individually once we’ve agreed what it will cover.

1. **Survey:** I’ll send a short set of questions about your organisation, the
   problem your customers experience, and where your engineers need answers.
2. **Audit:** I spend at least five days investigating remotely. Depending on
   where the slowdown happens, I might trace a request through your CDN, look
   at how the browser loads your fonts, or profile an interaction that leaves
   customers waiting.
3. **Report:** I’ll deliver an executive summary and a prioritised backlog
   covering everything I’ve found, from existing problems to optimisations that
   would make you faster still. Your engineers can start on it straight away.
4. **Handover:** Once your team has had a chance to read the findings, we’ll
   spend half a day together on a call. Your engineers can ask questions, I’ll
   explain anything that needs it, and we can discuss longer-term strategy.
5. **Check-In:** One to three months later — depending on what would be most
   helpful — I’ll drop back in and re-audit against the backlog. We’ll see
   what’s shipped and stayed shipped, spot any regressions, and work through
   anything your team has struggled with.

<figure>
<img src="{{ site.cloudinary }}/img/content/audit-trello.png" alt="" loading="lazy" width="750" height="476" />
<figcaption>A full Trello board forms the basis of your Performance Sprint.</figcaption>
</figure>

## Deliverables

Once the audit is complete, you’ll receive:

* **Executive Summary:** a non-technical Keynote covering the biggest findings,
  what they mean for the business, and immediate and short-term advice on
  fixing them. It gives everyone a shared understanding of the work ahead.
* **Performance Backlog:** a Trello board that I populate as I review your
  site. Each card has a clear checklist, covering everything from common
  pitfalls to long-term optimisations, and key tasks are loosely prioritised so
  your team can hit the ground running.

<a href="mailto:csswizardry@gmail.com?subject=Performance%20Audit" class="btn  btn--full">Arrange an Audit</a>

- - -

## Questions About Audits?

{%- assign fix_it_fast = site.pages | where: "url", "/fix-it-fast/" | first %}

<details open>

  <summary>How much does a performance audit cost?</summary>

  <p>I price each audit individually once we’ve agreed what it will cover,
  usually the pages and customer journeys that matter most to you. If you have
  one specific problem, <a href="/fix-it-fast/">Fix It Fast</a> is
  a fixed-price alternative at ${{ fix_it_fast.price }} {{ fix_it_fast.currency }}.</p>

</details>

<details>

  <summary>How long does an audit take?</summary>

  <p>I spend at least five days investigating. Once I’ve delivered the
  findings, we’ll hold the half-day handover when your team has had time to
  read them, and I’ll check in again one to three months later.</p>

</details>

<details>

  <summary>Do you work with teams outside the UK?</summary>

  <p>Yes. I’m based in Leeds, UK, and I audit websites remotely for teams
  worldwide.</p>

</details>

<details>

  <summary>Will you fix the problems you find?</summary>

  <p>The audit gives your engineers a prioritised backlog and the context they
  need to work through it. If you’d like me to work alongside them while they
  ship the fixes, take a look at <a href="/consultancy/">consultancy</a>.</p>

</details>

- - -

## Fix It Fast!

Need help with a specific performance problem? _Fix It Fast_ provides a focused
investigation, a recorded walkthrough, and practical next steps for your
engineers.

<a href="/fix-it-fast/" class="btn  btn--full">Explore Fix It Fast</a>
