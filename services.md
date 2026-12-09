---
last_modified_at: 2026-12-09T14:45:05+00:00
layout: page
title: Web Performance Optimisation Services
page-class: page--services
meta: "Independent web performance consultancy, audits, monitoring, and training from Harry Roberts. Improve site speed, user experience, and business performance."
permalink: /services/
lux: "Services"
services:
  - name: Performance Consultancy
    url: /consultancy/
  - name: Advisory Sessions
    url: /advisory-sessions/
  - name: Performance Audits
    url: /performance-audits/
  - name: Sentinel
    url: /sentinel/
  - name: Fix It Fast
    url: /fix-it-fast/
  - name: Workshops and Training
    url: /workshops/
  - name: Masterclasses
    url: /masterclasses/
---

{% assign advisory_session = site.pages | where: "url", "/advisory-sessions/" | first %}
{% assign fix_it_fast = site.pages | where: "url", "/fix-it-fast/" | first %}
{% assign sentinel = site.pages | where: "url", "/sentinel/" | first %}
{% assign masterclasses = site.pages | where: "url", "/masterclasses/" | first %}
{% assign custom_masterclass = masterclasses.masterclasses | where: "id", "custom-masterclass" | first %}

<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@graph": [
    {
      "@type": "CollectionPage",
      "@id": "{{ '/services/#webpage' | absolute_url }}",
      "url": "{{ '/services/' | absolute_url }}",
      "name": {{ page.title | jsonify }},
      "description": {{ page.meta | jsonify }},
      "isPartOf": {
        "@type": "WebSite",
        "@id": "{{ '/#website' | absolute_url }}",
        "url": "{{ '/' | absolute_url }}",
        "name": "CSS Wizardry"
      },
      "about": [
        { "@id": "{{ '/#org' | absolute_url }}" },
        { "@id": "{{ '/#person' | absolute_url }}" }
      ],
      "mainEntity": { "@id": "{{ '/services/#services' | absolute_url }}" },
      "breadcrumb": { "@id": "{{ '/services/#breadcrumb' | absolute_url }}" }
    },
    {
      "@type": "ItemList",
      "@id": "{{ '/services/#services' | absolute_url }}",
      "name": "Services",
      "numberOfItems": {{ page.services.size }},
      "itemListElement": [
        {% for service in page.services %}
        {
          "@type": "ListItem",
          "position": {{ forloop.index }},
          "url": {{ service.url | absolute_url | jsonify }},
          "name": {{ service.name | jsonify }}
        }{% unless forloop.last %},{% endunless %}
        {% endfor %}
      ]
    },
    {
      "@type": "BreadcrumbList",
      "@id": "{{ '/services/#breadcrumb' | absolute_url }}",
      "itemListElement": [
        {
          "@type": "ListItem",
          "position": 1,
          "name": "CSS Wizardry",
          "item": "{{ '/' | absolute_url }}"
        },
        {
          "@type": "ListItem",
          "position": 2,
          "name": "Services",
          "item": "{{ '/services/' | absolute_url }}"
        }
      ]
    }
  ]
}
</script>

I’m Harry Roberts, an independent web performance consultant. I help engineering
teams and business leaders make better performance decisions, solve complex
technical problems, and improve the speed and commercial performance of their
websites.

I’ve advised the [United Nations](/about/#how-i-help-teams), audited
[ISO.org](/case-studies/iso-org/), and trained teams at
[Google](/testimonials/#testimonial:addy-osmani) and the [<cite>Financial
Times</cite>](/case-studies/financial-times/). Whatever the scope of your
project, you work directly with me.

<p><a href="/contact/" class="btn  btn--positive">Discuss Your Project</a></p>

<blockquote class="pull-quote" id="quote:rich-fogarty">
  <p>Harry’s focused, practical approach allowed us to implement significant
  changes which improved our user experience and overall performance
  dramatically. I recommend him wholeheartedly.</p>
  <b class="source  pull-quote__source">Rich Fogarty, <a href="https://concreteplayground.com/">Concrete Playground</a></b>
</blockquote>

Get advice, investigate problems, or develop your team’s skills. **Bespoke
engagements** are scoped and priced around your requirements; **fixed-price
services** have defined formats and published prices, including ongoing support.

---

<hgroup>
  <p class="c-pre-heading">Advise · Bespoke</p>
  <h2 id="performance-consultancy">Performance Consultancy</h2>
</hgroup>

Bring specialist web performance expertise into your organisation. I work with
engineering teams and business leaders to establish priorities, guide technical
decisions, measure impact, and deliver lasting improvements.

From hands-on engineering to ongoing performance leadership, each engagement is
shaped around your organisation’s needs and objectives.

<p><a href="/consultancy/" class="btn">Explore Performance Consultancy</a></p>

<hgroup>
  <p class="c-pre-heading">Advise · Fixed price: ${{ advisory_session.price }} {{ advisory_session.currency }}</p>
  <h2 id="advisory-sessions">Advisory Sessions</h2>
</hgroup>

Get an independent view on a decision, an approach, or performance data you
need help interpreting. Work through your questions with me and examine the
reasoning together, so you can decide where to focus and what to do next.

Each session includes preparation, 90 minutes of discussion, and a recording.

<p><a href="/advisory-sessions/" class="btn">Book an Advisory Session</a></p>

---

<hgroup>
  <p class="c-pre-heading">Investigate · Bespoke</p>
  <h2 id="performance-audits">Performance Audits</h2>
</hgroup>

When your team needs a comprehensive understanding of what’s slowing your site
down, an audit gives you evidence and a prioritised plan. I investigate across
the delivery pipeline, identify problems and opportunities, and help your
engineers understand what to change and why. Your team implements the
recommendations.

<p><a href="/performance-audits/" class="btn">Explore Performance Audits</a></p>

<hgroup>
  <p class="c-pre-heading">Investigate · Fixed price: ${{ sentinel.price }} {{ sentinel.currency }} per month</p>
  <h2 id="sentinel">Sentinel</h2>
</hgroup>

Keep watch over your website’s performance without committing your engineering
team to continuous monitoring and investigation. I set up monitoring and budgets,
interpret the evidence, and guide your engineers’ response as the site changes.
Regular reporting and benchmarking help you understand progress and decide where
further attention is needed. Your team decides which changes to implement.

Billed quarterly, with a minimum commitment of six months. Availability is
limited; we’ll discuss your requirements before arranging the service.

<p><a href="/sentinel/" class="btn">Explore Sentinel</a></p>

<hgroup>
  <p class="c-pre-heading">Investigate · Fixed price: ${{ fix_it_fast.price }} {{ fix_it_fast.currency }}</p>
  <h2 id="fix-it-fast">Fix It Fast</h2>
</hgroup>

Get specialist help with a specific performance problem your team is stuck on.
I investigate and recommend practical next steps, explaining my findings in
a recorded walkthrough and a concise written handover for your engineers.

No call required.

<p><a href="/fix-it-fast/" class="btn">Book Fix It Fast</a></p>

---

<hgroup>
  <p class="c-pre-heading">Teach · Bespoke</p>
  <h2 id="workshops-and-training">Workshops and Training</h2>
</hgroup>

Build your team’s ability to find, fix, and prevent performance problems across
your own sites and products. We’ll shape the curriculum and format around the
skills your engineers need, combining practical exercises and underlying
principles. Choose a workshop for broader, tailored team development, delivered
remotely or on-site.

<p><a href="/workshops/" class="btn">Explore Workshops and Training</a></p>

<hgroup>
  <p class="c-pre-heading">Teach · Fixed price: from ${{ masterclasses.price }} {{ masterclasses.currency }}</p>
  <h2 id="masterclasses">Masterclasses</h2>
</hgroup>

Choose a Masterclass when your team needs depth in a particular performance
topic, such as caching, WebPageTest, or Core Web Vitals. Live, remote teaching
combines practical techniques with discussion, helping developers
fill specific gaps and apply what they learn to their own projects.

**${{ masterclasses.price }} {{ masterclasses.currency }}** per
listed topic, or **${{ custom_masterclass.price }} {{ masterclasses.currency }}**
for a Custom Masterclass with a curriculum we design together.

<p><a href="/masterclasses/" class="btn">Choose a Masterclass</a></p>

---

## Need Help Choosing?

Tell me about your site, what prompted you to get in touch, and what you’d like
to achieve. You don’t need a diagnosis or the name of a service. I’ll help you
find the right service, and you can commission any service independently.

<p><a href="/contact/" class="btn  btn--positive">Discuss Your Project</a></p>
