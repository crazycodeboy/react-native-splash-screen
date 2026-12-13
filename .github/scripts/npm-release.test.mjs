import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { checkContents, checkManifest, checkRelease, releaseFiles, waitForArchive } from './npm-release.mjs';

const name = 'react-native-splash-screen';
const manifest = { name, version: '3.10.0', repository: { url: 'git+https://github.com/crazycodeboy/' + name + '.git' } };
const candidate = { version: manifest.version, integrity: 'sha512-reviewed' };
const registry = { name, versions: { '3.9.0': {} }, 'dist-tags': { latest: '3.9.0' } };

const read = file => readFileSync(new URL('../../' + file, import.meta.url), 'utf8').replaceAll('\r\n', '\n');

test('keep both quickstarts in sync with the shipped layouts', () => {
  const en = read('README.md');
  const zh = read('README.zh.md');
  const blocks = text => text.match(/^```[^\n]*\n[\s\S]*?\n```/gm);
  assert.deepEqual(blocks(en), blocks(zh));
  for (const guide of [en, zh]) {
    for (const file of ['launch_screen.xml', 'LaunchScreen.xib']) {
      assert(guide.includes('node_modules/' + name + '/examples/' + file), 'Missing install path for ' + file);
    }
    assert(guide.includes(read('examples/launch_screen.xml').trim()));
    assert(guide.includes('SplashScreen.hide();'));
  }
});

test('reject missing starter files and accidental development files', () => {
  checkContents([...releaseFiles].reverse());
  for (const file of ['examples/LaunchScreen.xib', 'examples/launch_screen.xml', 'ios/RNSplashScreen.h']) {
    assert.throws(() => checkContents(releaseFiles.filter(f => f !== file)), /archive contents/);
  }
  assert.throws(() => checkContents([...releaseFiles, 'examples/create.mjs']), /archive contents/);
});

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

const root = 'https://registry.npmjs.org/' + name;
const archive = Buffer.from('approved archive');
const integrity = 'sha512-' + createHash('sha512').update(archive).digest('base64');
const approval = { version: candidate.version, integrity };
const latest = {
  name, version: approval.version,
  dist: { integrity, tarball: root + '/-/' + name + '-' + approval.version + '.tgz' },
};
const missing = () => new Response(null, { status: 404 });

test('wait for the public archive after npm updates latest', async () => {
  const responses = [missing(), Response.json({ name, version: '3.9.0' }),
    Response.json(latest), missing(), Response.json(latest), new Response(archive)];
  const urls = [];
  let elapsed = 0;
  await waitForArchive(approval, {
    request(url) { urls.push(url); return responses.shift(); },
    pause(ms) { elapsed += ms; },
    now: () => elapsed,
  });
  assert.equal(elapsed, 45000);
  const meta = root + '/latest';
  assert.deepEqual(urls, [meta, meta, meta, latest.dist.tarball, meta, latest.dist.tarball]);
});

test('stop polling after the verification window without a registry write', async () => {
  let elapsed = 0;
  await assert.rejects(waitForArchive(approval, {
    request(url, options) {
      assert.equal(url, root + '/latest');
      assert.equal(options.method ?? 'GET', 'GET');
      return missing();
    },
    pause(ms) { elapsed += ms; },
    now: () => elapsed,
  }), /retry verification only/);
  assert.equal(elapsed, 8 * 60 * 1000);
});

test('do not retry a wrong package, wrong digest, unexpected URL or access error', async () => {
  for (const responses of [
    [Response.json({ ...latest, name: 'another-package' })],
    [Response.json({ ...latest, dist: { ...latest.dist, integrity: 'wrong' } })],
    [Response.json({ ...latest, dist: { ...latest.dist, tarball: root + '/wrong' } })],
    [Response.json(latest), new Response('wrong bytes')],
    [new Response(null, { status: 403 })],
  ]) {
    let pauses = 0;
    await assert.rejects(waitForArchive(approval, {
      request: () => responses.shift(),
      pause() { pauses++; throw Error('Unexpected retry'); },
    }), { name: 'AssertionError' });
    assert.equal(pauses, 0);
    assert.equal(responses.length, 0);
  }
});
