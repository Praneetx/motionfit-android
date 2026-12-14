package io.github.praneetx.motionfit

import android.app.Activity
import android.app.Application
import android.os.Bundle

import io.github.praneetx.motionfit.services.ActivityTrackingService
import io.github.praneetx.motionfit.services.NotificationHelper

/**
 * Application-level owner of the app foreground/background signal, mirroring
 * the native MotionfitApplication without Hilt.
 */
class MotionfitApplication : Application() {

    private var startedActivities = 0

    override fun onCreate() {
        super.onCreate()
        NotificationHelper.ensureTrackingChannel(this)
        registerActivityLifecycleCallbacks(object : ActivityLifecycleCallbacks {
            override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) {}
            override fun onActivityStarted(activity: Activity) {
                startedActivities++
                if (startedActivities == 1) {
                    ActivityTrackingService.onAppForeground(this@MotionfitApplication)
                }
            }

            override fun onActivityResumed(activity: Activity) {}
            override fun onActivityPaused(activity: Activity) {}
            override fun onActivityStopped(activity: Activity) {
                startedActivities = Math.max(0, startedActivities - 1)
                if (startedActivities == 0) {
                    ActivityTrackingService.onAppBackground(this@MotionfitApplication)
                }
            }

            override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) {}
            override fun onActivityDestroyed(activity: Activity) {}
        })
    }
}
