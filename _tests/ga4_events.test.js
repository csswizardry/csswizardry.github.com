import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';

const source = fs.readFileSync(new URL('../_includes/head.html', import.meta.url), 'utf8');
const start = source.lastIndexOf('<script>', source.indexOf('const productionHost'));
const end = source.indexOf('</script>', start);
const ga4Script = source.slice(start + '<script>'.length, end);

class FakeElement {
  constructor(href, { sidebar = false } = {}) {
    const url = new URL(href);
    this.protocol = url.protocol;
    this.pathname = url.pathname;
    this.origin = url.origin;
    this.sidebar = sidebar;
  }
  closest(selector) {
    if (selector === 'a') return this;
    return this.sidebar && selector === '[data-sctrack="cta-sidebar"]' ? this : null;
  }
}

function run(url = 'https://csswizardry.com/contact/', userAgent = 'Mozilla/5.0') {
  const listeners = {};
  const messages = [];
  const location = new URL(url);
  const pageClass = location.pathname === '/contact/' ? 'page--contact' :
    location.pathname.startsWith('/2026/') ? 'page--post' : 'page--services';
  const document = {
    documentElement: { classList: { contains: (name) => name === pageClass } },
    createElement: () => ({}),
    head: { append: (script) => messages.push(['script', script.src]) },
    addEventListener: (name, fn) => { listeners[name] = fn; },
    querySelectorAll: () => []
  };
  const context = { URL, URLSearchParams, Set, Element: FakeElement, document, location, navigator: { userAgent } };
  context.window = context;
  context.addEventListener = (name, fn) => { listeners[`window:${name}`] = fn; };
  vm.runInNewContext(ga4Script, context);
  return { context, listeners, messages };
}

test('eligible production page sends one config and intent payloads', () => {
  const { context, listeners } = run();
  const calls = context.window.dataLayer;
  assert.equal(calls.filter((call) => call[0] === 'config').length, 1);
  assert.equal(calls.filter((call) => call[1] === 'page_view').length, 0);
  listeners.click({ target: new FakeElement('mailto:csswizardry@gmail.com') });
  assert.equal(JSON.stringify(Array.from(calls.at(-1))), JSON.stringify(['event', 'contact_email_click', { service: 'general_enquiry', cta_location: 'contact_page' }]));
  listeners.click({ target: new FakeElement('https://calendly.com/csswizardry/30min') });
  assert.equal(JSON.stringify(Array.from(calls.at(-1))), JSON.stringify(['event', 'booking_link_click', { service: 'free_call', cta_location: 'contact_page' }]));
});

test('non-production and synthetic pages do not initialise GA4', () => {
  for (const [url, ua] of [
    ['https://www.csswizardry.com/'], ['https://example.test/'],
    ['https://csswizardry.com/?speedCurveSynthetic'], ['https://csswizardry.com/', 'Mozilla/5.0 PTST/SpeedCurve/123']
  ]) {
    const { context, messages } = run(url, ua);
    assert.equal(context.dataLayer, undefined, url);
    assert.deepEqual(messages, [], url);
  }
});

test('email and Calendly routes are scoped and completion is origin/source checked and deduplicated', () => {
  const { context, listeners } = run('https://csswizardry.com/advisory-sessions/');
  const calls = context.window.dataLayer;
  listeners.click({ target: new FakeElement('mailto:other@example.com') });
  listeners.click({ target: new FakeElement('https://calendly.com/other/event') });
  assert.equal(calls.filter((call) => call[0] === 'event').length, 0);
  const iframe = { src: 'https://calendly.com/csswizardry/consultation', contentWindow: {} };
  context.document.querySelectorAll = () => [iframe];
  const message = { origin: 'https://calendly.com', source: iframe.contentWindow, data: { event: 'calendly.event_scheduled', payload: { event: { uri: 'booking-1' } } } };
  listeners['window:message']({ ...message, source: {}, data: { event: message.data.event, payload: { event: { uri: 'booking-wrong-source' } } } });
  listeners['window:message']({ ...message, origin: 'https://evil.example', data: { event: message.data.event, payload: { event: { uri: 'booking-wrong-origin' } } } });
  listeners['window:message'](message);
  listeners['window:message'](message);
  assert.equal(JSON.stringify(Array.from(calls.at(-1))), JSON.stringify(['event', 'booking_completed', { service: 'advisory_session', cta_location: 'inline_embed' }]));
  assert.equal(calls.filter((call) => call[1] === 'booking_completed').length, 1);
  listeners['window:message']({ ...message, data: { event: message.data.event, payload: { event: { uri: 'booking-2' } } } });
  assert.equal(calls.filter((call) => call[1] === 'booking_completed').length, 2);
});

test('subjectless Sentinel email and article sidebar use exact service and location values', () => {
  const { context, listeners } = run('https://csswizardry.com/sentinel/');
  const calls = context.window.dataLayer;
  listeners.click({ target: new FakeElement('mailto:csswizardry@gmail.com') });
  assert.equal(JSON.stringify(Array.from(calls.at(-1))), JSON.stringify(['event', 'contact_email_click', { service: 'sentinel', cta_location: 'service_page' }]));
  const article = run('https://csswizardry.com/2026/08/example/');
  article.listeners.click({ target: new FakeElement('mailto:csswizardry@gmail.com', { sidebar: true }) });
  assert.equal(JSON.stringify(Array.from(article.context.window.dataLayer.at(-1))), JSON.stringify(['event', 'contact_email_click', { service: 'general_enquiry', cta_location: 'article_sidebar' }]));
});
