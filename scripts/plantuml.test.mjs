import { test } from 'node:test';
import assert from 'node:assert/strict';
import { plantumlSources, unsafeInSvg } from './plantuml.mjs';

test('extracts only the plantuml fences, in order', () => {
  const text = '# t\n\n```plantuml\n@startuml\nA --> B\n@enduml\n```\n\n```text\nx\n```\n\n```plantuml\n@startuml\n@enduml\n```\n';

  assert.deepEqual(plantumlSources(text), ['@startuml\nA --> B\n@enduml\n', '@startuml\n@enduml\n']);
});

test('returns nothing when there is no plantuml fence', () => {
  assert.deepEqual(plantumlSources('```circuit\n```\n'), []);
});

const svg = (body) => `<?xml version="1.0"?><svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink">${body}</svg>`;

test('lets ordinary figures, http(s) links and embedded images through', () => {
  assert.equal(unsafeInSvg(svg('<rect width="1"/><text>on = 5 V, only=1</text>')), null);
  assert.equal(unsafeInSvg(svg('<a href="https://example.com/a" xlink:href="https://example.com/a"><text>x</text></a>')), null);
  assert.equal(unsafeInSvg(svg('<a href="#top"><text>x</text></a><image xlink:href="data:image/png;base64,AAAA"/>')), null);
});

test('refuses javascript: links, script elements and event attributes', () => {
  assert.match(unsafeInSvg(svg('<a href="javascript:alert(1)" target="_top"><text>CPU</text></a>')), /http\(s\) でないリンク/);
  assert.match(unsafeInSvg(svg('<a xlink:href=" JavaScript:alert(1)"><text>CPU</text></a>')), /http\(s\) でないリンク/);
  assert.match(unsafeInSvg(svg('<a href="data:text/html,x"><text>CPU</text></a>')), /http\(s\) でないリンク/);
  assert.match(unsafeInSvg(svg('<script>alert(1)</script>')), /script/);
  assert.match(unsafeInSvg(svg('<rect onclick="alert(1)"/>')), /onclick/);
});

test('does not look inside the trailing comment that carries the diagram source', () => {
  assert.equal(unsafeInSvg(svg('<rect/><!--MD5=[x]\n@startuml\nA -> B : <a href="javascript:x"> onload=1\n@enduml\n-->')), null);
});
