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

import NativeSplashScreen from './src/specs/NativeSplashScreen';

if (!NativeSplashScreen) throw new Error('SplashScreen was not registered');
export default NativeSplashScreen;
