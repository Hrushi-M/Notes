---
tags:
  - html
  - web/frontend
  - course/ibm-intro-html-css-js
aliases:
  - HTML5 Overview
  - IBM Module 1
source: "IBM - Introduction to HTML, CSS, & JavaScript (Coursera), Module 1"
module: 1
created: 2026-12-08
---

# HTML Overview

What HTML is, how it evolved, page structure, core elements, HTML5 APIs, scripting, sandboxing and browser support.

**Next:** [[CSS Overview & HTML5 Elements]] → [[JavaScript Programming for Web Applications]] → [[Final Project]]

## What HTML Is

- **HTML** (HyperText Markup Language) gives a page its structure and content. CSS styles it, JavaScript makes it interactive.
- **Element** = start tag + content + end tag: `<p>Hello</p>`. Browsers don't show tags; they use them to render content.
- **Void elements** have no end tag: `<br>`, `<img>`, `<meta>`, `<link>`.
- **Attribute** = extra information inside the start tag: `<a href="/about">`.
- In this course, "HTML" means HTML5.

## History & Versions

| Year | Event |
| ---- | ----- |
| 1991 | Tim Berners-Lee creates HTML at CERN for sharing scientific documents |
| 1995 | HTML 2.0, the first standard, published by the IETF (RFC 1866) |
| 1997 | HTML 3.2 and 4.0, now maintained by the W3C |
| 1999 | HTML 4.01 |
| 2000 | XHTML 1.0: HTML rewritten with strict XML rules |
| 2004 | WHATWG founded (Apple, Mozilla, Opera) because W3C's XHTML 2.0 broke backward compatibility; its work becomes HTML5 |
| 2007 | A W3C working group joins WHATWG on HTML5 |
| 2009 | XHTML 2.0 abandoned |
| 2014 | HTML5 becomes a W3C Recommendation (5.1 in 2016, 5.2 in 2017) |
| 2019 | W3C and WHATWG agree on one spec: the WHATWG **HTML Living Standard** |

> [!tip] Today
> There is no "HTML5" or "HTML6" release anymore. HTML is a living standard ([html.spec.whatwg.org](https://html.spec.whatwg.org)) that is updated continuously. "HTML5" now just means modern HTML.

### HTML5 Goals

- One language with two syntaxes: HTML or XML.
- A processing model that works with earlier HTML (backward compatible).
- Better, semantic markup for documents.
- Markup and APIs for web apps: storage, audio, video, canvas, offline use, drag and drop.
- Separate rules for browsers and authors: browsers must still render old elements, but authors must not use them (`<font>`, `<center>`, `<frame>`, `<marquee>`).

## HTML vs XHTML

|            | HTML syntax                       | XML syntax (XHTML)                    |
| ---------- | --------------------------------- | ------------------------------------- |
| Media type | `text/html`                       | `application/xhtml+xml`               |
| First line | `<!DOCTYPE html>`                 | `<?xml version="1.0"?>`               |
| Tag case   | Any                               | Lowercase only                        |
| End tags   | Some optional                     | Every element closed                  |
| Attributes | Quotes optional                   | Value required, always quoted         |
| On error   | Browser recovers (spec-defined)   | Parser stops, page breaks             |

The course suggests XHTML when you use **XSLT** to generate other documents from your pages.

> [!warning] Legacy
> Almost no site serves XHTML today. Use HTML syntax, but still write lowercase, quoted, closed tags; a formatter such as Prettier does this for you. Browsers are dropping XSLT support (Chrome announced removal in 2025; final date unverified).

## Page Structure

- `<!DOCTYPE html>`: must be the first line. It isn't a tag; it tells the browser to use standards mode. Without it the browser falls back to **quirks mode** (old, inconsistent rendering).
- `<html>`: root element; contains everything else.
- `<head>`: information for the browser and search engines (not shown on the page).
- `<body>`: everything the user sees.

```html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Page title</title>
  <meta name="description" content="One-line summary for search results">
  <link rel="stylesheet" href="styles.css">
  <script src="app.js" defer></script>
</head>
<body>
  <header>…</header>
  <main>…</main>
  <footer>…</footer>
</body>
</html>
```

| Line | Why |
| ---- | --- |
| `lang="en"` | Screen readers and translation tools |
| `charset="utf-8"` | Characters display correctly |
| `viewport` | Without it, phones show a zoomed-out desktop page |
| `title` | Browser tab text; required |
| `description` | Snippet shown in search results |
| `defer` | Script downloads in parallel and runs after HTML is parsed |

## Common Elements

| Element | Use |
| ------- | --- |
| `<!-- … -->` | Comment, not displayed |
| `<h1>` … `<h6>` | Headings by importance. One `<h1>` per page; don't skip levels |
| `<p>` | Paragraph (block element; the gap comes from CSS margin) |
| `<br>` | Line break inside text (addresses, poems). Not for spacing |
| `<a href="url">` | Link. `target="_blank"` opens a new tab |
| `<ul>` / `<ol>` + `<li>` | Bulleted / numbered list |
| `<table>` `<tr>` `<th>` `<td>` | Table, row, header cell, data cell |
| `<img src alt width height>` | Image; `alt` is required |
| `<link rel="stylesheet">` | External CSS file |
| `<meta name content>` | Page metadata (author, description) |
| `<script>` | JavaScript, inline or `src="file.js"` |
| `<div>` | Generic box with no meaning, used for styling |

**Links within a page**

```html
<a href="#">Top of page</a>           <!-- "#" or "#top" jumps to the top -->
<a href="#section">Go to section</a>
<h2 id="section">Section</h2>
```

**Images:** `src` takes a URL or a path relative to the HTML file. `alt` is read by screen readers and shown if the image fails to load; use `alt=""` for purely decorative images.

> [!tip] Industry practice
> - Use semantic elements before `<div>`: `<header>` `<nav>` `<main>` `<section>` `<article>` `<aside>` `<footer>`. Better accessibility, SEO and readability.
> - Keep `width` and `height` on images so the page doesn't jump while loading; add `loading="lazy"` to images below the fold.
> - Tables only for tabular data, never for layout; add `<caption>`, `<thead>`, `<tbody>`.
> - Browsers now add `rel="noopener"` to `target="_blank"` links automatically; many teams still write `rel="noopener noreferrer"`.

## Document Object Model (DOM)

- The browser (the **user agent**) parses HTML into the **DOM tree**: an in-memory tree of nodes (doctype, element, text and comment nodes).
- JavaScript reads and changes the page through the DOM.
- Each loaded page becomes a `Document` object, available to scripts as `document`.

| Accessor / method | Returns |
| ----------------- | ------- |
| `document.head` | The `<head>` element, or `null` |
| `document.body` | The `<body>` element |
| `document.images` | All `<img>` elements (`HTMLCollection`) |
| `document.scripts` | All `<script>` elements (`HTMLCollection`) |
| `document.getElementById('id')` | One element, or `null` |
| `document.getElementsByTagName('p')` | Live `HTMLCollection` (updates as the page changes) |
| `document.querySelector('.item')` | First match for a CSS selector, or `null` |
| `document.querySelectorAll('li')` | Static `NodeList` of all matches |

> [!tip] Industry practice
> `querySelector` / `querySelectorAll` are the everyday choice: one syntax for ids, classes and tags.

## HTML5 Features & APIs

| Feature | What it does |
| ------- | ------------ |
| Semantic elements | Define page structure (`<header>`, `<main>`, `<article>`, …) |
| `<video>`, `<audio>` | Media without plugins |
| `<canvas>` | Drawing and animation with JavaScript |
| Input types | `email`, `number`, `date`, `datetime-local`, `tel`, `url`, `range`, `color` |
| Built-in validation | `required`, `min`, `max`, `pattern`; no script needed |
| Web Storage | `localStorage` (persists), `sessionStorage` (until the tab closes); about 5 MB, strings only |
| Web Workers | Heavy JavaScript in the background without freezing the page |
| Service Workers | Offline support, caching, push notifications |

**Why HTML5 suits web apps:** every device has a browser that supports it; rich APIs for media, drawing and animation; efficient HTML and CSS with fewer images load faster; `<title>` and `<meta name="description">` help search visibility.

> [!warning] Security
> - Browser validation is for user experience only. Always validate again on the server.
> - Any script on the page can read `localStorage`, so never store login tokens there. Use IndexedDB for larger structured data.

## Scripting

- Add JavaScript with `<script>`, either inline or as a separate file (`src`).
- Uses: form validation, changing content dynamically, image manipulation.
- Scripting runs only if the browser supports it **and** the user has it enabled. Rule: use scripting, don't depend on it. This is called **progressive enhancement**.

```js
// Course's textChecker example, modern form
const value = document.querySelector('#textField1').value.trim();
if (value === '') {
  // show an error message next to the field
}
```

> [!tip] Industry practice
> - Load scripts with `defer` or `type="module"`.
> - Use `alert()` only in demos: show messages in the page and debug with `console.log()`.
> - Most modern apps (React and similar) do require JavaScript; they use server-side rendering so content appears before scripts run.

## Iframe Sandbox

- **Mashup**: a page that pulls content from several sites, usually with `<iframe>`.
- An `<iframe>` without `sandbox` lets the embedded content run scripts with your page's permissions; this is how unwanted ads and third-party scripts get in.

```html
<iframe src="https://other.site" sandbox></iframe>                <!-- every restriction on -->
<iframe src="https://other.site" sandbox="allow-scripts"></iframe> <!-- allow only what's needed -->
```

- `sandbox` exists only on `<iframe>`. To sandbox a whole page, use the HTTP header `Content-Security-Policy: sandbox`.

> [!warning] Common mistake
> Never combine `allow-scripts` with `allow-same-origin` for content from your own site: the frame can then remove its own sandbox.

## Browser Support

- Not every browser supports every HTML5/CSS3 feature, and support grows with each release.
- **caniuse.com** support tables: numbers are browser versions; green = full, olive = partial, red = none.
- **Baseline** (shown on MDN and web.dev): "Widely available" means the feature has worked in all major browsers for 30+ months, so it's safe without a fallback.
- Test on all three browser engines: **Blink** (Chrome, Edge, Opera, Brave), **WebKit** (Safari), **Gecko** (Firefox).
- Unsupported features degrade: an unknown input type becomes a plain text field.
- Add fallbacks, e.g. a download link inside `<video>` for browsers that can't play it.

**Feature detection**

```js
const input = document.createElement('input');
input.setAttribute('type', 'date');
const supported = input.type === 'date'; // unsupported types fall back to "text"
```

In CSS: `@supports (display: grid) { … }`

## CSS & Workflow

- CSS keeps style and design consistent across the site. Details: [[CSS Overview & HTML5 Elements]].
- Layout approaches: **fluid**, **fixed**, **flexbox** (one dimension: a row or a column), **grid** (two dimensions). Fixed-width layouts are legacy; modern sites are responsive (flexbox + grid + media or container queries). Module 1 only names these.
- Centering, the classic beginner problem:

```css
.parent { display: flex; justify-content: center; align-items: center; }
/* or */
.parent { display: grid; place-items: center; }
```

- Validate often: [validator.w3.org](https://validator.w3.org) and browser DevTools. In projects, add a formatter and linters (Prettier, Stylelint, ESLint) and run Lighthouse audits for performance, accessibility and SEO.

| Framework | Status today |
| --------- | ------------ |
| Bootstrap | Still widely used; v5 dropped jQuery |
| Foundation | Steep learning curve; little activity now (unverified) |
| Materialize | Community project based on Google's Material Design, not made by Google; largely unmaintained |
| UIkit | A web CSS framework, unrelated to Apple's UIKit for iOS |
| Tailwind CSS | Common choice for new projects (per State of CSS surveys; latest numbers not re-checked) |

Plain modern CSS (flexbox, grid, custom properties, nesting) is enough for many sites; a framework is optional.

## Outdated in the Course

| Course says | Current reality |
| ----------- | --------------- |
| `<!DOCTYPE html>` is not required | Required; without it browsers use quirks mode |
| Input type `datetime` | Removed; use `datetime-local` |
| HTML5 API for offline apps (AppCache) | Removed; use Service Workers |
| SEO uses keywords from meta tags | Google has ignored `<meta name="keywords">` since 2009 |
| Safari and IE don't support `type="date"`; Firefox shows a text field | IE retired in 2022; Safari (14.1+, 2021) and Firefox support it |
| Use Chrome for the best HTML5 support | You don't choose the user's browser: test all three engines and check Baseline |
| Put `sandbox` on any tag that embeds content | Only exists on `<iframe>` |
| `getElementsByTagName` returns a NodeList | Returns a live `HTMLCollection` |
| Cheatsheet `<img>` has no `alt` | `alt` is required |
| `<p>` "places a line break after the text" | Block element; the gap is CSS margin |
| XML is "primarily to display documents" | XML stores and transports data (mostly replaced by JSON in web APIs); HTML displays |
| Materialize is "from Google"; UIkit is "for iOS" | See the framework table above |

## Misconceptions to Fix

From my answers in the module's dialogue session.

| I said | Correct |
| ------ | ------- |
| HTML5 was made by "w3schools and WHATWG" | **W3C** (World Wide Web Consortium). W3Schools is a tutorial site, not a standards body |
| `<head>` informs the server | `<head>` is read by the browser, search engines and link previews; the server never reads it |
| A request "tells the SEO to search for the resource" | The browser looks up the domain (DNS) and sends an HTTP request; the server returns the HTML. SEO is unrelated |
| `Document.Element()` | `document.createElement('tag')` |
| `sandbox` goes in `<head>` | `sandbox` is an attribute on `<iframe>` |
| HTML5 was made to support older versions | Backward compatibility was a rule; the goals were web apps, semantic markup and exact parsing rules |

## Glossary

- **API**: Application Programming Interface; here, the functions a browser exposes to JavaScript.
- **Baseline**: label telling you a web feature works in all major browsers.
- **DOM**: Document Object Model; the browser's tree representation of a page.
- **Feature detection**: checking in code whether the browser supports something before using it.
- **Progressive enhancement**: the page works without extras; JavaScript and new features improve it when available.
- **Quirks mode**: legacy rendering browsers use when `<!DOCTYPE html>` is missing.
- **User agent**: the browser, or any program that reads the page.
- **Web Storage APIs**: `localStorage` and `sessionStorage` for storing data in the browser.
- **XML**: eXtensible Markup Language; you define your own tags to store and transport data.
- **XHTML**: HTML written with strict XML rules.
