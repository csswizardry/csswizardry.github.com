---
last_modified_at: 2026-11-30T17:26:08+00:00
layout: feature
title: Web Performance Case Studies
page-class: page--case-studies
permalink: /case-studies/
meta: "Explore Harry Roberts’ client case studies, from a Core Web Vitals audit for ISO.org and caching work with Cloudinary to hands-on training for the BBC."
lux: "Case Studies"
regenerate: true
---

{% include case-studies.html %}

## Selected Work

<div class="layout">
  <p class="layout__item  lap-and-up-one-half">A selection of recent case
     studies spanning audits, consultancy, engineering, and training. Together,
     they show how web performance work lands in the real world: faster
     websites, stronger Core Web Vitals, more confident teams, and clearer
     commercial returns.</p
   ><p class="layout__item  lap-and-up-one-half">Every project is different,
     but the underlying themes tend to be familiar: a slow site, an unclear
     starting point, and a team that knows things could be better. If that
     sounds like you, <a href="mailto:csswizardry@gmail.com?subject=Let%E2%80%99s%20work%20together">drop
     me a line</a>.</p>
</div>

<p><a href="/contact/" class="btn  btn--positive">Add Yourself to the List…</a></p>

<style>
  {% include css/components.feature-list.css %}
</style>

<ul class="feature-list" id="jsCaseStudiesList">
  {% for case_study in case_studies %}
  <li class="feature-list__item">
    <a
      href="{{ case_study.url | relative_url | escape }}"
      class="feature-list__link"
      style="
        {% if case_study.bg_color %}background-color: {{ case_study.bg_color }};{% endif %}
        {% if case_study.bg_gradient %}background-image: {{ case_study.bg_gradient }};{% endif %}
      "
    >
      <h2
        class="feature-list__title"
        {% if case_study.title_color %}
        style="color: {{ case_study.title_color }};"
        {% endif %}
      >
        {{ case_study.client | escape }}
        <span class="feature-list__sub">{{ case_study.services | escape }}</span>
      </h2>
    </a>
  </li>
  {% endfor %}
</ul>

<script>
  (() => {
    const list = document.getElementById('jsCaseStudiesList');
    const listItems = Array.from(list.children);

    for (let i = listItems.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [listItems[i], listItems[j]] = [listItems[j], listItems[i]];
    }

    list.innerHTML = '';
    list.append(...listItems);
  })();
</script>

<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "ItemList",
  "itemListElement": [
    {% for case_study in case_studies %}
    {
      "@type": "ListItem",
      "position": {{ forloop.index }},
      "url": {{ case_study.url | absolute_url | jsonify }},
      "name": {{ case_study.client | jsonify }}
    }{% if forloop.last == false %},{% endif %}
    {% endfor %}
  ]
}
</script>
