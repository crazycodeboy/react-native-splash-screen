package com.helloworld

import android.content.Intent
import android.os.Bundle
import com.facebook.react.ReactActivity
import com.facebook.react.defaults.DefaultReactActivityDelegate
import org.devio.rn.splashscreen.SplashScreen

class MainActivity : ReactActivity() {
  override fun getMainComponentName() = "HelloWorld"

  override fun createReactActivityDelegate() =
      DefaultReactActivityDelegate(this, mainComponentName, false)

  override fun onCreate(savedInstanceState: Bundle?) {
    SplashScreen.show(this, R.style.LaunchTheme, false)
    super.onCreate(savedInstanceState)
  }

  override fun onNewIntent(intent: Intent) {
    super.onNewIntent(intent)
    if (intent.getBooleanExtra("recreate", false)) recreate()
  }
}
