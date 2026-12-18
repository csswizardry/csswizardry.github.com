---
layout: post
title: "Why Not document.write()?"
date: 2023-01-10 16:17:11
categories:
  - Web Performance
tags:
  - JavaScript
  - Resource Loading
show_taxonomy: true
main: "https://csswizardry.com/wp-content/uploads/2023/01/lighthouse.png"
meta: "See what happens to the browser’s preload scanner when a script calls document.write(), and why the timing of that call can change the cost of a page load."
faq:
  - question: "Why is document.write() bad for performance?"
    answer: "When an inline script writes a classic script tag during parsing, the browser discovers the external script when the inline code runs. The HTML parser can end up waiting for a download that could have started earlier."
last_modified_at: 2026-12-18T13:25:38+00:00
---

<!--
  - https://www.webpagetest.org/video/compare.php?tests=230105_BiDcVM_9EX-r:5-c:0,230105_BiDcV4_9EY-r:4-c:0,230105_BiDcJJ_9F0-r:1-c:0,230105_BiDcK7_9F1-r:2-c:0,230105_BiDcH7_9HP-r:1-c:0,230105_BiDc0J_9HQ-r:4-c:0
  -->

Older versions of Lighthouse flagged this pattern in the [<q>Avoid
`document.write()`</q>](https://developer.chrome.com/docs/lighthouse/best-practices/no-document-write/)
audit. Lighthouse 13 removed the audit.

<figure>
<img src="/wp-content/uploads/2023/01/lighthouse.png" alt="" width="1396" height="461">
<figcaption><q>For users on slow connections, external scripts dynamically
injected via <code>document.write()</code> can delay page load by tens of
seconds.</q></figcaption>
</figure>


The performance cost comes down to when the browser discovers the script.
Writing a classic script tag into the page can delay its download and leave the
HTML parser waiting for it.

<ins datetime="2025-06-01"><strong>N.B.</strong> Happily, nothing about
<code>document.write()</code> specifically will impact Interaction to Next
Paint. Only if the JavaScript itself is particularly problematic or expensive
will you suffer poor INP scores. If you are struggling with INP, let’s organise
a <a href="/workshops/">workshop</a>!</ins>

<small>**N.B.** This audit and, accordingly, this article, only deals with
script injection using `document.write()` — not its usage in general. [The MDN
entry for
`document.write()`](https://developer.mozilla.org/en-US/docs/Web/API/Document/write)
does a good job of discouraging its use.</small>

## What Makes Scripts Slow?

A classic `<script src>` without `async` or `defer` pauses HTML parsing. If the
parser reaches it before the file is ready, it waits for the download. It then
waits for the script to execute before building the rest of the document. The
browser can still [download other
resources](https://www.stevesouders.com/blog/2008/03/10/ie8-speeds-things-up/)
while the parser waits.

## The Preload Scanner

The _Preload Scanner_ can look ahead through the HTML and request resources it
finds in `src` and `href` attributes, including images, scripts, and stylesheets.
That gives the browser a chance to download a script before the primary parser
reaches its tag. If the file is ready by then, the parser can execute it
without waiting for the network.

An early `<script src>` gives the scanner little time to get ahead. A later one
gives it more opportunity to fetch the file while the parser is waiting on
something earlier in the page.

## `document.write()` Hides Files From the Preload Scanner

The preload scanner looks for resource URLs in HTML. In this example, the URL
is inside a JavaScript string.

```html
<script>
  document.write('<script src=file.js><\/script>')
</script>
```

The browser discovers `file.js` when the inline script runs and writes the
`<script src>` tag. By then, the parser has already reached the point where it
needs the file.

### What About Async Snippets?

Async snippets such as the one below suffer the same fate:

```html
<script>
  var script = document.createElement('script');
  script.src = 'file.js';
  document.head.appendChild(script);
</script>
```

This snippet also delays discovery until it runs. The script it adds loads
asynchronously by default, so the parser can carry on while the file downloads.

That said, [async snippets are still an
anti-pattern](/2022/10/speeding-up-async-snippets/) — don’t use them.

## When `document.write()` Blocks the Parser

If you need a blocking classic script, a plain `<script src>` does that.

```html
<script src=file.js></script>
```

If you needed to **conditionally load an asynchronous script**, you’d add
some `if`/`else` logic to your async snippet.

```html
<script>

  if (condition) {
    var script = document.createElement('script');
    script.src = 'file.js';
    document.head.appendChild(script);
  }

</script>
```

Legacy code sometimes uses `document.write()` to add a parser-blocking script
conditionally:

```html
<script>

  if (condition) {
    document.write('<script src=file.js><\/script>')
  }

</script>
```

When the browser runs the script written here, the parser waits for it to load
and execute. Note that browsers can also [skip document-written
scripts](https://html.spec.whatwg.org/multipage/dynamic-markup-insertion.html#document.write())
in certain intervention scenarios.

## Is It All Bad?

Where you put the call can change when the browser discovers the script. In
my 2023 WebPageTest runs, moving the call behind the stylesheet delayed the
script request.

### Early `document.write()`

```html
<head>

  ...

  <script>
    document.write('<script src=https://slowfil.es/file?type=js&delay=1000><\/script>')
  </script>

  <link rel=stylesheet href=https://slowfil.es/file?type=css&delay=1000>

  ...

</head>
```

In this run, the preload scanner could find the stylesheet in the HTML. The
inline script ran early enough for the two downloads to overlap.

<figure>
<img src="{{ site.cloudinary }}/wp-content/uploads/2023/01/document.write-early.png" alt="" loading="lazy" width="930" height="131">
<figcaption><code>document.write()</code> as the first thing in the <code>&lt;head&gt;</code>. <a href="https://www.webpagetest.org/result/230105_BiDcK7_9F1/2/details/">FCP is at 2.778s.</a></figcaption>
</figure>

Now put a plain `<script src>` in the same place.

```html
<head>

  ...

  <script src=https://slowfil.es/file?type=js&delay=1000></script>

  <link rel=stylesheet href=https://slowfil.es/file?type=css&delay=1000>

  ...

</head>
```

The requests overlap in this run too.

<figure>
<img src="{{ site.cloudinary }}/wp-content/uploads/2023/01/sync.png" alt="" loading="lazy" width="930" height="131">
<figcaption>Using a synchronous <code>&lt;script src&gt;</code> instead of <code>document.write()</code>. <a href="https://www.webpagetest.org/result/230105_BiDcV4_9EY/4/details/">FCP is at 2.797s.</a></figcaption>
</figure>

First paint landed at about 2.8 seconds in both early runs.

### Late `document.write()`

```html
<head>

  ...

  <link rel=stylesheet href=https://slowfil.es/file?type=css&delay=1000>

  <script>
    document.write('<script src=https://slowfil.es/file?type=js&delay=1000><\/script>')
  </script>

  ...

</head>
```

With the stylesheet first, the inline script [waits for it to
load](/2018/11/css-and-network-performance/#dont-place-link-relstylesheet--before-async-snippets).
Only then can it call `document.write()` and reveal the external script’s URL.

<figure>
<img src="{{ site.cloudinary }}/wp-content/uploads/2023/01/document.write.png" alt="" loading="lazy" width="930" height="131">
<figcaption><code>document.write()</code> late in the <code>&lt;head&gt;</code>. <a href="https://www.webpagetest.org/result/230105_BiDcVM_9EX/5/details/">FCP is at 4.073s.</a></figcaption>
</figure>

The stylesheet finished before the script started downloading. First paint
moved from 2.778s in the early `document.write()` run to 4.073s here.

## It Gets Worse…

I ran into this on a client’s site that used `document.write()` late in the
`<head>`. The HTML parser waits for the injected script to load and execute
before it continues building the document. The browser can still run other
tasks during the download.

<figure>
<img src="{{ site.cloudinary }}/wp-content/uploads/2023/01/cpu.png" alt="" loading="lazy" width="930" height="229">
<figcaption>The main-thread trace shows little activity while the injected
file downloads.</figcaption>
</figure>

## Avoid `document.write()`

Writing a blocking script into the page gives the browser less opportunity to
fetch it early. When another resource has to finish before the inline script
can run, the downloads can end up back-to-back. See the [MDN
reference](https://developer.mozilla.org/en-US/docs/Web/API/Document/write) and
[Chrome’s intervention](https://developer.chrome.com/blog/removing-document-write/)
for more on how browsers handle `document.write()`.

**Avoid `document.write()` (but at least now you know why).**
