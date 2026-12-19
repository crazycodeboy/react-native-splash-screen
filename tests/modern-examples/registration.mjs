import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {join} from 'node:path';
import {test} from 'node:test';
import {SourceTextModule, SyntheticModule} from 'node:vm';

const root = process.argv[2] || '.';
const file = path => readFileSync(join(root, path), 'utf8');
const pkg = JSON.parse(file('package.json'));
const entry = file(pkg.main);

test('Codegen contract and both native registrations agree on the JS name', () => {
  assert.equal(pkg.codegenConfig.type, 'modules');
  const spec = file(join(pkg.codegenConfig.jsSrcsDir, 'NativeSplashScreen.ts'));
  assert(spec.includes("TurboModuleRegistry.get<Spec>('SplashScreen')"));
  assert.equal(pkg.codegenConfig.android.javaPackageName, 'org.devio.rn.splashscreen');
  for (const method of ['show', 'hide']) {
    assert(spec.includes(method + '(): void;'));
    assert(file(pkg.types).includes('static ' + method + '(): void;'));
  }
  assert(file('ios/RNSplashScreen.mm').includes('RCT_EXPORT_MODULE(SplashScreen)'));
  assert(file('ios/SplashScreen.xcodeproj/project.pbxproj').includes('path = RNSplashScreen.mm;'));
  assert(file('android/src/legacy/java/org/devio/rn/splashscreen/SplashScreenModule.java')
    .includes('NAME = "SplashScreen"'));
});

async function resolveSplash(registry, modules) {
  const rn = new SyntheticModule(['NativeModules', 'TurboModuleRegistry'], function () {
    this.setExport('NativeModules', modules);
    this.setExport('TurboModuleRegistry', registry);
  });
  const js = new SourceTextModule(entry);
  await js.link(name => {
    assert.equal(name, 'react-native');
    return rn;
  });
  await js.evaluate();
  return js.namespace.default;
}

for (const [label, registry] of [
  ['legacy React Native', undefined],
  ['incomplete registry mock', {}],
  ['interop fallback', {get: () => null}],
]) {
  test(label + ' uses the original native module', async () => {
    const original = {show() {}, hide() {}};
    assert.equal(await resolveSplash(registry, {SplashScreen: original}), original);
  });
}

test('TurboModule resolves once without reading the bridge fallback', async () => {
  const calls = [];
  const native = {show: () => calls.push('show'), hide: () => calls.push('hide')};
  const splash = await resolveSplash({get(name) { calls.push(name); return native; }}, {
    get SplashScreen() { throw new Error('Unexpected bridge lookup'); },
  });
  splash.show();
  splash.hide();
  assert.deepEqual(calls, ['SplashScreen', 'show', 'hide']);
});

test('native initialization errors remain visible', async () => {
  await assert.rejects(resolveSplash({get() { throw new Error('init failed'); }}, {SplashScreen: {}}),
    /init failed/);
});
