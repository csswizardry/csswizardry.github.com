---
layout: post
title: "What Is the Maximum max-age?"
seo_title: "What Is the Maximum Cache-Control max-age?"
date: 2023-10-16 14:18:39
last_modified_at: 2026-12-18T13:03:08+00:00
categories:
  - Web Performance
tags:
  - Caching
show_taxonomy: true
meta: "Why do sites set Cache-Control max-age to one year? Compare that convention with the 68-year value in the HTTP RFC and see when long cache lifetimes make sense."
reading-time: 4
faq:
  - question: "What is the maximum value for cache-control’s max-age?"
    answer: "HTTP sets no universal maximum for max-age. A year (31536000 seconds) is a common choice. If a cache can’t represent a value or its calculation overflows, RFC 9111 requires it to use 2147483648 or the largest positive integer it can conveniently represent."
  - question: "Should I swap my 31536000s for 2147483648s?"
    answer: "I’d stick with 31536000 for fingerprinted assets. A year is already a long freshness lifetime, and caches can evict a stored response sooner."
main: "/wp-content/uploads/2023/10/max-max-age-main.png"
---

<p class="c-highlight">Try out the <a href="/max-age/"><code>max-age</code>
calculator</a>.</p>

If you wanted to cache a file ‘forever’, you’d probably use a `Cache-Control`
header like this:

```
Cache-Control: max-age=31536000
```

This gives the response a one-year freshness lifetime (60 seconds × 60 minutes
× 24 hours × 365 days = **31,536,000 seconds**). But why
one year? Why not 10 years? Why not `max-age=forever`? Why not `max-age=∞`?!

I wondered the same. Let’s find out together.

<div data-nosnippet>
  <details>
    <summary>Like spoilers? See the answer.</summary>
    <p>HTTP sets no universal maximum for <code>max-age</code>. A year
    (<code>31536000</code> seconds) is a common choice. RFC 9111 gives
    <code>2147483648</code> seconds (about 68 years) as one way for caches to
    handle overflow.</p>
  </details>
</div>

{% include promo.html %}

## `max-age`

`max-age` is a [`Cache-Control`
directive](/2019/03/cache-control-for-civilians/) that sets how long a response
is fresh. If a response with `max-age=3600` arrives from a CDN already five
minutes old, it has 55 minutes of freshness left. A cache can also evict the
response sooner if it so decides.

## `immutable`

{% include cross-sell.html %}

If we’re confident that we can cache a file for a year, we must be also quite
confident that it never _really_ changes. After all, a year is a very long time
in internet timescales. If we have this degree of confidence that a file won’t
change, we can cache the file <i>immutably</i>.

[`immutable`](/2019/03/cache-control-for-civilians/#immutable) tells caches the
resource won’t change during the response’s freshness lifetime, so they can skip
revalidation entirely while it’s fresh.

Let’s say we have a simple source CSS file called `button.css`. Its content is
as follows:

```css
.c-btn {
  background-color: #C0FFEE;
}
```

Once our build system has completed, it will fingerprint the file and export it
with a unique hash, or _fingerprint_, in its filename. The MD5 checksum for this
file is `7fda1016c4f1eaafc5a4e50a58308b79`, so we’d probably end up with a file
named **`button.7fda1016.css`**.

If we change the colour of the button, the next time we roll a release, the
build step will do its thing and now, the following content:

```css
.c-btn {
  background-color: #BADA55;
}
```

…would have a checksum of `6bb70b2a68a0e28913a05fb3656639b6`. In that case, we’d
call the new file **`button.6bb70b2a.css`**.

Notice how the content of the original file `button.7fda1016.css` hasn’t
changed; `button.7fda1016.css` has ceased to exist entirely, and is replaced by
a whole new file called `button.6bb70b2a.css`.

Fingerprinted files never change — **they get replaced**. This means we can give
fingerprinted files a long freshness lifetime.

But how long is forever?!

## `31536000` Seconds

Traditionally, developers have set ‘forever’ `max-age` values at `31536000`
seconds, which is a year. Why a year, though? A year isn’t forever. Was
`31536000` arrived at by agreement? Or is it specified somewhere? [RFC
2616](https://datatracker.ietf.org/doc/html/rfc2616#section-14.21) says of the
`Expires` header:

> To mark a response as ‘never expires,’ an origin server sends an `Expires`
> date approximately one year from the time the response is sent. HTTP/1.1
> servers SHOULD NOT send `Expires` dates more than one year in the future.

That’s the historical precedent for a one-year freshness lifetime. The old
rule applied to the [`Expires` header](https://www.rfc-editor.org/rfc/rfc9111.html#section-5.3),
which uses an absolute date. What does `Cache-Control` say about `max-age`?

## `2147483648` Seconds

HTTP sets no universal maximum for `max-age`. [RFC 9111’s `delta-seconds`
rule](https://datatracker.ietf.org/doc/html/rfc9111#section-1.2.2) explains what
happens if a cache can’t represent a value or its calculation overflows.

> A recipient parsing a delta-seconds value and converting it to binary form
> ought to use an arithmetic type of at least 31 bits of non-negative integer
> range. If a cache receives a delta-seconds value greater than the greatest
> integer it can represent, or if any of its subsequent calculations overflows,
> the cache **MUST** consider the value to be 2147483648 (2<sup>31</sup>) or the
> greatest positive integer it can conveniently represent.

{% include cross-sell.html %}

A cache that can represent `max-age=9999999999` (that’s 317 years!) can use that
as the response’s freshness lifetime. If it overflows, the rule above applies.

And why 2,147,483,648 seconds?

The largest signed 32-bit integer is `01111111111111111111111111111111`, or
2,147,483,647 (2<sup>31</sup> − 1). With two’s complement, all ones represent
−1. The RFC uses the next number above the signed 32-bit maximum, 2,147,483,648
(about 68 years in seconds), as a historical stand-in for infinity.

{% include promo.html %}

## Does It Matter?

Honestly, no.

This post was mostly an exercise in curiosity. For fingerprinted assets, I’d
stick with `31536000`. A year is already a long freshness lifetime, and a cache
can evict the file well before then.

Need a second pair of eyes on your caching strategy? Arrange a [performance
audit](/performance-audits/)!
