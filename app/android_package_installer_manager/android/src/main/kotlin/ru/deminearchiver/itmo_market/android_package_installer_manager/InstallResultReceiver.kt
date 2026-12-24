package ru.deminearchiver.itmo_market.android_package_installer_manager

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Plugin-internal explicit [BroadcastReceiver] receiving Android
 * [android.content.pm.PackageInstaller] session commit results.
 *
 * Registered in the plugin's own `AndroidManifest.xml` with
 * `android:exported="false"` so host apps require zero `MainActivity` intent
 * filter boilerplate and Android 14+ mutable `PendingIntent` security rules are
 * satisfied.
 */
class InstallResultReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val appContext = context.applicationContext ?: context
        PackageInstallerCoordinator.handleInstallResult(appContext, intent)
    }
}
