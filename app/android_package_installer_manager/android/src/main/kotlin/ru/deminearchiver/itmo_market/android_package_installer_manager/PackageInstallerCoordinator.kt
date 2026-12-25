package ru.deminearchiver.itmo_market.android_package_installer_manager

import android.app.Activity
import android.app.ActivityManager
import android.app.Application
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.Process
import android.os.SystemClock
import java.io.File
import java.io.FileInputStream
import java.lang.ref.WeakReference
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger

internal object PackageInstallerCoordinator {
    internal const val STATUS_UNKNOWN = -2
    private const val BUFFER_SIZE_BYTES = 64 * 1024
    private const val PENDING_CONFIRMATION_TTL_MS = 3L * 60L * 1000L
    private const val ACTION_INSTALL_RESULT =
        "ru.deminearchiver.itmo_market.android_package_installer_manager.ACTION_INSTALL_RESULT"
    private const val EXTRA_PLUGIN_REQUEST_ID =
        "ru.deminearchiver.itmo_market.android_package_installer_manager.EXTRA_REQUEST_ID"

    private data class PendingConfirmation(
        val requestId: Int,
        val sessionId: Int,
        val confirmIntent: Intent,
        val createdAtElapsedMs: Long,
    )

    private val threadCounter = AtomicInteger(1)
    private val nextRequestId = AtomicInteger(1)
    private val ioExecutor: ExecutorService = Executors.newCachedThreadPool { runnable ->
        Thread(runnable, "pkg-installer-io-${threadCounter.getAndIncrement()}").apply {
            isDaemon = true
        }
    }

    private val pendingCallbacks = ConcurrentHashMap<Int, InstallResultCallback>()
    private val activeSessionIds = ConcurrentHashMap<Int, Int>()
    private val pendingConfirmations = ConcurrentHashMap<Int, PendingConfirmation>()

    private val lifecycleRegistered = AtomicBoolean(false)
    private val observedLifecycleCallback = AtomicBoolean(false)

    @Volatile
    private var resumedActivityRef: WeakReference<Activity>? = null

    fun ensureLifecycleRegistered(context: Context) {
        if (!lifecycleRegistered.compareAndSet(false, true)) {
            return
        }
        val app = context.applicationContext as? Application
        if (app == null) {
            lifecycleRegistered.set(false)
            return
        }
        app.registerActivityLifecycleCallbacks(
            object : Application.ActivityLifecycleCallbacks {
                override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) {}
                override fun onActivityStarted(activity: Activity) {}

                override fun onActivityResumed(activity: Activity) {
                    observedLifecycleCallback.set(true)
                    resumedActivityRef = WeakReference(activity)
                    flushPendingConfirmations(activity)
                }

                override fun onActivityPaused(activity: Activity) {
                    observedLifecycleCallback.set(true)
                    if (resumedActivityRef?.get() === activity) {
                        resumedActivityRef = null
                    }
                }

                override fun onActivityStopped(activity: Activity) {}
                override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) {}

                override fun onActivityDestroyed(activity: Activity) {
                    if (resumedActivityRef?.get() === activity) {
                        resumedActivityRef = null
                    }
                }
            },
        )
    }

    private fun flushPendingConfirmations(activity: Activity) {
        if (activity.isFinishing || activity.isDestroyed) return
        val appContext = activity.applicationContext ?: activity
        val now = SystemClock.elapsedRealtime()
        for (requestId in pendingConfirmations.keys.toList()) {
            val pending = pendingConfirmations.remove(requestId) ?: continue
            if (!pendingCallbacks.containsKey(pending.requestId)) {
                abandonQuietly(appContext, pending.sessionId)
                continue
            }
            if (now - pending.createdAtElapsedMs > PENDING_CONFIRMATION_TTL_MS) {
                activeSessionIds.remove(pending.requestId)
                abandonQuietly(appContext, pending.sessionId)
                pendingCallbacks.remove(pending.requestId)?.onResult(
                    PackageInstaller.STATUS_FAILURE_TIMEOUT,
                    "Timed out waiting for app to return to foreground.",
                )
                continue
            }
            try {
                activity.startActivity(pending.confirmIntent)
                // Show one confirmation dialog at a time; any remaining queued
                // prompts will flush when the Activity resumes again.
                return
            } catch (t: Throwable) {
                activeSessionIds.remove(pending.requestId)
                abandonQuietly(appContext, pending.sessionId)
                pendingCallbacks.remove(pending.requestId)?.onResult(
                    PackageInstaller.STATUS_FAILURE,
                    t.message ?: t::class.java.name,
                )
            }
        }
    }

    private fun isProcessImportanceForeground(appContext: Context): Boolean {
        val activityManager =
            appContext.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
                ?: return false
        val myPid = Process.myPid()
        val processes = activityManager.runningAppProcesses ?: return false
        return processes.any {
            it.pid == myPid &&
                it.importance == ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND
        }
    }

    fun installApks(
        context: Context,
        apkPaths: Array<String>,
        installModeCode: Int,
        installReasonCode: Int,
        requireUserAction: Boolean,
        packageSourceCode: Int,
        requestUpdateOwnership: Boolean,
        appPackageName: String?,
        dontKillApp: Boolean,
        callback: InstallResultCallback,
    ) {
        if (apkPaths.isEmpty()) {
            callback.onResult(
                PackageInstaller.STATUS_FAILURE_INVALID,
                "At least one APK file path must be provided.",
            )
            return
        }

        val appContext = context.applicationContext ?: context
        ensureLifecycleRegistered(appContext)
        val pathsCopy = apkPaths.copyOf()

        ioExecutor.execute {
            runInstallSession(
                appContext = appContext,
                apkPaths = pathsCopy,
                installModeCode = installModeCode,
                installReasonCode = installReasonCode,
                requireUserAction = requireUserAction,
                packageSourceCode = packageSourceCode,
                requestUpdateOwnership = requestUpdateOwnership,
                appPackageName = appPackageName,
                dontKillApp = dontKillApp,
                callback = callback,
            )
        }
    }

    fun uninstallPackage(
        context: Context,
        packageName: String,
        callback: InstallResultCallback,
    ) {
        val trimmed = packageName.trim()
        if (trimmed.isEmpty()) {
            callback.onResult(
                PackageInstaller.STATUS_FAILURE_INVALID,
                "Package name must not be empty.",
            )
            return
        }

        val appContext = context.applicationContext ?: context
        ensureLifecycleRegistered(appContext)
        ioExecutor.execute {
            val requestId = nextRequestId.getAndIncrement()
            try {
                val pendingIntent = createResultPendingIntent(appContext, requestId)
                // Register before uninstall() so an immediate broadcast cannot race the map insert.
                pendingCallbacks[requestId] = callback
                appContext.packageManager.packageInstaller.uninstall(
                    trimmed,
                    pendingIntent.intentSender,
                )
            } catch (t: Throwable) {
                pendingCallbacks.remove(requestId)
                val statusCode = when (t) {
                    is SecurityException -> PackageInstaller.STATUS_FAILURE_BLOCKED
                    is IllegalArgumentException -> PackageInstaller.STATUS_FAILURE_INVALID
                    else -> STATUS_UNKNOWN
                }
                callback.onResult(statusCode, t.message ?: t::class.java.name)
            }
        }
    }

    private fun runInstallSession(
        appContext: Context,
        apkPaths: Array<String>,
        installModeCode: Int,
        installReasonCode: Int,
        requireUserAction: Boolean,
        packageSourceCode: Int,
        requestUpdateOwnership: Boolean,
        appPackageName: String?,
        dontKillApp: Boolean,
        callback: InstallResultCallback,
    ) {
        val packageInstaller = appContext.packageManager.packageInstaller
        val requestId = nextRequestId.getAndIncrement()
        var sessionId = -1
        var session: PackageInstaller.Session? = null
        var committed = false

        try {
            val files = apkPaths.map { path ->
                val file = File(path)
                if (!file.exists() || !file.isFile) {
                    throw IllegalArgumentException("APK file does not exist or is not a file: $path")
                }
                file
            }

            val params = buildSessionParams(
                installModeCode = installModeCode,
                installReasonCode = installReasonCode,
                requireUserAction = requireUserAction,
                packageSourceCode = packageSourceCode,
                requestUpdateOwnership = requestUpdateOwnership,
                appPackageName = appPackageName,
                dontKillApp = dontKillApp,
            )

            if (!appPackageName.isNullOrEmpty()) {
                abandonStaleSessionsForPackage(packageInstaller, appPackageName)
            }

            sessionId = packageInstaller.createSession(params)
            activeSessionIds[requestId] = sessionId
            session = packageInstaller.openSession(sessionId)

            files.forEachIndexed { index, file ->
                writeApkToSession(session, file, index)
            }

            val pendingIntent = createResultPendingIntent(appContext, requestId)

            // Register before commit() so an immediate broadcast cannot race the map insert.
            pendingCallbacks[requestId] = callback
            session.commit(pendingIntent.intentSender)
            committed = true
        } catch (t: Throwable) {
            pendingCallbacks.remove(requestId)
            pendingConfirmations.remove(requestId)
            activeSessionIds.remove(requestId)
            if (!committed && sessionId >= 0) {
                runCatching { packageInstaller.abandonSession(sessionId) }
            }
            val statusCode = when (t) {
                is SecurityException -> PackageInstaller.STATUS_FAILURE_BLOCKED
                is IllegalArgumentException -> PackageInstaller.STATUS_FAILURE_INVALID
                else -> STATUS_UNKNOWN
            }
            callback.onResult(statusCode, t.message ?: t::class.java.name)
        } finally {
            runCatching { session?.close() }
        }
    }

    private fun abandonStaleSessionsForPackage(
        packageInstaller: PackageInstaller,
        targetPackageName: String,
    ) {
        runCatching {
            val trackedIds = activeSessionIds.values.toSet()
            for (info in packageInstaller.mySessions) {
                if (info.appPackageName == targetPackageName && !trackedIds.contains(info.sessionId)) {
                    runCatching { packageInstaller.abandonSession(info.sessionId) }
                }
            }
        }
    }

    private fun createResultPendingIntent(appContext: Context, requestId: Int): PendingIntent {
        val explicitIntent = Intent(appContext, InstallResultReceiver::class.java).apply {
            action = ACTION_INSTALL_RESULT
            putExtra(EXTRA_PLUGIN_REQUEST_ID, requestId)
        }
        val pendingIntentFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        return PendingIntent.getBroadcast(
            appContext,
            requestId,
            explicitIntent,
            pendingIntentFlags,
        )
    }

    fun handleInstallResult(appContext: Context, intent: Intent) {
        if (intent.action != ACTION_INSTALL_RESULT) {
            return
        }

        val requestId = intent.getIntExtra(EXTRA_PLUGIN_REQUEST_ID, -1)
        val sessionId = intent.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, -1)
        val status = intent.getIntExtra(PackageInstaller.EXTRA_STATUS, STATUS_UNKNOWN)
        val statusMessage = intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE)

        if (status == PackageInstaller.STATUS_PENDING_USER_ACTION) {
            val confirmIntent = extractConfirmIntent(intent)
            if (confirmIntent == null) {
                activeSessionIds.remove(requestId)
                abandonQuietly(appContext, sessionId)
                pendingCallbacks.remove(requestId)?.onResult(
                    PackageInstaller.STATUS_FAILURE,
                    "Missing confirmation intent for pending user action.",
                )
                return
            }

            val resumedActivity = resumedActivityRef?.get()?.takeIf {
                !it.isFinishing && !it.isDestroyed
            }
            if (resumedActivity != null) {
                try {
                    resumedActivity.startActivity(confirmIntent)
                } catch (t: Throwable) {
                    activeSessionIds.remove(requestId)
                    abandonQuietly(appContext, sessionId)
                    pendingCallbacks.remove(requestId)?.onResult(
                        PackageInstaller.STATUS_FAILURE,
                        t.message ?: t::class.java.name,
                    )
                }
                return
            }

            // If lifecycle callbacks were registered after the initial Activity
            // resume and the app is genuinely in the foreground, launch now.
            if (!observedLifecycleCallback.get() && isProcessImportanceForeground(appContext)) {
                try {
                    confirmIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    appContext.startActivity(confirmIntent)
                } catch (t: Throwable) {
                    activeSessionIds.remove(requestId)
                    abandonQuietly(appContext, sessionId)
                    pendingCallbacks.remove(requestId)?.onResult(
                        PackageInstaller.STATUS_FAILURE,
                        t.message ?: t::class.java.name,
                    )
                }
                return
            }

            // App is backgrounded: Android 10+ silently blocks background
            // activity launches. Hold the confirmation intent and present it
            // immediately when an Activity resumes.
            pendingConfirmations[requestId] = PendingConfirmation(
                requestId = requestId,
                sessionId = sessionId,
                confirmIntent = confirmIntent,
                createdAtElapsedMs = SystemClock.elapsedRealtime(),
            )
            return
        }

        pendingConfirmations.remove(requestId)
        val trackedSessionId = activeSessionIds.remove(requestId) ?: sessionId
        if (status != PackageInstaller.STATUS_SUCCESS) {
            abandonQuietly(appContext, if (sessionId >= 0) sessionId else trackedSessionId)
        }
        pendingCallbacks.remove(requestId)?.onResult(status, statusMessage)
    }

    private fun buildSessionParams(
        installModeCode: Int,
        installReasonCode: Int,
        requireUserAction: Boolean,
        packageSourceCode: Int,
        requestUpdateOwnership: Boolean,
        appPackageName: String?,
        dontKillApp: Boolean,
    ): PackageInstaller.SessionParams {
        val mode = when (installModeCode) {
            1 -> PackageInstaller.SessionParams.MODE_INHERIT_EXISTING
            else -> PackageInstaller.SessionParams.MODE_FULL_INSTALL
        }
        val params = PackageInstaller.SessionParams(mode)

        if (!appPackageName.isNullOrEmpty()) {
            params.setAppPackageName(appPackageName)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val reason = when (installReasonCode) {
                0 -> PackageManager.INSTALL_REASON_UNKNOWN
                1 -> PackageManager.INSTALL_REASON_POLICY
                2 -> PackageManager.INSTALL_REASON_DEVICE_RESTORE
                3 -> PackageManager.INSTALL_REASON_DEVICE_SETUP
                else -> PackageManager.INSTALL_REASON_USER
            }
            params.setInstallReason(reason)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            params.setRequireUserAction(
                if (requireUserAction) {
                    PackageInstaller.SessionParams.USER_ACTION_REQUIRED
                } else {
                    PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED
                },
            )
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val source = when (packageSourceCode) {
                0 -> PackageInstaller.PACKAGE_SOURCE_UNSPECIFIED
                1 -> PackageInstaller.PACKAGE_SOURCE_OTHER
                2 -> PackageInstaller.PACKAGE_SOURCE_STORE
                3 -> PackageInstaller.PACKAGE_SOURCE_LOCAL_FILE
                4 -> PackageInstaller.PACKAGE_SOURCE_DOWNLOADED_FILE
                else -> PackageInstaller.PACKAGE_SOURCE_STORE
            }
            params.setPackageSource(source)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            params.setRequestUpdateOwnership(requestUpdateOwnership)
            if (dontKillApp) {
                params.setDontKillApp(true)
            }
        }

        return params
    }

    private fun writeApkToSession(
        session: PackageInstaller.Session,
        file: File,
        index: Int,
    ) {
        val fileLength = file.length()
        val sizeBytes = if (fileLength > 0L) fileLength else -1L
        val entryName = "${index}_${file.name}"
        session.openWrite(entryName, 0L, sizeBytes).use { output ->
            FileInputStream(file).use { input ->
                val buffer = ByteArray(BUFFER_SIZE_BYTES)
                while (true) {
                    val bytesRead = input.read(buffer)
                    if (bytesRead < 0) break
                    output.write(buffer, 0, bytesRead)
                }
                output.flush()
                session.fsync(output)
            }
        }
    }

    private fun extractConfirmIntent(intent: Intent): Intent? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(Intent.EXTRA_INTENT, Intent::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra(Intent.EXTRA_INTENT)
        }

    private fun abandonQuietly(appContext: Context, sessionId: Int) {
        if (sessionId >= 0) {
            runCatching { appContext.packageManager.packageInstaller.abandonSession(sessionId) }
        }
    }
}
