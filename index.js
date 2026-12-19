/**
 * SplashScreen
 * 启动屏
 * from：http://www.devio.org
 * Author:CrazyCodeBoy
 * GitHub:https://github.com/crazycodeboy
 * Email:crazycodeboy@gmail.com
 * @flow
 */
'use strict';

import { NativeModules, TurboModuleRegistry } from 'react-native';

// Keep the JS entry usable by hosts that predate TurboModuleRegistry.
const nativeSplash = TurboModuleRegistry && TurboModuleRegistry.get('SplashScreen');
export default nativeSplash || NativeModules.SplashScreen;
