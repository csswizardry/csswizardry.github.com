---
layout: page
page-class: page--case-studies
last_modified_at: 2026-12-14T15:49:59+00:00
title: "Building Commercial Web Performance Capabilities at Box UK"
meta: "How I trained Box UK’s engineers to carry out web performance audits for their own clients, from investigating bottlenecks to presenting their findings."
permalink: /case-studies/box-uk/
toc: false
client: "Box UK"
services: "Workshop, Consultancy"
order: 130
bg_color: "#027399"
---

One of my favourite questions from a week’s worth of [web performance
workshops](/workshops/) with [Box UK](https://www.boxuk.com/) came a week or so
_after_ we’d finished.

At the end of a [performance audit](/performance-audits/), what do I actually
_give_ my client? A presentation? A spreadsheet? A bit of both? Something else?

In August 2020, Tom Houdmont, Solution Architect at the Cardiff-based digital
consultancy, got in touch with me about running some training for his
engineering team. Core Web Vitals were still very new and Tom was keen to get to
grips with what they’d mean for both Box UK and their clients.

I was in the rather lovely position of teaching another consultancy how to do my
job!

<a href="/workshops/" class="btn">Arrange a workshop</a>

## A Week of Workshops

Tom and I worked with one of Box UK’s principal developers, Pete Withers-Jones,
to put together an itinerary for five 90-minute sessions over Zoom during the
last week of October 2020.

One of the more interesting aspects of [consultancy](/consultancy/) is how
quickly you need to get to know a website you’ve never seen before. We spent the
first morning looking at which tools I reach for (and when), and how I piece
together a picture of a site’s performance from often quite disparate datasets.

From there, we looked at how much we could learn about the server, CDN, and
network from the comfort of our browsers, how the browser discovers and fetches
assets, and how to work out what third parties are costing us.

We rounded the week off with a session on performance culture, monitoring, and
performance budgets. We even managed to squeeze in some rendering performance
and a look at how we could use the User Timing API and Google Analytics to
collect our own real-user metrics.

<blockquote class="pull-quote  pull-quote--context-alt">
  <p>I can’t thank you enough — it’s been brilliant and we’ve learnt a lot (to
  say the least)!</p>
  <p>You never quite realise how little you know about a subject until you meet
  a real expert, so we’re really grateful for your time.</p>
  <b class="pull-quote__source">Tom Houdmont, Solution Architect, Box UK</b>
</blockquote>

## Reporting Back to Clients

The engineers I’d spent the week with were, in turn, going to train the rest of
the team at Box UK. By Friday afternoon they had the recordings of our sessions
to refer back to.

Then came the question about the spreadsheet. How best to present the results of
an audit to a client who might know very little about web performance? Would
I do anything differently if I were reporting back to them on an ongoing basis?

I anonymised a real slide deck and a non-technical executive summary from one of
my own projects and sent it over. The team could take this and design something
similar that would suit their own clients.

As I said to Hayley, Box UK’s Head of People Services, I wanted the team to be
able to turn what we’d covered into billable hours on their own projects.
Explaining to a client why they ought to spend money fixing something is as much
a part of my job as working out how to fix it. Did I succeed? Hayley thinks so:

<blockquote class="pull-quote">
  <p>The team thoroughly enjoyed the workshops and gave excellent feedback so
  thank you! It’s been great from a developmental perspective for the team and
  we also feel it will add value to our business going forward.</p>
  <b class="pull-quote__source">Hayley Macleod, Head of People Services, Box UK</b>
</blockquote>

## Six Months Later

In April 2021, I was delighted to read [Box UK’s very own case study on
preparing boxuk.com for Core Web
Vitals](https://www.boxuk.com/insight/preparing-for-core-web-vitals-a-boxuk-com-case-study/).

In just a few days, the team had taken their homepage’s performance score **from
27 to 95**, and that of a representative service page **from 32 to 97**.
Fantastic work!

What I particularly enjoyed reading about, however, was _how_ they’d gone about
it.

Having used WebPageTest to benchmark a cross-section of the site, the team began
measuring the impact of each deployment on a job vacancy. Being one of the
simplest pages on the site, it made for a great place to assess the impact of
site-wide optimisations before moving on to some of the more complex,
page-specific work.

Throughout the project, the engineers worked closely with their marketing team
to weigh up the performance cost of individual features against the value they
brought to the business. There’s an awful lot of good consultancy in there.

And, thinking back to the question about the spreadsheet, I think there’s
something particularly lovely about the fact that, six months later, Box UK had
published a great example of how to explain web performance work to
a prospective client: by using their _own website_ as the case study.

This is one of my favourite things about [running workshops](/workshops/) for
other consultancies. I get to spend a week with a handful of engineers, and what
we cover together can benefit any number of their clients for years to come.
