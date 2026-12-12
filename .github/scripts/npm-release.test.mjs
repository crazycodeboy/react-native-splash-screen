import assert from 'node:assert/strict';
import { test } from 'node:test';
import { checkManifest, checkRelease } from './npm-release.mjs';

const name = 'react-native-splash-screen';
const manifest = { name, version: '3.10.0', repository: { url: 'git+https://github.com/crazycodeboy/' + name + '.git' } };
const candidate = { version: manifest.version, integrity: 'sha512-reviewed' };
const registry = { name, versions: { '3.9.0': {} }, 'dist-tags': { latest: '3.9.0' } };

test('a stable version newer than latest passes with the matching tag and digest', () => {
  checkManifest(manifest);
  checkRelease(candidate, { ...candidate }, 'commit', 'commit', registry);
});

test('reject an unexpected package, repository or publishing configuration', () => {
  for (const change of [
    { name: 'another-package' }, { repository: { url: 'another-repo' } }, { private: true },
    { publishConfig: { tag: 'next' } }, { version: '3.10.0-rc.1' }, { version: 'v3.10.0' },
  ]) {
    assert.throws(() => checkManifest({ ...manifest, ...change }));
  }
});

test('require both an approved version and the exact archive', () => {
  for (const approval of [{}, { ...candidate, version: '3.11.0' }, { ...candidate, integrity: 'sha512-different' }]) {
    assert.throws(() => checkRelease(candidate, approval, 'commit', 'commit', registry), /approved/);
  }
});

test('reject a tag pointing at another commit', () => {
  assert.throws(() => checkRelease(candidate, candidate, 'old', 'commit', registry), /exact commit/);
});

test('reject a published version even if it is ahead of latest', () => {
  const existing = { ...registry, versions: { [candidate.version]: {} } };
  assert.throws(() => checkRelease(candidate, candidate, 'commit', 'commit', existing), /Already published/);
});

test('reject moving latest backwards', () => {
  for (const version of ['2.99.1', '3.8.5']) {
    const old = { ...candidate, version };
    assert.throws(() => checkRelease(old, old, 'commit', 'commit', registry), /backwards/);
  }
});
