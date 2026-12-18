---
layout: post
title: "How to Clear Cache and Cookies on a Customer’s Device"
date: 2023-10-02 15:30:49
last_modified_at: 2026-12-18T13:18:23+00:00
categories:
  - Web Performance
tags:
  - Caching
  - Browser APIs
show_taxonomy: true
main: "https://csswizardry.com/wp-content/uploads/2023/10/clear-site-data.png?1"
meta: "Use the Clear-Site-Data response header to clear cached files on a customer’s device. See how to trigger it deliberately and guard against an unwanted clear."
faq:
  - question: "How can I clear my customer’s cache?"
    answer: 'Send Clear-Site-Data: "cache" in the HTTPS response after the customer chooses Clear cache on your support page.'
---

If you work in customer support for any kind of tech firm, you’re probably all
too used to talking people through the intricate, tedious steps of clearing
their cache and clearing their cookies. Well, there’s an easier way!

## Getting Someone to Clear Their Own Cache

Trying to talk a non-technical customer through the steps of clearing their own
cache is not an easy task — not at all! From identifying their operating system,
platform, and browser, to trying to guide them — invisibly! — through different
screens, menus, and dropdowns is a big ask.

Thankfully, any company that has folk in customer support can use
`Clear-Site-Data` to make the process a breeze.

## `Clear-Site-Data`

The [`Clear-Site-Data` response
header](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Clear-Site-Data)
tells the browser which site data to clear. Send it over HTTPS. For routine
cache troubleshooting, use `"cache"`.

```http
Clear-Site-Data: "cache"
```

This clears the browser cache for the origin that sends the response. Offer
`"cookies"` as a separate action, since clearing cookies can sign customers out
across subdomains of the same registered domain.

### Let Customers Confirm the Reset

<figure>
<img src="{{ site.cloudinary }}/wp-content/uploads/2023/10/clear-site-data.png?1" alt="Screenshot of a fictional webpage showing three buttons, labelled ‘Clear cache’, ‘Clear cookies’, and ‘Clear all’." loading="lazy" width="1500" height="863" />
</figure>

Send the customer to an HTTPS support page with a **Clear cache** button. Have
it submit a POST to `/clear/cache`. Apply your app’s CSRF protection to the POST
and send the header in that response.

```js
app.post('/clear/cache', csrfProtection, (req, res) => {
  res.set('Clear-Site-Data', '"cache"');
  res.send('Try loading the page again.');
});
```

## `Clear-Site-Data` for Developers

<p class="c-highlight">This isn’t the first time I’ve written about
<code>Clear-Site-Data</code> — I mentioned it briefly in my 2019 article all about
<a href="/2019/03/cache-control-for-civilians/#clear-site-data">setting
the correct caching headers</a>. However, this is the first time I’ve focused on
<code>Clear-Site-Data</code> in its own right.</p>

Naturally, the use case isn’t just limited to customer support. As developers,
we may have messed something up and need to clear all visitors’ caches right
away. We could attach the `Clear-Site-Data` header to all HTML responses for
a short period of time until we think the issue has passed.

Returning the header on every page load repeatedly clears cached files, so
visitors may have to download them again. Tread carefully!

## <ins datetime="2025-06-05">Clearing Speculation Rules’ Cache</ins>

[Chrome 138](https://developer.chrome.com/release-notes/138#performance) added
two `Clear-Site-Data` directives for clearing the prefetch and prerender caches.

```http
Clear-Site-Data: "prefetchCache", "prerenderCache"
```

This is particularly useful if you need to clear pages fetched under a previous
configuration of your [Speculation Rules](/2024/12/a-layered-approach-to-speculation-rules/).

## Browser Support

The `"cache"` directive works in [Safari 17 and
later](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Clear-Site-Data#browser_compatibility),
including on iPhone. [Firefox restored support in version
138](https://www.firefox.com/en-US/firefox/138.0/releasenotes/).
