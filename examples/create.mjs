// Generate a clean app outside the checkout. Only the splash integration is kept here.
import assert from 'node:assert/strict';
import {execFileSync} from 'node:child_process';
import {createHash} from 'node:crypto';
import {copyFileSync, mkdirSync, readFileSync, renameSync, unlinkSync, writeFileSync} from 'node:fs';
import {dirname, join, resolve} from 'node:path';
import {fileURLToPath} from 'node:url';

const templates = new Map([
  ['0.81.0', {
    sha256: '149ece119fc1fce03b3c258fd11245a8b3bd41b7b6ce2867f77a2fd1bcef41f0',
    gradle: 'bd71102213493060956ec229d946beee57158dbd89d0e62b91bca0fa2c5f3531',
    delegate: 'AppDelegate.swift',
    start: 'launchOptions: launchOptions',
  }],
  ['0.84.0', {
    sha256: '76f2fe1b53836843369d6e58844928dbad8697ccf22e049b324e141f1e5d2d77',
    gradle: '8fad3d78296ca518113f3d29016617c7f9367dc005f932bd9d93bf45ba46072b',
    delegate: 'AppDelegate.swift',
    start: 'launchOptions: launchOptions',
  }],
  ['0.89.0', {
    sha256: 'ab41cf00c663d7332bbc5d1bcdc799056afa80fbad6dab6e11cc78374b3d02c0',
    gradle: '2ab2958f2a1e51120c326cad6f385153bb11ee93b3c216c5fccebfdfbb7ec6cb',
    delegate: 'SceneDelegate.swift',
    start: 'connectionOptions: connectionOptions',
  }],
]);

const [output, version = '0.89.0'] = process.argv.slice(2);
const template = templates.get(version);
if (!output || !template) {
  console.error('Usage: node examples/create.mjs <new-directory> [0.81.0|0.84.0|0.89.0]');
  process.exit(1);
}
const dest = resolve(output);
try {
  mkdirSync(dest);
} catch (error) {
  if (error.code !== 'EEXIST') throw error;
  console.error(`Already exists: ${dest}\nChoose a new directory or open the existing demo. No files were changed.`);
  process.exit(1);
}
const path = file => join(dest, file);
const read = file => readFileSync(path(file), 'utf8');
const write = (file, data) => writeFileSync(path(file), data);
const copy = (src, file) => copyFileSync(new URL(src, import.meta.url), path(file));
function replace(file, before, after) {
  const source = read(file);
  assert(source.includes(before), 'Unexpected template in ' + file);
  write(file, source.replaceAll(before, after));
}

const url = 'https://registry.npmjs.org/@react-native-community/template/-/template-' + version + '.tgz';
const response = await fetch(url, {redirect: 'error', signal: AbortSignal.timeout(60000)});
assert(response.ok, 'Template download failed with HTTP ' + response.status);
const bytes = Buffer.from(await response.arrayBuffer());
assert.equal(createHash('sha256').update(bytes).digest('hex'), template.sha256);
write('template.tgz', bytes);
const files = [
  'android', 'ios', 'app.json', 'index.js', 'package.json', '_gitignore', '_watchmanconfig',
  'babel.config.js', 'metro.config.js', 'Gemfile',
];
execFileSync('tar', ['-xzf', 'template.tgz', '--strip-components=2',
  ...files.map(name => 'package/template/' + name)], {cwd: dest});
unlinkSync(path('template.tgz'));
renameSync(path('_gitignore'), path('.gitignore'));
renameSync(path('_watchmanconfig'), path('.watchmanconfig'));
renameSync(path('ios/_xcode.env'), path('ios/.xcode.env'));

const pkg = JSON.parse(read('package.json'));
assert.equal(pkg.dependencies['react-native'], version);
for (const name of Object.keys(pkg.devDependencies)) {
  if (!/^(@babel\/|@react-native-community\/cli|@react-native\/(babel-preset|metro-config|community-cli-plugin))/.test(name)) {
    delete pkg.devDependencies[name];
  }
}
// Exercise the files a user gets from npm on every React Native version.
const args = ['pack', '--json', '--ignore-scripts', '--pack-destination', dest];
const options = {cwd: fileURLToPath(new URL('../', import.meta.url)), encoding: 'utf8'};
const npm = join(dirname(process.execPath), 'node_modules/npm/bin/npm-cli.js');
const result = process.platform === 'win32'
  ? execFileSync(process.execPath, [npm, ...args], options)
  : execFileSync('npm', args, options);
const [archive] = JSON.parse(result);
assert.equal(archive.name, 'react-native-splash-screen');
console.log('Testing checkout archive', archive.integrity);
function copyTemplate(name, file) {
  const bytes = execFileSync('tar', ['-xOf', archive.filename, 'package/examples/' + name], {cwd: dest});
  assert(bytes.length > 0, 'Empty template: ' + name);
  write(file, bytes);
}
pkg.dependencies = {
  react: pkg.dependencies.react,
  'react-native': version,
  'react-native-splash-screen': 'file:./' + archive.filename,
};
delete pkg.scripts.lint;
delete pkg.scripts.test;
write('package.json', JSON.stringify(pkg, null, 2) + '\n');
copy('App.js', 'App.js');

const main = 'android/app/src/main';
const activity = main + '/java/com/helloworld/MainActivity.kt';
replace(activity, 'import com.facebook.react.ReactActivity\n',
  'import android.os.Bundle\nimport org.devio.rn.splashscreen.SplashScreen\nimport com.facebook.react.ReactActivity\n');
replace(activity, 'class MainActivity : ReactActivity() {', `class MainActivity : ReactActivity() {
  override fun onCreate(savedInstanceState: Bundle?) {
    SplashScreen.show(this)
    super.onCreate(savedInstanceState)
  }
`);
mkdirSync(path(main + '/res/layout'), {recursive: true});
copyTemplate('launch_screen.xml', main + '/res/layout/launch_screen.xml');
const wrapper = 'android/gradle/wrapper/gradle-wrapper.properties';
write(wrapper, read(wrapper).trimEnd() + '\ndistributionSha256Sum=' + template.gradle + '\n');

// Reuse a single top-level XIB view for both UIKit launch and the temporary overlay.
const project = 'ios/HelloWorld.xcodeproj/project.pbxproj';
replace(project, 'LaunchScreen.storyboard', 'LaunchScreen.xib');
replace(project, 'file.storyboard', 'file.xib');
replace(project, 'SWIFT_VERSION = 5.0;',
  'SWIFT_OBJC_BRIDGING_HEADER = "HelloWorld/Bridging-Header.h";\n\t\t\t\tSWIFT_VERSION = 5.0;');
write('ios/HelloWorld/Bridging-Header.h', '#import "RNSplashScreen.h"\n');
unlinkSync(path('ios/HelloWorld/LaunchScreen.storyboard'));
copyTemplate('LaunchScreen.xib', 'ios/HelloWorld/LaunchScreen.xib');
const start = template.start + '\n    )';
replace('ios/HelloWorld/' + template.delegate, start, start + `
    if let window = window {
      RNSplashScreen.showSplash("LaunchScreen", inRootView: window)
    }`);
console.log(`Created React Native ${version} in ${dest}`);
console.log('In that directory, run npm install --ignore-scripts, then npm start.');
console.log('In a second terminal there, run npm run android, or install Pods and run npm run ios on macOS.');
console.log('Look for Welcome home. Tap Taps 0 to see Taps 1.');
