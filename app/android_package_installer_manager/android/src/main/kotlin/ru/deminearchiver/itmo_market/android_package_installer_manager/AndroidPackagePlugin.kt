package ru.deminearchiver.itmo_market.android_package_installer_manager

import android.content.Context

/**
 * Callback invoked asynchronously when an APK install session reaches a
 * terminal status.
 *
 * Implementations in Dart MUST set `onResult$async = true` so Android's main
 * Looper (where [InstallResultReceiver.onReceive] runs) and background I/O
 * workers are never blocked.
 */
interface InstallResultCallback {
    fun onResult(statusCode: Int, statusMessage: String?)
}

/**
 * Callback invoked asynchronously when `PackageManager.requestChecksums`
 * completes or fails.
 *
 * Implementations in Dart MUST set `onSuccess$async = true` and
 * `onError$async = true` so binder threads are never blocked.
 */
interface ChecksumsCallback {
    fun onSuccess(checksumsJson: String)
    fun onError(errorType: String, message: String?)
}

/**
 * Thin `@JvmStatic` JNI entry point combining Android's [android.content.pm.PackageManager]
 * and [android.content.pm.PackageInstaller] APIs.
 *
 * Only this object and the two callback interfaces ([InstallResultCallback],
 * [ChecksumsCallback]) are exposed to JNIgen via `tool/jnigen.dart`.
 */
object AndroidPackagePlugin {

    // --- PackageInstaller API ---

    @JvmStatic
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
        PackageInstallerCoordinator.installApks(
            context = context,
            apkPaths = apkPaths,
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

    @JvmStatic
    fun uninstallPackage(
        context: Context,
        packageName: String,
        callback: InstallResultCallback,
    ) {
        PackageInstallerCoordinator.uninstallPackage(
            context = context,
            packageName = packageName,
            callback = callback,
        )
    }

    @JvmStatic
    fun getCacheDirectoryPath(context: Context): String =
        PackageManagerFacade.getCacheDirectoryPath(context)

    @JvmStatic
    fun getSupportedAbis(): Array<String> =
        PackageManagerFacade.getSupportedAbis()

    @JvmStatic
    fun openInstallUnknownAppsSettings(context: Context): Boolean =
        PackageManagerFacade.openInstallUnknownAppsSettings(context)

    // --- PackageManager: Package & Application queries ---

    @JvmStatic
    fun getPackageInfoJson(context: Context, packageName: String, flags: Long): String? {
        PackageInstallerCoordinator.ensureLifecycleRegistered(context)
        return PackageManagerFacade.getPackageInfoJson(context, packageName, flags)
    }

    @JvmStatic
    fun getPackageArchiveInfoJson(context: Context, archiveFilePath: String, flags: Long): String? =
        PackageManagerFacade.getPackageArchiveInfoJson(context, archiveFilePath, flags)

    @JvmStatic
    fun getInstalledPackagesJson(context: Context, flags: Long): String =
        PackageManagerFacade.getInstalledPackagesJson(context, flags)

    @JvmStatic
    fun getApplicationInfoJson(context: Context, packageName: String, flags: Long): String? =
        PackageManagerFacade.getApplicationInfoJson(context, packageName, flags)

    @JvmStatic
    fun getInstalledApplicationsJson(context: Context, flags: Long): String =
        PackageManagerFacade.getInstalledApplicationsJson(context, flags)

    @JvmStatic
    fun getApplicationLabel(context: Context, packageName: String, flags: Long): String? =
        PackageManagerFacade.getApplicationLabel(context, packageName, flags)

    // --- PackageManager: Drawables (direct ByteArray over JNI) ---

    @JvmStatic
    fun getApplicationIcon(
        context: Context,
        packageName: String,
        formatCode: Int,
        quality: Int,
    ): ByteArray? = PackageManagerFacade.getApplicationIcon(context, packageName, formatCode, quality)

    @JvmStatic
    fun getApplicationBanner(
        context: Context,
        packageName: String,
        formatCode: Int,
        quality: Int,
    ): ByteArray? = PackageManagerFacade.getApplicationBanner(context, packageName, formatCode, quality)

    @JvmStatic
    fun getDefaultActivityIcon(
        context: Context,
        formatCode: Int,
        quality: Int,
    ): ByteArray? = PackageManagerFacade.getDefaultActivityIcon(context, formatCode, quality)

    @JvmStatic
    fun getActivityIcon(
        context: Context,
        pkg: String,
        cls: String,
        formatCode: Int,
        quality: Int,
    ): ByteArray? = PackageManagerFacade.getActivityIcon(context, pkg, cls, formatCode, quality)

    @JvmStatic
    fun getActivityLogo(
        context: Context,
        pkg: String,
        cls: String,
        formatCode: Int,
        quality: Int,
    ): ByteArray? = PackageManagerFacade.getActivityLogo(context, pkg, cls, formatCode, quality)

    @JvmStatic
    fun getActivityBanner(
        context: Context,
        pkg: String,
        cls: String,
        formatCode: Int,
        quality: Int,
    ): ByteArray? = PackageManagerFacade.getActivityBanner(context, pkg, cls, formatCode, quality)

    @JvmStatic
    fun isDefaultApplicationIcon(context: Context, drawableBytes: ByteArray): Int =
        PackageManagerFacade.isDefaultApplicationIcon(context, drawableBytes)

    // --- PackageManager: Install source, permissions & signing ---

    @JvmStatic
    fun canRequestPackageInstalls(context: Context): Boolean {
        PackageInstallerCoordinator.ensureLifecycleRegistered(context)
        return PackageManagerFacade.canRequestPackageInstalls(context)
    }

    @JvmStatic
    fun canPackageQuery(
        context: Context,
        sourcePackageName: String,
        targetPackageName: String,
    ): Boolean = PackageManagerFacade.canPackageQuery(context, sourcePackageName, targetPackageName)

    @JvmStatic
    fun getInstallSourceInfoJson(context: Context, packageName: String): String? =
        PackageManagerFacade.getInstallSourceInfoJson(context, packageName)

    @JvmStatic
    fun getInstallerPackageName(context: Context, packageName: String): String? =
        PackageManagerFacade.getInstallerPackageName(context, packageName)

    @JvmStatic
    fun setInstallerPackageName(
        context: Context,
        targetPackage: String,
        installerPackageName: String?,
    ) {
        PackageManagerFacade.setInstallerPackageName(context, targetPackage, installerPackageName)
    }

    @JvmStatic
    fun checkPermission(context: Context, packageName: String, permName: String): Int =
        PackageManagerFacade.checkPermission(context, packageName, permName)

    @JvmStatic
    fun checkSignatures(context: Context, packageName1: String, packageName2: String): Int =
        PackageManagerFacade.checkSignatures(context, packageName1, packageName2)

    @JvmStatic
    fun hasSigningCertificate(
        context: Context,
        packageName: String,
        certificateBytes: ByteArray,
        certTypeCode: Int,
    ): Boolean = PackageManagerFacade.hasSigningCertificate(
        context,
        packageName,
        certificateBytes,
        certTypeCode,
    )

    @JvmStatic
    fun hasSigningCertificateByUid(
        context: Context,
        uid: Int,
        certificateBytes: ByteArray,
        certTypeCode: Int,
    ): Boolean = PackageManagerFacade.hasSigningCertificateByUid(
        context,
        uid,
        certificateBytes,
        certTypeCode,
    )

    @JvmStatic
    fun getPackagesHoldingPermissionsJson(
        context: Context,
        permissions: Array<String>,
        flags: Long,
    ): String = PackageManagerFacade.getPackagesHoldingPermissionsJson(context, permissions, flags)

    @JvmStatic
    fun getAllPermissionGroupsJson(context: Context, flags: Int): String =
        PackageManagerFacade.getAllPermissionGroupsJson(context, flags)

    @JvmStatic
    fun getPermissionGroupInfoJson(context: Context, groupName: String, flags: Int): String? =
        PackageManagerFacade.getPermissionGroupInfoJson(context, groupName, flags)

    @JvmStatic
    fun getPermissionInfoJson(context: Context, permName: String, flags: Int): String? =
        PackageManagerFacade.getPermissionInfoJson(context, permName, flags)

    @JvmStatic
    fun queryPermissionsByGroupJson(
        context: Context,
        permissionGroup: String?,
        flags: Int,
    ): String = PackageManagerFacade.queryPermissionsByGroupJson(context, permissionGroup, flags)

    @JvmStatic
    fun removePermission(context: Context, permName: String) {
        PackageManagerFacade.removePermission(context, permName)
    }

    @JvmStatic
    fun isPermissionRevokedByPolicy(
        context: Context,
        packageName: String,
        permName: String,
    ): Boolean = PackageManagerFacade.isPermissionRevokedByPolicy(context, packageName, permName)

    @JvmStatic
    fun getBackgroundPermissionOptionLabel(context: Context): String? =
        PackageManagerFacade.getBackgroundPermissionOptionLabel(context)

    @JvmStatic
    fun getWhitelistedRestrictedPermissions(
        context: Context,
        packageName: String,
        whitelistFlags: Int,
    ): Array<String>? = PackageManagerFacade.getWhitelistedRestrictedPermissions(
        context,
        packageName,
        whitelistFlags,
    )

    @JvmStatic
    fun addWhitelistedRestrictedPermission(
        context: Context,
        packageName: String,
        permName: String,
        whitelistFlags: Int,
    ): Boolean = PackageManagerFacade.addWhitelistedRestrictedPermission(
        context,
        packageName,
        permName,
        whitelistFlags,
    )

    @JvmStatic
    fun removeWhitelistedRestrictedPermission(
        context: Context,
        packageName: String,
        permName: String,
        whitelistFlags: Int,
    ): Boolean = PackageManagerFacade.removeWhitelistedRestrictedPermission(
        context,
        packageName,
        permName,
        whitelistFlags,
    )

    @JvmStatic
    fun requestChecksums(
        context: Context,
        packageName: String,
        includeSplits: Boolean,
        required: Int,
        trustedInstallerCertsBase64: Array<String>,
        trustAll: Boolean,
        callback: ChecksumsCallback,
    ) {
        PackageManagerFacade.requestChecksums(
            context = context,
            packageName = packageName,
            includeSplits = includeSplits,
            required = required,
            trustedInstallerCertsBase64 = trustedInstallerCertsBase64,
            trustAll = trustAll,
            callback = callback,
        )
    }

    // --- PackageManager: Components, UIDs, features, modules & properties ---

    @JvmStatic
    fun canonicalToCurrentPackageNames(
        context: Context,
        packageNames: Array<String>,
    ): Array<String> = PackageManagerFacade.canonicalToCurrentPackageNames(context, packageNames)

    @JvmStatic
    fun currentToCanonicalPackageNames(
        context: Context,
        packageNames: Array<String>,
    ): Array<String> = PackageManagerFacade.currentToCanonicalPackageNames(context, packageNames)

    @JvmStatic
    fun getNameForUid(context: Context, uid: Int): String? =
        PackageManagerFacade.getNameForUid(context, uid)

    @JvmStatic
    fun getPackagesForUid(context: Context, uid: Int): Array<String>? =
        PackageManagerFacade.getPackagesForUid(context, uid)

    @JvmStatic
    fun getPackageUid(context: Context, packageName: String, flags: Long): Int =
        PackageManagerFacade.getPackageUid(context, packageName, flags)

    @JvmStatic
    fun getPackageGids(context: Context, packageName: String, flags: Long): IntArray? =
        PackageManagerFacade.getPackageGids(context, packageName, flags)

    @JvmStatic
    fun getTargetSdkVersion(context: Context, packageName: String): Int =
        PackageManagerFacade.getTargetSdkVersion(context, packageName)

    @JvmStatic
    fun getActivityInfoJson(context: Context, pkg: String, cls: String, flags: Long): String? =
        PackageManagerFacade.getActivityInfoJson(context, pkg, cls, flags)

    @JvmStatic
    fun getReceiverInfoJson(context: Context, pkg: String, cls: String, flags: Long): String? =
        PackageManagerFacade.getReceiverInfoJson(context, pkg, cls, flags)

    @JvmStatic
    fun getServiceInfoJson(context: Context, pkg: String, cls: String, flags: Long): String? =
        PackageManagerFacade.getServiceInfoJson(context, pkg, cls, flags)

    @JvmStatic
    fun getProviderInfoJson(context: Context, pkg: String, cls: String, flags: Long): String? =
        PackageManagerFacade.getProviderInfoJson(context, pkg, cls, flags)

    @JvmStatic
    fun queryContentProvidersJson(
        context: Context,
        processName: String?,
        uid: Int,
        flags: Long,
    ): String = PackageManagerFacade.queryContentProvidersJson(context, processName, uid, flags)

    @JvmStatic
    fun resolveContentProviderJson(context: Context, authority: String, flags: Long): String? =
        PackageManagerFacade.resolveContentProviderJson(context, authority, flags)

    @JvmStatic
    fun getInstrumentationInfoJson(context: Context, pkg: String, cls: String, flags: Int): String? =
        PackageManagerFacade.getInstrumentationInfoJson(context, pkg, cls, flags)

    @JvmStatic
    fun queryInstrumentationJson(context: Context, targetPackage: String, flags: Int): String =
        PackageManagerFacade.queryInstrumentationJson(context, targetPackage, flags)

    @JvmStatic
    fun getSystemAvailableFeaturesJson(context: Context): String =
        PackageManagerFacade.getSystemAvailableFeaturesJson(context)

    @JvmStatic
    fun getSystemSharedLibraryNames(context: Context): Array<String> =
        PackageManagerFacade.getSystemSharedLibraryNames(context)

    @JvmStatic
    fun hasSystemFeature(
        context: Context,
        featureName: String,
        hasVersion: Boolean,
        version: Int,
    ): Boolean = PackageManagerFacade.hasSystemFeature(context, featureName, hasVersion, version)

    @JvmStatic
    fun isSafeMode(context: Context): Boolean = PackageManagerFacade.isSafeMode(context)

    @JvmStatic
    fun isDeviceUpgrading(context: Context): Int = PackageManagerFacade.isDeviceUpgrading(context)

    @JvmStatic
    fun isInstantApp(context: Context, packageName: String?): Int =
        PackageManagerFacade.isInstantApp(context, packageName)

    @JvmStatic
    fun isPackageSuspended(context: Context, packageName: String?): Int =
        PackageManagerFacade.isPackageSuspended(context, packageName)

    @JvmStatic
    fun isAutoRevokeWhitelisted(context: Context, packageName: String?): Int =
        PackageManagerFacade.isAutoRevokeWhitelisted(context, packageName)

    @JvmStatic
    fun setAutoRevokeWhitelisted(
        context: Context,
        packageName: String,
        whitelisted: Boolean,
    ): Int = PackageManagerFacade.setAutoRevokeWhitelisted(context, packageName, whitelisted)

    @JvmStatic
    fun getChangedPackagesJson(context: Context, sequenceNumber: Int): String? =
        PackageManagerFacade.getChangedPackagesJson(context, sequenceNumber)

    @JvmStatic
    fun getInstalledModulesJson(context: Context, flags: Int): String? =
        PackageManagerFacade.getInstalledModulesJson(context, flags)

    @JvmStatic
    fun getModuleInfoJson(context: Context, packageName: String, flags: Int): String? =
        PackageManagerFacade.getModuleInfoJson(context, packageName, flags)

    @JvmStatic
    fun getPropertyJson(context: Context, propertyName: String, packageName: String): String? =
        PackageManagerFacade.getPropertyJson(context, propertyName, packageName)

    @JvmStatic
    fun queryActivityPropertyJson(context: Context, propertyName: String): String? =
        PackageManagerFacade.queryActivityPropertyJson(context, propertyName)

    @JvmStatic
    fun queryApplicationPropertyJson(context: Context, propertyName: String): String? =
        PackageManagerFacade.queryApplicationPropertyJson(context, propertyName)

    @JvmStatic
    fun queryProviderPropertyJson(context: Context, propertyName: String): String? =
        PackageManagerFacade.queryProviderPropertyJson(context, propertyName)

    @JvmStatic
    fun queryReceiverPropertyJson(context: Context, propertyName: String): String? =
        PackageManagerFacade.queryReceiverPropertyJson(context, propertyName)

    @JvmStatic
    fun queryServicePropertyJson(context: Context, propertyName: String): String? =
        PackageManagerFacade.queryServicePropertyJson(context, propertyName)

    @JvmStatic
    fun getSyntheticAppDetailsActivityEnabled(context: Context, packageName: String): Int =
        PackageManagerFacade.getSyntheticAppDetailsActivityEnabled(context, packageName)

    @JvmStatic
    fun getMimeGroup(context: Context, mimeGroup: String): Array<String>? =
        PackageManagerFacade.getMimeGroup(context, mimeGroup)

    @JvmStatic
    fun setMimeGroup(context: Context, mimeGroup: String, mimeTypes: Array<String>) {
        PackageManagerFacade.setMimeGroup(context, mimeGroup, mimeTypes)
    }

    @JvmStatic
    fun getInstantAppCookie(context: Context): ByteArray? =
        PackageManagerFacade.getInstantAppCookie(context)

    @JvmStatic
    fun getInstantAppCookieMaxBytes(context: Context): Int =
        PackageManagerFacade.getInstantAppCookieMaxBytes(context)

    @JvmStatic
    fun clearInstantAppCookie(context: Context) {
        PackageManagerFacade.clearInstantAppCookie(context)
    }

    @JvmStatic
    fun updateInstantAppCookie(context: Context, cookie: ByteArray?) {
        PackageManagerFacade.updateInstantAppCookie(context, cookie)
    }

    @JvmStatic
    fun getSuspendedPackageAppExtrasJson(context: Context): String? =
        PackageManagerFacade.getSuspendedPackageAppExtrasJson(context)

    // --- PackageManager: Enabled state, launching & verification ---

    @JvmStatic
    fun getApplicationEnabledSetting(context: Context, packageName: String): Int =
        PackageManagerFacade.getApplicationEnabledSetting(context, packageName)

    @JvmStatic
    fun setApplicationEnabledSetting(
        context: Context,
        packageName: String,
        newState: Int,
        flags: Int,
    ) {
        PackageManagerFacade.setApplicationEnabledSetting(context, packageName, newState, flags)
    }

    @JvmStatic
    fun getComponentEnabledSetting(context: Context, pkg: String, cls: String): Int =
        PackageManagerFacade.getComponentEnabledSetting(context, pkg, cls)

    @JvmStatic
    fun setComponentEnabledSetting(
        context: Context,
        pkg: String,
        cls: String,
        newState: Int,
        flags: Int,
    ) {
        PackageManagerFacade.setComponentEnabledSetting(context, pkg, cls, newState, flags)
    }

    @JvmStatic
    fun setApplicationCategoryHint(context: Context, packageName: String, categoryHint: Int) {
        PackageManagerFacade.setApplicationCategoryHint(context, packageName, categoryHint)
    }

    @JvmStatic
    fun verifyPendingInstall(context: Context, id: Int, verificationCode: Int) {
        PackageManagerFacade.verifyPendingInstall(context, id, verificationCode)
    }

    @JvmStatic
    fun openApp(context: Context, packageName: String): Boolean =
        PackageManagerFacade.openApp(context, packageName)

    @JvmStatic
    fun launchLeanback(context: Context, packageName: String): Boolean =
        PackageManagerFacade.launchLeanback(context, packageName)
}
