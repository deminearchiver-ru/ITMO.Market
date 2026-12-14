package ru.deminearchiver.itmo_market.ackpine_android

import android.annotation.SuppressLint
import android.content.Context
import android.net.Uri
import android.os.Handler
import android.os.Looper
import androidx.annotation.DrawableRes
import com.google.common.util.concurrent.ListenableFuture
import ru.solrudev.ackpine.Ackpine
import ru.solrudev.ackpine.AckpineLogger
import ru.solrudev.ackpine.DelicateAckpineApi
import ru.solrudev.ackpine.DisposableSubscriptionContainer
import ru.solrudev.ackpine.capabilities.CapabilityStatus
import ru.solrudev.ackpine.installer.InstallFailure
import ru.solrudev.ackpine.installer.PackageInstaller
import ru.solrudev.ackpine.installer.parameters.InstallConstraints
import ru.solrudev.ackpine.installer.parameters.InstallMode
import ru.solrudev.ackpine.installer.parameters.InstallParameters
import ru.solrudev.ackpine.installer.parameters.InstallPreapproval
import ru.solrudev.ackpine.installer.parameters.InstallerType
import ru.solrudev.ackpine.installer.parameters.PackageSource
import ru.solrudev.ackpine.resources.ResolvableString
import ru.solrudev.ackpine.session.Failure
import ru.solrudev.ackpine.session.ProgressSession
import ru.solrudev.ackpine.session.Session
import ru.solrudev.ackpine.session.parameters.Confirmation
import ru.solrudev.ackpine.session.parameters.DrawableId
import ru.solrudev.ackpine.session.parameters.NotificationData
import ru.solrudev.ackpine.uninstaller.PackageUninstaller
import ru.solrudev.ackpine.uninstaller.UninstallFailure
import ru.solrudev.ackpine.uninstaller.parameters.UninstallParameters
import ru.solrudev.ackpine.uninstaller.parameters.UninstallVersion
import ru.solrudev.ackpine.uninstaller.parameters.UninstallerType
import ru.solrudev.ackpine.uninstaller.parameters.VersionedUninstallPolicy
import java.util.Locale
import java.util.UUID
import java.util.concurrent.CancellationException
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.ExecutionException
import java.util.concurrent.Executor
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicLong

interface AckpineSessionIdsCallback {
    fun onSuccess(sessionIds: Array<String>)
    fun onError(errorType: String, message: String?)
}

interface AckpineStateCallback {
    fun onStateChanged(
        sessionId: String,
        stateCode: Int,
        failureKind: Int,
        failureMessage: String?,
        failureDetail: String?,
        exceptionType: String?,
    )
}

interface AckpineProgressCallback {
    fun onProgressChanged(sessionId: String, progress: Int, max: Int)
    fun onComplete(sessionId: String)
}

interface AckpineLoggerCallback {
    fun onLog(
        levelCode: Int,
        tag: String,
        message: String,
        errorType: String?,
        errorMessage: String?,
    )
}

internal class ResourceDrawableId(@DrawableRes private val resId: Int) : DrawableId {
    override fun drawableId(): Int = resId

    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is ResourceDrawableId) return false
        return resId == other.resId
    }

    override fun hashCode(): Int = resId

    override fun toString(): String = "ResourceDrawableId(resId=$resId)"

    companion object {
        private const val serialVersionUID: Long = 1L
    }
}

object AckpinePlugin {
    private val directExecutor = Executor { command -> command.run() }
    private val mainHandler = Handler(Looper.getMainLooper())

    private val installSessions = ConcurrentHashMap<UUID, ProgressSession<InstallFailure>>()
    private val uninstallSessions = ConcurrentHashMap<UUID, Session<UninstallFailure>>()
    private val subscriptions = ConcurrentHashMap<Long, DisposableSubscriptionContainer>()
    private val nextSubscriptionId = AtomicLong(1L)

    // --- Global Ackpine API ---

    @JvmStatic
    fun deleteNotificationChannel(context: Context) {
        Ackpine.deleteNotificationChannel(context.applicationContext)
    }

    @JvmStatic
    fun enableLogcatLogger() {
        Ackpine.enableLogcatLogger()
    }

    @JvmStatic
    fun setLogger(callback: AckpineLoggerCallback?) {
        if (callback == null) {
            Ackpine.setLogger(null)
            return
        }
        Ackpine.setLogger { level, tag, template, throwable, args ->
            val formatted = formatLogMessage(template, args)
            callback.onLog(
                encodeLogLevel(level),
                tag,
                formatted,
                throwable?.let { it::class.java.name },
                throwable?.message,
            )
        }
    }

    // --- Capabilities API (basic flavor, no plugins) ---

    @JvmStatic
    fun getInstallerCapabilities(installerTypeCode: Int): IntArray {
        val capabilities = PackageInstaller.getCapabilities(
            decodeInstallerType(installerTypeCode),
            emptyList(),
        )
        return intArrayOf(
            encodeInstallerType(capabilities.installerType),
            encodeCapabilityStatus(capabilities.skipUserAction),
            encodeCapabilityStatus(capabilities.preapproval),
            encodeCapabilityStatus(capabilities.constraints),
            encodeCapabilityStatus(capabilities.requestUpdateOwnership),
            encodeCapabilityStatus(capabilities.packageSource),
            encodeCapabilityStatus(capabilities.dontKillApp),
        )
    }

    @JvmStatic
    fun getUninstallerCapabilities(uninstallerTypeCode: Int): IntArray {
        val capabilities = PackageUninstaller.getCapabilities(
            decodeUninstallerType(uninstallerTypeCode),
            emptyList(),
        )
        return intArrayOf(
            encodeUninstallerType(capabilities.uninstallerType),
            encodeCapabilityStatus(capabilities.uninstallVersion),
        )
    }

    // --- PackageInstaller API ---

    @OptIn(DelicateAckpineApi::class)
    @JvmStatic
    fun createInstallSession(
        context: Context,
        apkUri: String,
        installerTypeCode: Int,
        confirmationCode: Int,
        notificationTitle: String?,
        notificationContentText: String?,
        notificationIconResId: Int,
        name: String,
        requireUserAction: Boolean,
        installModeCode: Int,
        inheritExistingPackageName: String?,
        inheritExistingDontKillApp: Boolean,
        hasPreapproval: Boolean,
        preapprovalPackageName: String?,
        preapprovalLabel: String?,
        preapprovalLanguageTag: String?,
        preapprovalIconUri: String?,
        preapprovalFallbackToOnDemandApproval: Boolean,
        hasConstraints: Boolean,
        constraintsTimeoutMillis: Long,
        constraintsAppNotForeground: Boolean,
        constraintsAppNotInteracting: Boolean,
        constraintsAppNotTopVisible: Boolean,
        constraintsDeviceIdle: Boolean,
        constraintsNotInCall: Boolean,
        constraintsTimeoutStrategyCode: Int,
        constraintsRetryCount: Int,
        requestUpdateOwnership: Boolean,
        packageSourceCode: Int,
    ): String {
        val notificationData = buildNotificationData(
            title = notificationTitle,
            contentText = notificationContentText,
            iconResId = notificationIconResId,
        )

        val installMode = when (installModeCode) {
            0 -> InstallMode.Full
            1 -> InstallMode.InheritExisting(
                packageName = requireNotNull(inheritExistingPackageName) {
                    "packageName is required for InstallMode.InheritExisting"
                },
                dontKillApp = inheritExistingDontKillApp,
            )
            else -> throw IllegalArgumentException("Unknown installModeCode: $installModeCode")
        }

        val preapproval = if (hasPreapproval) {
            val builder = InstallPreapproval.Builder(
                packageName = requireNotNull(preapprovalPackageName) {
                    "packageName is required for InstallPreapproval"
                },
                label = requireNotNull(preapprovalLabel) {
                    "label is required for InstallPreapproval"
                },
                languageTag = requireNotNull(preapprovalLanguageTag) {
                    "languageTag is required for InstallPreapproval"
                },
            ).setFallbackToOnDemandApproval(preapprovalFallbackToOnDemandApproval)
            if (preapprovalIconUri != null) {
                builder.setIcon(Uri.parse(preapprovalIconUri))
            }
            builder.build()
        } else {
            InstallPreapproval.NONE
        }

        val constraints = if (hasConstraints) {
            val strategy = when (constraintsTimeoutStrategyCode) {
                0 -> InstallConstraints.TimeoutStrategy.Fail
                1 -> InstallConstraints.TimeoutStrategy.CommitEagerly
                2 -> InstallConstraints.TimeoutStrategy.Retry(constraintsRetryCount)
                else -> throw IllegalArgumentException(
                    "Unknown constraintsTimeoutStrategyCode: $constraintsTimeoutStrategyCode",
                )
            }
            InstallConstraints.Builder(constraintsTimeoutMillis)
                .setAppNotForegroundRequired(constraintsAppNotForeground)
                .setAppNotInteractingRequired(constraintsAppNotInteracting)
                .setAppNotTopVisibleRequired(constraintsAppNotTopVisible)
                .setDeviceIdleRequired(constraintsDeviceIdle)
                .setNotInCallRequired(constraintsNotInCall)
                .setTimeoutStrategy(strategy)
                .build()
        } else {
            InstallConstraints.NONE
        }

        val parameters = InstallParameters.Builder(Uri.parse(apkUri))
            .setInstallerType(decodeInstallerType(installerTypeCode))
            .setConfirmation(decodeConfirmation(confirmationCode))
            .setNotificationData(notificationData)
            .setName(name)
            .setRequireUserAction(requireUserAction)
            .setInstallMode(installMode)
            .setPreapproval(preapproval)
            .setConstraints(constraints)
            .setRequestUpdateOwnership(requestUpdateOwnership)
            .setPackageSource(decodePackageSource(packageSourceCode))
            .build()

        val installer = PackageInstaller.getInstance(context.applicationContext)
        val session = installer.createSession(parameters)
        installSessions[session.id] = session
        return session.id.toString()
    }

    @JvmStatic
    fun getInstallSessionAsync(
        context: Context,
        sessionId: String,
        callback: AckpineSessionIdsCallback,
    ) {
        val uuid = parseUuidOrReport(sessionId, callback) ?: return
        val installer = PackageInstaller.getInstance(context.applicationContext)
        val future = installer.getSessionAsync(uuid)
        attachSessionLookupFuture(future, installSessions, callback)
    }

    @JvmStatic
    fun getInstallSessionsAsync(
        context: Context,
        activeOnly: Boolean,
        callback: AckpineSessionIdsCallback,
    ) {
        val installer = PackageInstaller.getInstance(context.applicationContext)
        val future = if (activeOnly) {
            installer.getActiveSessionsAsync()
        } else {
            installer.getSessionsAsync()
        }
        attachSessionListFuture(future, installSessions, callback)
    }

    @JvmStatic
    fun getInstallSessionFlags(sessionId: String): Int {
        val session = requireInstallSession(sessionId)
        return encodeSessionFlags(session)
    }

    @JvmStatic
    fun launchInstallSession(sessionId: String): Boolean {
        return requireInstallSession(sessionId).launch()
    }

    @JvmStatic
    fun commitInstallSession(sessionId: String): Boolean {
        return requireInstallSession(sessionId).commit()
    }

    @JvmStatic
    fun cancelInstallSession(sessionId: String) {
        requireInstallSession(sessionId).cancel()
    }

    @JvmStatic
    fun addInstallStateListener(
        sessionId: String,
        driveLifecycle: Boolean,
        callback: AckpineStateCallback,
    ): Long {
        val session = requireInstallSession(sessionId)
        return registerStateListener(
            session = session,
            driveLifecycle = driveLifecycle,
            callback = callback,
            emitFailure = ::emitInstallFailure,
        )
    }

    @JvmStatic
    fun addInstallProgressListener(
        sessionId: String,
        callback: AckpineProgressCallback,
    ): Long {
        val session = requireInstallSession(sessionId)
        val subscriptionId = nextSubscriptionId.getAndIncrement()
        val container = DisposableSubscriptionContainer()
        subscriptions[subscriptionId] = container
        val completed = AtomicBoolean(false)

        val progressListener = ProgressSession.ProgressListener { id, progress ->
            if (!completed.get()) {
                callback.onProgressChanged(id.toString(), progress.progress, progress.max)
            }
        }
        val stateListener = Session.StateListener<InstallFailure> { id, state ->
            if (state.isTerminal) {
                mainHandler.post {
                    if (completed.compareAndSet(false, true)) {
                        try {
                            callback.onComplete(id.toString())
                        } finally {
                            subscriptions.remove(subscriptionId)?.dispose()
                        }
                    }
                }
            }
        }

        // Register state listener first, then progress listener so initial progress
        // (posted via postAtFrontOfQueue) executes before any already-terminal state.
        session.addStateListener(container, stateListener)
        session.addProgressListener(container, progressListener)
        return subscriptionId
    }

    // --- PackageUninstaller API ---

    @SuppressLint("NewApi")
    @JvmStatic
    fun createUninstallSession(
        context: Context,
        packageName: String,
        uninstallerTypeCode: Int,
        confirmationCode: Int,
        notificationTitle: String?,
        notificationContentText: String?,
        notificationIconResId: Int,
        uninstallVersionCode: Long,
        uninstallVersionPolicyCode: Int,
    ): String {
        val notificationData = buildNotificationData(
            title = notificationTitle,
            contentText = notificationContentText,
            iconResId = notificationIconResId,
        )

        val uninstallVersion = if (uninstallVersionCode < 0L) {
            UninstallVersion.HIGHEST
        } else {
            UninstallVersion(
                code = uninstallVersionCode,
                policy = decodeVersionedUninstallPolicy(uninstallVersionPolicyCode),
            )
        }

        val parameters = UninstallParameters.Builder(packageName)
            .setUninstallerType(decodeUninstallerType(uninstallerTypeCode))
            .setConfirmation(decodeConfirmation(confirmationCode))
            .setNotificationData(notificationData)
            .setUninstallVersion(uninstallVersion)
            .build()

        val uninstaller = PackageUninstaller.getInstance(context.applicationContext)
        val session = uninstaller.createSession(parameters)
        uninstallSessions[session.id] = session
        return session.id.toString()
    }

    @JvmStatic
    fun getUninstallSessionAsync(
        context: Context,
        sessionId: String,
        callback: AckpineSessionIdsCallback,
    ) {
        val uuid = parseUuidOrReport(sessionId, callback) ?: return
        val uninstaller = PackageUninstaller.getInstance(context.applicationContext)
        val future = uninstaller.getSessionAsync(uuid)
        attachSessionLookupFuture(future, uninstallSessions, callback)
    }

    @JvmStatic
    fun getUninstallSessionsAsync(
        context: Context,
        activeOnly: Boolean,
        callback: AckpineSessionIdsCallback,
    ) {
        val uninstaller = PackageUninstaller.getInstance(context.applicationContext)
        val future = if (activeOnly) {
            uninstaller.getActiveSessionsAsync()
        } else {
            uninstaller.getSessionsAsync()
        }
        attachSessionListFuture(future, uninstallSessions, callback)
    }

    @JvmStatic
    fun getUninstallSessionFlags(sessionId: String): Int {
        val session = requireUninstallSession(sessionId)
        return encodeSessionFlags(session)
    }

    @JvmStatic
    fun launchUninstallSession(sessionId: String): Boolean {
        return requireUninstallSession(sessionId).launch()
    }

    @JvmStatic
    fun commitUninstallSession(sessionId: String): Boolean {
        return requireUninstallSession(sessionId).commit()
    }

    @JvmStatic
    fun cancelUninstallSession(sessionId: String) {
        requireUninstallSession(sessionId).cancel()
    }

    @JvmStatic
    fun addUninstallStateListener(
        sessionId: String,
        driveLifecycle: Boolean,
        callback: AckpineStateCallback,
    ): Long {
        val session = requireUninstallSession(sessionId)
        return registerStateListener(
            session = session,
            driveLifecycle = driveLifecycle,
            callback = callback,
            emitFailure = ::emitUninstallFailure,
        )
    }

    // --- Subscription cleanup ---

    @JvmStatic
    fun disposeSubscription(subscriptionId: Long) {
        subscriptions.remove(subscriptionId)?.dispose()
    }

    // --- Internal helpers ---

    private fun requireInstallSession(sessionId: String): ProgressSession<InstallFailure> {
        val uuid = UUID.fromString(sessionId)
        return installSessions[uuid]
            ?: throw IllegalStateException(
                "Install session $sessionId is not loaded. Retrieve it via PackageInstaller.getSession() first.",
            )
    }

    private fun requireUninstallSession(sessionId: String): Session<UninstallFailure> {
        val uuid = UUID.fromString(sessionId)
        return uninstallSessions[uuid]
            ?: throw IllegalStateException(
                "Uninstall session $sessionId is not loaded. Retrieve it via PackageUninstaller.getSession() first.",
            )
    }

    private fun parseUuidOrReport(
        sessionId: String,
        callback: AckpineSessionIdsCallback,
    ): UUID? {
        return try {
            UUID.fromString(sessionId)
        } catch (t: Throwable) {
            callback.onError(t::class.java.name, t.message)
            null
        }
    }

    private fun <S : Session<*>> attachSessionLookupFuture(
        future: ListenableFuture<out S?>,
        cache: ConcurrentHashMap<UUID, S>,
        callback: AckpineSessionIdsCallback,
    ) {
        future.addListener(
            {
                try {
                    val session = future.get()
                    if (session == null) {
                        callback.onSuccess(emptyArray())
                    } else {
                        cache[session.id] = session
                        callback.onSuccess(arrayOf(session.id.toString()))
                    }
                } catch (e: ExecutionException) {
                    val cause = e.cause ?: e
                    callback.onError(cause::class.java.name, cause.message)
                } catch (e: CancellationException) {
                    callback.onError(e::class.java.name, e.message)
                } catch (t: Throwable) {
                    callback.onError(t::class.java.name, t.message)
                }
            },
            directExecutor,
        )
    }

    private fun <S : Session<*>> attachSessionListFuture(
        future: ListenableFuture<out List<S>>,
        cache: ConcurrentHashMap<UUID, S>,
        callback: AckpineSessionIdsCallback,
    ) {
        future.addListener(
            {
                try {
                    val sessions = future.get()
                    val ids = Array(sessions.size) { index ->
                        val session = sessions[index]
                        cache[session.id] = session
                        session.id.toString()
                    }
                    callback.onSuccess(ids)
                } catch (e: ExecutionException) {
                    val cause = e.cause ?: e
                    callback.onError(cause::class.java.name, cause.message)
                } catch (e: CancellationException) {
                    callback.onError(e::class.java.name, e.message)
                } catch (t: Throwable) {
                    callback.onError(t::class.java.name, t.message)
                }
            },
            directExecutor,
        )
    }

    private fun encodeSessionFlags(session: Session<*>): Int {
        var flags = 0
        if (session.isActive) flags = flags or 1
        if (session.isCompleted) flags = flags or 2
        if (session.isCancelled) flags = flags or 4
        return flags
    }

    private fun <F : Failure> registerStateListener(
        session: Session<F>,
        driveLifecycle: Boolean,
        callback: AckpineStateCallback,
        emitFailure: (AckpineStateCallback, String, F) -> Unit,
    ): Long {
        val subscriptionId = nextSubscriptionId.getAndIncrement()
        val container = DisposableSubscriptionContainer()
        subscriptions[subscriptionId] = container

        if (driveLifecycle) {
            val completed = AtomicBoolean(false)
            fun finish(action: () -> Unit) {
                if (completed.compareAndSet(false, true)) {
                    try {
                        action()
                    } finally {
                        subscriptions.remove(subscriptionId)?.dispose()
                    }
                }
            }

            Session.TerminalStateListener.bind(session, container)
                .addOnSuccessListener { id ->
                    finish {
                        callback.onStateChanged(id.toString(), STATE_SUCCEEDED, -1, null, null, null)
                    }
                }
                .addOnFailureListener { id, failure ->
                    finish {
                        emitFailure(callback, id.toString(), failure)
                    }
                }
                .addOnCancelListener { id ->
                    finish {
                        callback.onStateChanged(id.toString(), STATE_CANCELLED, -1, null, null, null)
                    }
                }
            return subscriptionId
        }

        val listener = object : Session.StateListener<F> {
            override fun onStateChanged(sessionId: UUID, state: Session.State<F>) {
                val id = sessionId.toString()
                if (state.isTerminal) {
                    session.removeStateListener(this)
                    subscriptions.remove(subscriptionId)?.dispose()
                }
                when (state) {
                    Session.State.Pending ->
                        callback.onStateChanged(id, STATE_PENDING, -1, null, null, null)
                    Session.State.Active ->
                        callback.onStateChanged(id, STATE_ACTIVE, -1, null, null, null)
                    Session.State.Awaiting ->
                        callback.onStateChanged(id, STATE_AWAITING, -1, null, null, null)
                    Session.State.Committed ->
                        callback.onStateChanged(id, STATE_COMMITTED, -1, null, null, null)
                    Session.State.Cancelled ->
                        callback.onStateChanged(id, STATE_CANCELLED, -1, null, null, null)
                    Session.State.Succeeded ->
                        callback.onStateChanged(id, STATE_SUCCEEDED, -1, null, null, null)
                    is Session.State.Failed ->
                        emitFailure(callback, id, state.failure)
                }
            }
        }
        session.addStateListener(container, listener)
        return subscriptionId
    }

    private fun emitInstallFailure(
        callback: AckpineStateCallback,
        sessionId: String,
        failure: InstallFailure,
    ) {
        when (failure) {
            is InstallFailure.Generic ->
                callback.onStateChanged(sessionId, STATE_FAILED, 0, failure.message, null, null)
            is InstallFailure.Aborted ->
                callback.onStateChanged(sessionId, STATE_FAILED, 1, failure.message, null, null)
            is InstallFailure.Blocked ->
                callback.onStateChanged(
                    sessionId,
                    STATE_FAILED,
                    2,
                    failure.message,
                    failure.otherPackageName,
                    null,
                )
            is InstallFailure.Conflict ->
                callback.onStateChanged(
                    sessionId,
                    STATE_FAILED,
                    3,
                    failure.message,
                    failure.otherPackageName,
                    null,
                )
            is InstallFailure.Exceptional ->
                callback.onStateChanged(
                    sessionId,
                    STATE_FAILED,
                    4,
                    failure.exception.message,
                    null,
                    failure.exception::class.java.name,
                )
            is InstallFailure.Incompatible ->
                callback.onStateChanged(sessionId, STATE_FAILED, 5, failure.message, null, null)
            is InstallFailure.Invalid ->
                callback.onStateChanged(sessionId, STATE_FAILED, 6, failure.message, null, null)
            is InstallFailure.Storage ->
                callback.onStateChanged(
                    sessionId,
                    STATE_FAILED,
                    7,
                    failure.message,
                    failure.storagePath,
                    null,
                )
            is InstallFailure.Timeout ->
                callback.onStateChanged(sessionId, STATE_FAILED, 8, failure.message, null, null)
            else ->
                callback.onStateChanged(sessionId, STATE_FAILED, 0, failure.message, null, null)
        }
    }

    private fun emitUninstallFailure(
        callback: AckpineStateCallback,
        sessionId: String,
        failure: UninstallFailure,
    ) {
        when (failure) {
            is UninstallFailure.Generic ->
                callback.onStateChanged(sessionId, STATE_FAILED, 0, failure.message, null, null)
            is UninstallFailure.Aborted ->
                callback.onStateChanged(sessionId, STATE_FAILED, 1, failure.message, null, null)
            is UninstallFailure.Blocked ->
                callback.onStateChanged(
                    sessionId,
                    STATE_FAILED,
                    2,
                    failure.message,
                    failure.otherPackageName,
                    null,
                )
            is UninstallFailure.Conflict ->
                callback.onStateChanged(
                    sessionId,
                    STATE_FAILED,
                    3,
                    failure.message,
                    failure.otherPackageName,
                    null,
                )
            is UninstallFailure.Exceptional ->
                callback.onStateChanged(
                    sessionId,
                    STATE_FAILED,
                    4,
                    failure.exception.message,
                    null,
                    failure.exception::class.java.name,
                )
            is UninstallFailure.Unsupported ->
                callback.onStateChanged(sessionId, STATE_FAILED, 5, failure.message, null, null)
            else ->
                callback.onStateChanged(sessionId, STATE_FAILED, 0, failure.message, null, null)
        }
    }

    private fun buildNotificationData(
        title: String?,
        contentText: String?,
        iconResId: Int,
    ): NotificationData {
        if (title == null && contentText == null && iconResId == 0) {
            return NotificationData.DEFAULT
        }
        val builder = NotificationData.Builder()
        if (title != null) {
            builder.setTitle(ResolvableString.raw(title))
        }
        if (contentText != null) {
            builder.setContentText(ResolvableString.raw(contentText))
        }
        if (iconResId != 0) {
            builder.setIcon(ResourceDrawableId(iconResId))
        }
        return builder.build()
    }

    private fun formatLogMessage(template: String, args: Array<out Any?>): String {
        if (args.isEmpty()) {
            return template
        }
        return try {
            String.format(Locale.ROOT, template, *args)
        } catch (exception: RuntimeException) {
            "$template [formatting failed: ${exception.message}; args=${args.contentDeepToString()}]"
        }
    }

    private fun encodeLogLevel(level: AckpineLogger.Level): Int = when (level) {
        AckpineLogger.Level.VERBOSE -> 0
        AckpineLogger.Level.DEBUG -> 1
        AckpineLogger.Level.INFO -> 2
        AckpineLogger.Level.WARN -> 3
        AckpineLogger.Level.ERROR -> 4
    }

    private fun decodeInstallerType(code: Int): InstallerType = when (code) {
        0 -> InstallerType.DEFAULT
        1 -> InstallerType.INTENT_BASED
        2 -> InstallerType.SESSION_BASED
        else -> throw IllegalArgumentException("Unknown installerTypeCode: $code")
    }

    private fun encodeInstallerType(type: InstallerType): Int = when (type) {
        InstallerType.DEFAULT -> 0
        InstallerType.INTENT_BASED -> 1
        InstallerType.SESSION_BASED -> 2
    }

    private fun decodeUninstallerType(code: Int): UninstallerType = when (code) {
        0 -> UninstallerType.DEFAULT
        1 -> UninstallerType.INTENT_BASED
        2 -> UninstallerType.PACKAGE_INSTALLER_BASED
        else -> throw IllegalArgumentException("Unknown uninstallerTypeCode: $code")
    }

    private fun encodeUninstallerType(type: UninstallerType): Int = when (type) {
        UninstallerType.DEFAULT -> 0
        UninstallerType.INTENT_BASED -> 1
        UninstallerType.PACKAGE_INSTALLER_BASED -> 2
    }

    private fun encodeCapabilityStatus(status: CapabilityStatus): Int = when (status) {
        CapabilityStatus.SUPPORTED -> 0
        CapabilityStatus.UNSUPPORTED -> 1
        CapabilityStatus.UNRELIABLE -> 2
    }

    private fun decodeConfirmation(code: Int): Confirmation = when (code) {
        0 -> Confirmation.DEFERRED
        1 -> Confirmation.IMMEDIATE
        else -> throw IllegalArgumentException("Unknown confirmationCode: $code")
    }

    private fun decodePackageSource(code: Int): PackageSource = when (code) {
        0 -> PackageSource.Unspecified
        1 -> PackageSource.Other
        2 -> PackageSource.Store
        3 -> PackageSource.LocalFile
        4 -> PackageSource.DownloadedFile
        else -> throw IllegalArgumentException("Unknown packageSourceCode: $code")
    }

    private fun decodeVersionedUninstallPolicy(code: Int): VersionedUninstallPolicy = when (code) {
        0 -> VersionedUninstallPolicy.STRICT
        1 -> VersionedUninstallPolicy.ALLOW_NAME_ONLY
        else -> throw IllegalArgumentException("Unknown uninstallVersionPolicyCode: $code")
    }

    private const val STATE_PENDING = 0
    private const val STATE_ACTIVE = 1
    private const val STATE_AWAITING = 2
    private const val STATE_COMMITTED = 3
    private const val STATE_CANCELLED = 4
    private const val STATE_SUCCEEDED = 5
    private const val STATE_FAILED = 6
}
