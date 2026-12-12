// Publishing itself is confined to the manual workflow. This script never writes to npm.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { appendFileSync, chmodSync, mkdtempSync, readFileSync, renameSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { setTimeout as sleep } from 'node:timers/promises';

const name = 'react-native-splash-screen';
const registry = 'https://registry.npmjs.org/' + name;
const stable = /^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$/;
const digest = bytes => 'sha512-' + createHash('sha512').update(bytes).digest('base64');
const readJSON = path => JSON.parse(readFileSync(path, 'utf8'));
const run = (cmd, args, cwd) => execFileSync(cmd, args, { cwd, encoding: 'utf8' }).trim();
const npm = (args, cwd) => process.platform === 'win32'
  ? run(process.execPath, [join(dirname(process.execPath), 'node_modules/npm/bin/npm-cli.js'), ...args], cwd)
  : run('npm', args, cwd);

export function checkManifest(pkg) {
  assert.equal(pkg.name, name);
  assert.match(pkg.version, stable, 'Only stable releases can update latest');
  assert.equal(pkg.repository.url, 'git+https://github.com/crazycodeboy/' + name + '.git');
  assert(!pkg.private && !pkg.publishConfig, 'Unexpected publishing configuration');
}

export function checkRelease(candidate, approval, tagCommit, head, metadata) {
  assert.equal(candidate.version, approval.version, 'Version differs from the approved version');
  assert.equal(candidate.integrity, approval.integrity, 'Archive differs from the approved bytes');
  assert.equal(tagCommit, head, 'Release tag must point to this exact commit');
  assert.equal(metadata.name, name);
  assert(!Object.hasOwn(metadata.versions, candidate.version), 'Already published');
  const latest = metadata['dist-tags'].latest;
  assert.match(latest, stable);
  const current = latest.split('.').map(BigInt);
  const next = candidate.version.split('.').map(BigInt);
  const firstChange = next.findIndex((n, i) => n !== current[i]);
  assert(firstChange >= 0 && next[firstChange] > current[firstChange], 'Would move latest backwards');
}

function pack(pkg, dir) {
  // Git marks these data files executable on Linux. Windows packs them as
  // 0644. Normalize only the disposable runner checkout before hashing.
  if (process.env.GITHUB_ACTIONS === 'true' && process.platform === 'linux') {
    for (const file of [
      'index.js',
      'ios/SplashScreen.xcodeproj/project.pbxproj',
      'ios/SplashScreen.xcodeproj/project.xcworkspace/contents.xcworkspacedata',
    ]) chmodSync(file, 0o644);
  }
  const [archive] = JSON.parse(npm(['pack', '--ignore-scripts', '--json', '--pack-destination', dir]));
  assert.equal(archive.name, name);
  assert.equal(archive.version, pkg.version);
  assert.equal(archive.filename, name + '-' + pkg.version + '.tgz');
  const files = archive.files.map(f => f.path);
  for (const path of ['index.js', 'index.d.ts', 'package.json', 'README.md', 'README.zh.md',
    name + '.podspec', 'android/build.gradle', 'android/src/main/AndroidManifest.xml',
    'android/src/namespace/AndroidManifest.xml', 'ios/RNSplashScreen.m']) {
    assert(files.includes(path), 'Missing from archive: ' + path);
  }
  assert(!files.some(f => /^(\.github|tests|examples|node_modules)\//.test(f)), 'Unexpected development files');
  const source = join(dir, archive.filename);
  assert.equal(digest(readFileSync(source)), archive.integrity);
  renameSync(source, join(dir, 'splash.tgz'));
  const report = [archive.id, process.env.GITHUB_SHA, archive.integrity, files.length + ' files'].join('\n');
  console.log(report);
  if (process.env.GITHUB_STEP_SUMMARY) {
    appendFileSync(process.env.GITHUB_STEP_SUMMARY, '### npm candidate\n\n    ' + report.replaceAll('\n', '\n    ') + '\n');
  }
  return archive;
}

async function get(url, request = fetch, allowMissing = false) {
  const res = await request(url, { redirect: 'error', signal: AbortSignal.timeout(15000) });
  if (allowMissing && res.status === 404) {
    await res.body?.cancel();
    return null;
  }
  assert(res.ok, 'Registry returned HTTP ' + res.status);
  return res;
}

// npm can expose the new dist-tag before the canonical tarball URL works.
// A cached 404 lasted several minutes after publishing 3.3.2. Only retry
// read-only lookups. A bad host, digest or unexpected status fails immediately.
export async function waitForArchive(approval, { request = fetch, pause = sleep, now = Date.now } = {}) {
  const deadline = now() + 8 * 60 * 1000;
  const tarball = registry + '/-/' + name + '-' + approval.version + '.tgz';
  while (now() < deadline) {
    const metadata = await get(registry + '/latest', request, true);
    const latest = await metadata?.json();
    if (latest) {
      assert.equal(latest.name, name);
      if (latest.version === approval.version) {
        assert.equal(latest.dist.integrity, approval.integrity);
        assert.equal(latest.dist.tarball, tarball);
        const archive = await get(tarball, request, true);
        if (archive) {
          assert.equal(digest(Buffer.from(await archive.arrayBuffer())), approval.integrity);
          return;
        }
        console.log('npm metadata is live. Waiting for the archive at its public URL.');
      }
    }
    await pause(15000);
  }
  throw Error('Timed out waiting for npm metadata or archive. Check npm and retry verification only.');
}

export async function verifyPublished(approval, dir) {
  await waitForArchive(approval);
  const cwd = mkdtempSync(join(dir, 'install-'));
  npm(['install', '--prefix', cwd, '--ignore-scripts', '--no-audit', '--no-fund', '--no-save',
    '--legacy-peer-deps', '--no-package-lock', '--prefer-online', '--registry=https://registry.npmjs.org/',
    name + '@' + approval.version], cwd);
  const installed = readJSON(join(cwd, 'node_modules', name, 'package.json'));
  assert.equal(installed.name, name);
  assert.equal(installed.version, approval.version);
  console.log('Verified public archive and installed ' + name + '@' + approval.version);
}

if (import.meta.main) {
  const mode = process.argv[2];
  assert(['check', 'preflight', 'verify'].includes(mode));
  const { RUNNER_TEMP: dir, APPROVED_VERSION: version, APPROVED_INTEGRITY: integrity, GITHUB_SHA: head } = process.env;
  const pkg = readJSON('package.json');
  checkManifest(pkg);
  if (mode === 'verify') {
    assert.equal(pkg.version, version);
    await verifyPublished({ version, integrity }, dir);
  } else {
    const candidate = pack(pkg, dir);
    if (mode === 'preflight') {
      const tag = run('git', ['rev-parse', '--verify', 'refs/tags/v' + pkg.version + '^{commit}']);
      assert.equal(run('git', ['rev-parse', 'HEAD']), head);
      checkRelease(candidate, { version, integrity }, tag, head, await (await get(registry)).json());
    }
  }
}
