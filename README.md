# csswizardry.com

This is CSS Wizardry’s uncompiled Jekyll source code.

CSS Wizardry is built on [Jekyll](https://github.com/mojombo/jekyll) and
[inuit.css](http://inuitcss.com), this repository houses the CSS Wizardry
specific source code for both.

## Advisory Sessions Identity

The canonical service URL is `/advisory-sessions/`. The former
`/consultations/` URL was never published, so no redirect is required.

Keep `LUX.label` as `Services / Consultations` and the booking destination as
`https://calendly.com/csswizardry/consultation`; these remain the existing
integration identifiers. Calendly event copy, checkout settings, confirmation
emails, signatures, and external profiles are managed separately from this
repository.

## Service Pricing

Maintain fixed prices in the service pages’ front matter:

* `advisory-sessions.md`: `price` and `currency`, per 90-minute session.
* `fix-it-fast.md`: `price` and `currency`, per investigation.
* `sentinel.md`: `price` and `currency`, per month.
* `masterclasses.md`: `price` and `currency`, per standard Masterclass. The
  product with `id: custom-masterclass` supplies the Custom Masterclass’s
  separate `price` and shares the page’s currency.

Retrieve these values through `site.pages` when displaying prices elsewhere.
Standard Masterclass products inherit the page price; the Custom Masterclass
must supply its own. Do not add fallback amounts or hardcoded price ranges for
bespoke services. `_plugins/validate_service_pricing.rb` stops the build if a
required source, price, or currency is missing or malformed.

Booking and payment settings are managed externally. Check them against the
service front matter whenever prices change; a successful site build does not
verify what an external system will charge.

## Adding a Case Study

Create a Markdown file in `case-studies/` with its own article and card details:

```yaml
---
title: "Example: Improving Web Performance"
meta: "What we improved and how it helped."
permalink: /case-studies/example/
client: "Example"
services: "Performance Audit, Consultancy"
order: 130
---
```

Jekyll adds published studies to the index and the ‘Next up’ sequence
automatically. The folder supplies the layout and shared settings, so the
article needs no closing navigation include. Links use the destination’s title
and URL.

Use a unique numeric `order`, with higher numbers first. Existing studies run
from `120` down to `10`; use `130` for the next one, then `140`, and so on.
The sequence wraps from the last study to the first. The index shuffles its
cards in the browser, while the links between studies keep their fixed order.

Optionally add `bg_color`, `bg_gradient`, or `title_color` for the card’s colours.
Quote colour values such as `"#0072c6"`. Without these fields, the card uses the
shared background and white text. Set `toc: false` to hide the article’s table
of contents.

Set `published: false` while drafting, then remove it when the study is ready.
Unpublished studies stay out of the index and the ‘Next up’ sequence, even when
previewing them with `--unpublished`. The index and case studies regenerate
during incremental builds so changes refresh their cards and links. Restart
the preview server after changing `_config.yml`.

Despite being open sourced, all CSS Wizardry code and content remain copyright
of Harry Roberts.

<i>H</i>
