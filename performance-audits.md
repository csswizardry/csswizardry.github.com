---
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

I’ll audit your website and give your engineers a prioritised backlog of fixes.
You’ll also get an executive summary to share with the business. We’ll spend
half a day working through the findings together, and I’ll check back in one to
three months later to review what’s shipped.

For [ISO.org](/case-studies/iso-org/), the team started shipping fixes while
the audit was still under way. Largest Contentful Paint fell from 2.8 seconds
to 2 seconds.

<a href="mailto:csswizardry@gmail.com?subject=Performance%20Audit" class="btn  btn--full">Arrange an Audit</a>

## How It Works

When you enquire, tell me which pages or customer journeys matter most, what
your team has already tried, and any deadline you’re working towards. If the
problem occurs on staging or behind a login, we’ll agree how I can reproduce
it. I price each audit individually once we’ve agreed what it will cover.

<blockquote class="pull-quote  pull-quote--context-alt" id="quote:peter-gibb">
<p>Harry’s performance audit gave comprehensive, forensic insight across the full delivery pipeline. Clearly highlighted priorities brought rapid benefits and a plan for continued improvement. Genius.</p>
<b class="source  pull-quote__source">Peter Gibb, <a href="https://www.icaew.com/">ICAEW</a></b>
</blockquote>

1. **Survey:** I’ll send a short set of questions about your organisation, the
   problem your customers experience, and where your engineers need answers.
2. **Audit:** I spend at least five days investigating remotely. Depending on
   where the slowdown happens, I might trace a request through your CDN, look
   at how the browser loads your fonts, or profile an interaction that leaves
   customers waiting.
3. **Report:** Once I’ve uncovered everything, I’ll put together a full report
   outlining all of the issues and problems that exist, as well as preemptive
   optimisations we could make in order to be even faster. The report will
   contain actionable and prioritised tasks that you and your engineers can
   begin to implement in a sensible and considered order.
4. **Handover:** Once you and your team have had chance to read and digest the
   report, you’ll likely have some questions or comments. We’ll hold a formal
   handover session to ensure that you fully understand the entirety of the audit
   document and know what you need to do next.
5. **Reconvene:** One to three months later—depending on what would be most
   helpful for you—I’ll drop back in and conduct a brief re-audit against the
   backlog that I left you with. This phase ensures you’re accountable, as
   well as shows me where any regressions may have happened or what you may have
   struggled to overcome.

<figure>
<img src="{{ site.cloudinary }}/img/content/audit-trello.png" alt="" loading="lazy" width="750" height="476" />
<figcaption>A full Trello board forms the basis of your Performance Sprint.</figcaption>
</figure>

## Existing Issues and Opportunistic Optimisations

<blockquote class="pull-quote  pull-quote--context-alt" id="quote:rich-fogarty">
<p>Harry’s focused, practical approach allowed us to implement significant
changes which improved our user experience and overall performance
dramatically. I recommend him wholeheartedly.</p>
<b class="source  pull-quote__source">Rich Fogarty, <a href="http://concreteplayground.com">Concrete Playground</a></b>
</blockquote>

As well as uncovering existing issues that are impacting site performance, I’ll
also be sure to make recommendations where opportunistic optimisations are
concerned: are there any new web platform features we can utilise? Different
approaches we could be taking? Bleeding edge features that we can begin to
introduce? **Instead of just making your site better, let’s make it
a class-leader.**

## Deliverables

Once the audit is complete, you receive:

* **Executive Summary:** A high-level, non-technical Keynote highlighting the
  biggest findings and their implications, as well as immediate- and short-term
  strategic advice for fixing the issues in question. This document is designed
  to orientate and align everyone with a shared understanding of the task at
  hand.
* **Performance Backlog:** A Trello board that I populate as I review the site
  will be made available to your team. Cards have clear checklists covering
  everything from common pitfalls to long-term optimisations. Key tasks are
  created and loosely prioritised in order for your team to hit the ground
  running.
* **Half-Day Handover:** Scheduled for some time after delivery of the report,
  we’ll set aside a half-day for a call in which your engineers can ask
  questions about my findings, I can explain anything that requires it, we can
  look to discuss longer-term strategies, and generally close up the project
  with a formal handover session.
* **Check-In:** Rather than simply leaving you to get on with things unassisted,
  I will check back in within one to three months to see what progress has been
  made—and maintained!—as well as to see what outstanding issues or unresolved
  problems there might be.

<a href="mailto:csswizardry@gmail.com?subject=Performance%20Audit" class="btn  btn--full">Arrange an Audit</a>

- - -

## Fix It Fast!

Need help with a specific performance problem? _Fix It Fast_ provides a focused
investigation, a recorded walkthrough, and practical next steps for your
engineers.

<a href="/fix-it-fast/" class="btn  btn--full">Explore Fix It Fast</a>
