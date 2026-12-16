---
last_modified_at: 2026-10-01T22:09:00+00:00
layout: page
title: Contact
page-class: page--contact
meta: "Contact Harry Roberts to arrange training for your team, to begin passing Core Web Vitals, or to speak at your event."
permalink: /contact/
lux: "Contact"
---

<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@graph": [
    {
      "@type": "ContactPage",
      "@id": "{{ site.url }}/contact/#webpage",
      "url": "{{ site.url }}/contact/",
      "name": "Contact",
      "description": "Contact Harry Roberts to discuss consultancy projects, training, speaking, or a free call.",
      "isPartOf": {
        "@type": "WebSite",
        "@id": "{{ site.url }}/#website",
        "url": "{{ site.url }}/",
        "name": "CSS Wizardry"
      },
      "about": [
        { "@id": "{{ site.url }}/#org" },
        { "@id": "{{ site.url }}/#person" }
      ],
      "mainEntity": {
        "@type": "ContactPoint",
        "contactType": "sales",
        "email": "csswizardry@gmail.com",
        "url": "{{ site.url }}/contact/"
      }
    },
    {
      "@type": "BreadcrumbList",
      "itemListElement": [
        {
          "@type": "ListItem",
          "position": 1,
          "name": "CSS Wizardry",
          "item": "{{ site.url }}/"
        },
        {
          "@type": "ListItem",
          "position": 2,
          "name": "Contact",
          "item": "{{ site.url }}/contact/"
        }
      ]
    }
  ]
}
</script>

**Consultancy projects, speaking engagements, or just to say hi.**

<a href="mailto:csswizardry@gmail.com" class="btn  btn--full" id="section:details">harry@csswizardry.com</a>

Or book a free call:

<noscript><a href="https://calendly.com/csswizardry/30min" class="btn  btn--full">Book a Free Call</a></noscript>

<style>
  .calendly-inline-widget {
    background: linear-gradient(
      135deg,
      #eaeaea 25%,
      #fdfdfd 50%,
      #eaeaea 75%
    );
    background-size: 400% 400%;
    animation: shimmer 1.5s linear infinite;
    border-radius: var(--border-radius, 4px);
  }

  @keyframes shimmer {
    from { background-position: 100% 100%; }
    to   { background-position: 0% 0%; }
  }
</style>

<div class="calendly-inline-widget" data-url="https://calendly.com/csswizardry/30min?background_color=f9f9f9&text_color=333333&primary_color=f43059" style="min-width:320px;height:700px;margin-bottom:1.5rem;"></div>
<script src="https://assets.calendly.com/assets/external/widget.js" async fetchpriority="high"></script>

<!--
  - Warm up the DNS for the resulting Calendly embed.
  -
  - It looks like Chrome puts `navigate` requests into a different connection
  - pool, meaning the TCP/TLS phase from a `preconnect` cannot be reused. This
  - means that `dns-prefetch` is actually going to be overall faster than
  - a wasteful `preconnect`. The other origins benefit from a full `preconnect`.
  -->
<link rel="dns-prefetch" href="https://calendly.com">
<link rel="preconnect" href="https://dfp.calendly.com/" crossorigin>
<link rel="preconnect" href="https://api.s.calendly.com" crossorigin>

- - -

## Frequently Asked Questions

It can be daunting sending an email off into the blue, so hopefully I can answer
some of your questions up-front. If not, please do not hesitate to contact me
with anything at all that you might need to know. I guarantee you’ll be
pleasantly surprised.

{% include faq-consultancy.md %}

- - -

{% include faq-workshops.md %}
