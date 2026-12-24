package ru.deminearchiver.itmo_market.android_package_installer_manager

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.util.Base64
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.security.cert.Certificate
import java.security.cert.CertificateFactory
import kotlin.math.roundToInt

internal object PackageManagerFacade {
    private const val TRI_STATE_NULL = -1
    private const val TRI_STATE_FALSE = 0
    private const val TRI_STATE_TRUE = 1
    private const val FALLBACK_ICON_DP = 48

    private fun appContext(context: Context): Context = context.applicationContext ?: context

    private fun pm(context: Context): PackageManager = appContext(context).packageManager

    private fun encodeTriState(value: Boolean): Int =
        if (value) TRI_STATE_TRUE else TRI_STATE_FALSE

    // --- Device environment & settings helpers ---

    fun getCacheDirectoryPath(context: Context): String =
        appContext(context).cacheDir.absolutePath

    fun getSupportedAbis(): Array<String> = Build.SUPPORTED_ABIS ?: emptyArray()

    fun openInstallUnknownAppsSettings(context: Context): Boolean {
        val app = appContext(context)
        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:${app.packageName}"),
            )
        } else {
            Intent(Settings.ACTION_SECURITY_SETTINGS)
        }.apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        return try {
            app.startActivity(intent)
            true
        } catch (_: Throwable) {
            false
        }
    }

    // --- Package & Application queries ---

    fun getPackageInfoJson(context: Context, packageName: String, flags: Long): String? {
        val manager = pm(context)
        val info = try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                manager.getPackageInfo(packageName, PackageManager.PackageInfoFlags.of(flags))
            } else {
                @Suppress("DEPRECATION")
                manager.getPackageInfo(packageName, flags.toInt())
            }
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        return PackageJsonEncoder.encodePackageInfo(info).toString()
    }

    fun getPackageArchiveInfoJson(
        context: Context,
        archiveFilePath: String,
        flags: Long,
    ): String? {
        val manager = pm(context)
        val info = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            manager.getPackageArchiveInfo(
                archiveFilePath,
                PackageManager.PackageInfoFlags.of(flags),
            )
        } else {
            @Suppress("DEPRECATION")
            manager.getPackageArchiveInfo(archiveFilePath, flags.toInt())
        } ?: return null
        return PackageJsonEncoder.encodePackageInfo(info).toString()
    }

    fun getInstalledPackagesJson(context: Context, flags: Long): String {
        val manager = pm(context)
        val packages = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            manager.getInstalledPackages(PackageManager.PackageInfoFlags.of(flags))
        } else {
            @Suppress("DEPRECATION")
            manager.getInstalledPackages(flags.toInt())
        }
        return PackageJsonEncoder.encodeList(packages, PackageJsonEncoder::encodePackageInfo)
            .toString()
    }

    fun getApplicationInfoJson(context: Context, packageName: String, flags: Long): String? {
        val manager = pm(context)
        val info = try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                manager.getApplicationInfo(
                    packageName,
                    PackageManager.ApplicationInfoFlags.of(flags),
                )
            } else {
                @Suppress("DEPRECATION")
                manager.getApplicationInfo(packageName, flags.toInt())
            }
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        return PackageJsonEncoder.encodeApplicationInfo(info).toString()
    }

    fun getInstalledApplicationsJson(context: Context, flags: Long): String {
        val manager = pm(context)
        val apps = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            manager.getInstalledApplications(PackageManager.ApplicationInfoFlags.of(flags))
        } else {
            @Suppress("DEPRECATION")
            manager.getInstalledApplications(flags.toInt())
        }
        return PackageJsonEncoder.encodeList(apps, PackageJsonEncoder::encodeApplicationInfo)
            .toString()
    }

    fun getApplicationLabel(context: Context, packageName: String, flags: Long): String? {
        val manager = pm(context)
        val info = try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                manager.getApplicationInfo(
                    packageName,
                    PackageManager.ApplicationInfoFlags.of(flags),
                )
            } else {
                @Suppress("DEPRECATION")
                manager.getApplicationInfo(packageName, flags.toInt())
            }
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        return manager.getApplicationLabel(info).toString()
    }

    // --- Drawables ---

    fun getApplicationIcon(
        context: Context,
        packageName: String,
        formatCode: Int,
        quality: Int,
    ): ByteArray? {
        val app = appContext(context)
        val drawable = try {
            app.packageManager.getApplicationIcon(packageName)
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        return encodeDrawable(app, drawable, formatCode, quality)
    }

    fun getApplicationBanner(
        context: Context,
        packageName: String,
        formatCode: Int,
        quality: Int,
    ): ByteArray? {
        val app = appContext(context)
        val drawable = try {
            app.packageManager.getApplicationBanner(packageName)
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        } ?: return null
        return encodeDrawable(app, drawable, formatCode, quality)
    }

    fun getDefaultActivityIcon(context: Context, formatCode: Int, quality: Int): ByteArray? {
        val app = appContext(context)
        return encodeDrawable(app, app.packageManager.defaultActivityIcon, formatCode, quality)
    }

    fun getActivityIcon(
        context: Context,
        pkg: String,
        cls: String,
        formatCode: Int,
        quality: Int,
    ): ByteArray? {
        val app = appContext(context)
        val drawable = try {
            app.packageManager.getActivityIcon(ComponentName(pkg, cls))
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        return encodeDrawable(app, drawable, formatCode, quality)
    }

    fun getActivityLogo(
        context: Context,
        pkg: String,
        cls: String,
        formatCode: Int,
        quality: Int,
    ): ByteArray? {
        val app = appContext(context)
        val drawable = try {
            app.packageManager.getActivityLogo(ComponentName(pkg, cls))
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        } ?: return null
        return encodeDrawable(app, drawable, formatCode, quality)
    }

    fun getActivityBanner(
        context: Context,
        pkg: String,
        cls: String,
        formatCode: Int,
        quality: Int,
    ): ByteArray? {
        val app = appContext(context)
        val drawable = try {
            app.packageManager.getActivityBanner(ComponentName(pkg, cls))
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        } ?: return null
        return encodeDrawable(app, drawable, formatCode, quality)
    }

    fun isDefaultApplicationIcon(context: Context, drawableBytes: ByteArray): Int {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            return TRI_STATE_NULL
        }
        val drawable = ByteArrayInputStream(drawableBytes).use { stream ->
            BitmapDrawable.createFromStream(stream, "drawable")
        } ?: return TRI_STATE_NULL
        return encodeTriState(pm(context).isDefaultApplicationIcon(drawable))
    }

    private fun encodeDrawable(
        context: Context,
        drawable: Drawable,
        formatCode: Int,
        quality: Int,
    ): ByteArray {
        val compressFormat = resolveCompressFormat(formatCode)
        val clampedQuality = quality.coerceIn(0, 100)
        val fallbackPx = (FALLBACK_ICON_DP * context.resources.displayMetrics.density)
            .roundToInt()
            .coerceAtLeast(1)
        val width = if (drawable.intrinsicWidth > 0) drawable.intrinsicWidth else fallbackPx
        val height = if (drawable.intrinsicHeight > 0) drawable.intrinsicHeight else fallbackPx

        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        try {
            val canvas = Canvas(bitmap)
            drawable.setBounds(0, 0, canvas.width, canvas.height)
            drawable.draw(canvas)
            val output = ByteArrayOutputStream()
            bitmap.compress(compressFormat, clampedQuality, output)
            return output.toByteArray()
        } finally {
            bitmap.recycle()
        }
    }

    private fun resolveCompressFormat(formatCode: Int): Bitmap.CompressFormat {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            return when (formatCode) {
                0 -> Bitmap.CompressFormat.JPEG
                1 -> Bitmap.CompressFormat.PNG
                2 -> Bitmap.CompressFormat.WEBP_LOSSLESS
                3 -> Bitmap.CompressFormat.WEBP_LOSSY
                4 -> Bitmap.CompressFormat.WEBP_LOSSLESS
                else -> Bitmap.CompressFormat.PNG
            }
        }
        @Suppress("DEPRECATION")
        return when (formatCode) {
            0 -> Bitmap.CompressFormat.JPEG
            1 -> Bitmap.CompressFormat.PNG
            2, 3, 4 -> Bitmap.CompressFormat.WEBP
            else -> Bitmap.CompressFormat.PNG
        }
    }

    // --- Install source, permissions & signing ---

    fun canRequestPackageInstalls(context: Context): Boolean {
        val app = appContext(context)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            return app.packageManager.canRequestPackageInstalls()
        }
        @Suppress("DEPRECATION")
        return Settings.Secure.getInt(
            app.contentResolver,
            Settings.Secure.INSTALL_NON_MARKET_APPS,
            0,
        ) == 1
    }

    fun canPackageQuery(
        context: Context,
        sourcePackageName: String,
        targetPackageName: String,
    ): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            return false
        }
        return pm(context).canPackageQuery(sourcePackageName, targetPackageName)
    }

    fun getInstallSourceInfoJson(context: Context, packageName: String): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            return null
        }
        val info = try {
            pm(context).getInstallSourceInfo(packageName)
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        return PackageJsonEncoder.encodeInstallSourceInfo(info).toString()
    }

    fun getInstallerPackageName(context: Context, packageName: String): String? {
        val manager = pm(context)
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                manager.getInstallSourceInfo(packageName).installingPackageName
            } else {
                @Suppress("DEPRECATION")
                manager.getInstallerPackageName(packageName)
            }
        } catch (_: PackageManager.NameNotFoundException) {
            null
        } catch (_: IllegalArgumentException) {
            null
        }
    }

    fun setInstallerPackageName(
        context: Context,
        targetPackage: String,
        installerPackageName: String?,
    ) {
        pm(context).setInstallerPackageName(targetPackage, installerPackageName)
    }

    fun checkPermission(context: Context, packageName: String, permName: String): Int =
        pm(context).checkPermission(permName, packageName)

    fun checkSignatures(context: Context, packageName1: String, packageName2: String): Int =
        pm(context).checkSignatures(packageName1, packageName2)

    fun hasSigningCertificate(
        context: Context,
        packageName: String,
        certificateBytes: ByteArray,
        certTypeCode: Int,
    ): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) {
            return false
        }
        val certType = decodeCertType(certTypeCode)
        return pm(context).hasSigningCertificate(packageName, certificateBytes, certType)
    }

    fun hasSigningCertificateByUid(
        context: Context,
        uid: Int,
        certificateBytes: ByteArray,
        certTypeCode: Int,
    ): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) {
            return false
        }
        val certType = decodeCertType(certTypeCode)
        return pm(context).hasSigningCertificate(uid, certificateBytes, certType)
    }

    private fun decodeCertType(certTypeCode: Int): Int = when (certTypeCode) {
        0 -> PackageManager.CERT_INPUT_RAW_X509
        1 -> PackageManager.CERT_INPUT_SHA256
        else -> throw IllegalArgumentException("Unknown certificate type code: $certTypeCode")
    }

    fun getPackagesHoldingPermissionsJson(
        context: Context,
        permissions: Array<String>,
        flags: Long,
    ): String {
        val manager = pm(context)
        val packages = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            manager.getPackagesHoldingPermissions(
                permissions,
                PackageManager.PackageInfoFlags.of(flags),
            )
        } else {
            @Suppress("DEPRECATION")
            manager.getPackagesHoldingPermissions(permissions, flags.toInt())
        }
        return PackageJsonEncoder.encodeList(packages, PackageJsonEncoder::encodePackageInfo)
            .toString()
    }

    fun getAllPermissionGroupsJson(context: Context, flags: Int): String {
        val groups = pm(context).getAllPermissionGroups(flags)
        return PackageJsonEncoder.encodeList(groups, PackageJsonEncoder::encodePermissionGroupInfo)
            .toString()
    }

    fun getPermissionGroupInfoJson(context: Context, groupName: String, flags: Int): String? {
        val info = try {
            pm(context).getPermissionGroupInfo(groupName, flags)
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        return PackageJsonEncoder.encodePermissionGroupInfo(info).toString()
    }

    fun getPermissionInfoJson(context: Context, permName: String, flags: Int): String? {
        val info = try {
            pm(context).getPermissionInfo(permName, flags)
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        return PackageJsonEncoder.encodePermissionInfo(info).toString()
    }

    fun queryPermissionsByGroupJson(
        context: Context,
        permissionGroup: String?,
        flags: Int,
    ): String {
        val permissions = try {
            pm(context).queryPermissionsByGroup(permissionGroup, flags)
        } catch (_: PackageManager.NameNotFoundException) {
            return "[]"
        }
        return PackageJsonEncoder.encodeList(permissions, PackageJsonEncoder::encodePermissionInfo)
            .toString()
    }

    fun removePermission(context: Context, permName: String) {
        pm(context).removePermission(permName)
    }

    fun isPermissionRevokedByPolicy(
        context: Context,
        packageName: String,
        permName: String,
    ): Boolean = pm(context).isPermissionRevokedByPolicy(permName, packageName)

    fun getBackgroundPermissionOptionLabel(context: Context): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            return null
        }
        return pm(context).backgroundPermissionOptionLabel.toString()
    }

    fun getWhitelistedRestrictedPermissions(
        context: Context,
        packageName: String,
        whitelistFlags: Int,
    ): Array<String>? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return null
        }
        return try {
            pm(context).getWhitelistedRestrictedPermissions(packageName, whitelistFlags)
                .toTypedArray()
        } catch (_: PackageManager.NameNotFoundException) {
            null
        }
    }

    fun addWhitelistedRestrictedPermission(
        context: Context,
        packageName: String,
        permName: String,
        whitelistFlags: Int,
    ): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            throw UnsupportedOperationException(
                "addWhitelistedRestrictedPermission requires Android API 29 (Q) or higher.",
            )
        }
        return pm(context).addWhitelistedRestrictedPermission(
            packageName,
            permName,
            whitelistFlags,
        )
    }

    fun removeWhitelistedRestrictedPermission(
        context: Context,
        packageName: String,
        permName: String,
        whitelistFlags: Int,
    ): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            throw UnsupportedOperationException(
                "removeWhitelistedRestrictedPermission requires Android API 29 (Q) or higher.",
            )
        }
        return pm(context).removeWhitelistedRestrictedPermission(
            packageName,
            permName,
            whitelistFlags,
        )
    }

    fun requestChecksums(
        context: Context,
        packageName: String,
        includeSplits: Boolean,
        required: Int,
        trustedInstallerCertsBase64: Array<String>,
        trustAll: Boolean,
        callback: ChecksumsCallback,
    ) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            callback.onError(
                UnsupportedOperationException::class.java.name,
                "requestChecksums requires Android API 31 (S) or higher.",
            )
            return
        }
        try {
            val trustedInstallers: List<Certificate> = if (trustAll) {
                PackageManager.TRUST_ALL
            } else if (trustedInstallerCertsBase64.isEmpty()) {
                PackageManager.TRUST_NONE
            } else {
                val factory = CertificateFactory.getInstance("X.509")
                trustedInstallerCertsBase64.map { b64 ->
                    val bytes = Base64.decode(b64, Base64.DEFAULT)
                    ByteArrayInputStream(bytes).use { factory.generateCertificate(it) }
                }
            }
            pm(context).requestChecksums(
                packageName,
                includeSplits,
                required,
                trustedInstallers,
            ) { checksums ->
                try {
                    val json = PackageJsonEncoder.encodeList(
                        checksums,
                        PackageJsonEncoder::encodeApkChecksum,
                    ).toString()
                    callback.onSuccess(json)
                } catch (t: Throwable) {
                    callback.onError(t::class.java.name, t.message)
                }
            }
        } catch (t: Throwable) {
            callback.onError(t::class.java.name, t.message)
        }
    }

    // --- Components, UIDs, features, modules & properties ---

    fun canonicalToCurrentPackageNames(
        context: Context,
        packageNames: Array<String>,
    ): Array<String> = pm(context).canonicalToCurrentPackageNames(packageNames)

    fun currentToCanonicalPackageNames(
        context: Context,
        packageNames: Array<String>,
    ): Array<String> = pm(context).currentToCanonicalPackageNames(packageNames)

    fun getNameForUid(context: Context, uid: Int): String? = pm(context).getNameForUid(uid)

    fun getPackagesForUid(context: Context, uid: Int): Array<String>? =
        pm(context).getPackagesForUid(uid)

    fun getPackageUid(context: Context, packageName: String, flags: Long): Int {
        val manager = pm(context)
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                manager.getPackageUid(packageName, PackageManager.PackageInfoFlags.of(flags))
            } else {
                @Suppress("DEPRECATION")
                manager.getPackageUid(packageName, flags.toInt())
            }
        } catch (_: PackageManager.NameNotFoundException) {
            -1
        }
    }

    fun getPackageGids(context: Context, packageName: String, flags: Long): IntArray? {
        val manager = pm(context)
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                manager.getPackageGids(packageName, PackageManager.PackageInfoFlags.of(flags))
            } else {
                @Suppress("DEPRECATION")
                manager.getPackageGids(packageName, flags.toInt())
            }
        } catch (_: PackageManager.NameNotFoundException) {
            null
        }
    }

    fun getTargetSdkVersion(context: Context, packageName: String): Int {
        val manager = pm(context)
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                manager.getTargetSdkVersion(packageName)
            } else {
                @Suppress("DEPRECATION")
                manager.getApplicationInfo(packageName, 0).targetSdkVersion
            }
        } catch (_: PackageManager.NameNotFoundException) {
            -1
        }
    }

    fun getActivityInfoJson(context: Context, pkg: String, cls: String, flags: Long): String? {
        val manager = pm(context)
        val component = ComponentName(pkg, cls)
        val info = try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                manager.getActivityInfo(component, PackageManager.ComponentInfoFlags.of(flags))
            } else {
                @Suppress("DEPRECATION")
                manager.getActivityInfo(component, flags.toInt())
            }
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        return PackageJsonEncoder.encodeActivityInfo(info).toString()
    }

    fun getReceiverInfoJson(context: Context, pkg: String, cls: String, flags: Long): String? {
        val manager = pm(context)
        val component = ComponentName(pkg, cls)
        val info = try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                manager.getReceiverInfo(component, PackageManager.ComponentInfoFlags.of(flags))
            } else {
                @Suppress("DEPRECATION")
                manager.getReceiverInfo(component, flags.toInt())
            }
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        return PackageJsonEncoder.encodeActivityInfo(info).toString()
    }

    fun getServiceInfoJson(context: Context, pkg: String, cls: String, flags: Long): String? {
        val manager = pm(context)
        val component = ComponentName(pkg, cls)
        val info = try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                manager.getServiceInfo(component, PackageManager.ComponentInfoFlags.of(flags))
            } else {
                @Suppress("DEPRECATION")
                manager.getServiceInfo(component, flags.toInt())
            }
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        return PackageJsonEncoder.encodeServiceInfo(info).toString()
    }

    fun getProviderInfoJson(context: Context, pkg: String, cls: String, flags: Long): String? {
        val manager = pm(context)
        val component = ComponentName(pkg, cls)
        val info = try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                manager.getProviderInfo(component, PackageManager.ComponentInfoFlags.of(flags))
            } else {
                @Suppress("DEPRECATION")
                manager.getProviderInfo(component, flags.toInt())
            }
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        return PackageJsonEncoder.encodeProviderInfo(info).toString()
    }

    fun queryContentProvidersJson(
        context: Context,
        processName: String?,
        uid: Int,
        flags: Long,
    ): String {
        val manager = pm(context)
        val providers = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            manager.queryContentProviders(
                processName,
                uid,
                PackageManager.ComponentInfoFlags.of(flags),
            )
        } else {
            @Suppress("DEPRECATION")
            manager.queryContentProviders(processName, uid, flags.toInt())
        }
        return PackageJsonEncoder.encodeList(providers, PackageJsonEncoder::encodeProviderInfo)
            .toString()
    }

    fun resolveContentProviderJson(context: Context, authority: String, flags: Long): String? {
        val manager = pm(context)
        val provider = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            manager.resolveContentProvider(authority, PackageManager.ComponentInfoFlags.of(flags))
        } else {
            @Suppress("DEPRECATION")
            manager.resolveContentProvider(authority, flags.toInt())
        } ?: return null
        return PackageJsonEncoder.encodeProviderInfo(provider).toString()
    }

    fun getInstrumentationInfoJson(
        context: Context,
        pkg: String,
        cls: String,
        flags: Int,
    ): String? {
        val info = try {
            pm(context).getInstrumentationInfo(ComponentName(pkg, cls), flags)
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        return PackageJsonEncoder.encodeInstrumentationInfo(info).toString()
    }

    fun queryInstrumentationJson(context: Context, targetPackage: String, flags: Int): String {
        val list = pm(context).queryInstrumentation(targetPackage, flags)
        return PackageJsonEncoder.encodeList(list, PackageJsonEncoder::encodeInstrumentationInfo)
            .toString()
    }

    fun getSystemAvailableFeaturesJson(context: Context): String {
        val features = pm(context).systemAvailableFeatures ?: emptyArray()
        return PackageJsonEncoder.encodeList(
            features.asList(),
            PackageJsonEncoder::encodeFeatureInfo,
        ).toString()
    }

    fun getSystemSharedLibraryNames(context: Context): Array<String> =
        pm(context).systemSharedLibraryNames ?: emptyArray()

    fun hasSystemFeature(
        context: Context,
        featureName: String,
        hasVersion: Boolean,
        version: Int,
    ): Boolean = if (hasVersion) {
        pm(context).hasSystemFeature(featureName, version)
    } else {
        pm(context).hasSystemFeature(featureName)
    }

    fun isSafeMode(context: Context): Boolean = pm(context).isSafeMode

    fun isDeviceUpgrading(context: Context): Int {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return TRI_STATE_NULL
        }
        return encodeTriState(pm(context).isDeviceUpgrading)
    }

    fun isInstantApp(context: Context, packageName: String?): Int {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return TRI_STATE_NULL
        }
        val manager = pm(context)
        val result = if (packageName == null) {
            manager.isInstantApp
        } else {
            manager.isInstantApp(packageName)
        }
        return encodeTriState(result)
    }

    fun isPackageSuspended(context: Context, packageName: String?): Int {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return TRI_STATE_NULL
        }
        val manager = pm(context)
        return try {
            val result = if (packageName == null) {
                manager.isPackageSuspended
            } else {
                manager.isPackageSuspended(packageName)
            }
            encodeTriState(result)
        } catch (_: PackageManager.NameNotFoundException) {
            TRI_STATE_NULL
        }
    }

    fun isAutoRevokeWhitelisted(context: Context, packageName: String?): Int {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            return TRI_STATE_NULL
        }
        val manager = pm(context)
        return try {
            val result = if (packageName == null) {
                manager.isAutoRevokeWhitelisted
            } else {
                manager.isAutoRevokeWhitelisted(packageName)
            }
            encodeTriState(result)
        } catch (_: PackageManager.NameNotFoundException) {
            TRI_STATE_NULL
        }
    }

    fun setAutoRevokeWhitelisted(
        context: Context,
        packageName: String,
        whitelisted: Boolean,
    ): Int {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            return TRI_STATE_NULL
        }
        return encodeTriState(pm(context).setAutoRevokeWhitelisted(packageName, whitelisted))
    }

    fun getChangedPackagesJson(context: Context, sequenceNumber: Int): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return null
        }
        val changed = pm(context).getChangedPackages(sequenceNumber) ?: return null
        return PackageJsonEncoder.encodeChangedPackages(changed).toString()
    }

    fun getInstalledModulesJson(context: Context, flags: Int): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return null
        }
        val modules = pm(context).getInstalledModules(flags)
        return PackageJsonEncoder.encodeList(modules, PackageJsonEncoder::encodeModuleInfo)
            .toString()
    }

    fun getModuleInfoJson(context: Context, packageName: String, flags: Int): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return null
        }
        val info = try {
            pm(context).getModuleInfo(packageName, flags)
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        return PackageJsonEncoder.encodeModuleInfo(info).toString()
    }

    fun getPropertyJson(context: Context, propertyName: String, packageName: String): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            return null
        }
        val prop = try {
            pm(context).getProperty(propertyName, packageName)
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        return PackageJsonEncoder.encodeProperty(prop).toString()
    }

    fun queryActivityPropertyJson(context: Context, propertyName: String): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            return null
        }
        return PackageJsonEncoder.encodeList(
            pm(context).queryActivityProperty(propertyName),
            PackageJsonEncoder::encodeProperty,
        ).toString()
    }

    fun queryApplicationPropertyJson(context: Context, propertyName: String): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            return null
        }
        return PackageJsonEncoder.encodeList(
            pm(context).queryApplicationProperty(propertyName),
            PackageJsonEncoder::encodeProperty,
        ).toString()
    }

    fun queryProviderPropertyJson(context: Context, propertyName: String): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            return null
        }
        return PackageJsonEncoder.encodeList(
            pm(context).queryProviderProperty(propertyName),
            PackageJsonEncoder::encodeProperty,
        ).toString()
    }

    fun queryReceiverPropertyJson(context: Context, propertyName: String): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            return null
        }
        return PackageJsonEncoder.encodeList(
            pm(context).queryReceiverProperty(propertyName),
            PackageJsonEncoder::encodeProperty,
        ).toString()
    }

    fun queryServicePropertyJson(context: Context, propertyName: String): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            return null
        }
        return PackageJsonEncoder.encodeList(
            pm(context).queryServiceProperty(propertyName),
            PackageJsonEncoder::encodeProperty,
        ).toString()
    }

    fun getSyntheticAppDetailsActivityEnabled(context: Context, packageName: String): Int {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return TRI_STATE_NULL
        }
        return try {
            encodeTriState(pm(context).getSyntheticAppDetailsActivityEnabled(packageName))
        } catch (_: PackageManager.NameNotFoundException) {
            TRI_STATE_NULL
        }
    }

    fun getMimeGroup(context: Context, mimeGroup: String): Array<String>? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            return null
        }
        return try {
            pm(context).getMimeGroup(mimeGroup).toTypedArray()
        } catch (_: IllegalArgumentException) {
            null
        }
    }

    fun setMimeGroup(context: Context, mimeGroup: String, mimeTypes: Array<String>) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            throw UnsupportedOperationException(
                "setMimeGroup requires Android API 30 (R) or higher.",
            )
        }
        pm(context).setMimeGroup(mimeGroup, mimeTypes.toSet())
    }

    fun getInstantAppCookie(context: Context): ByteArray? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return null
        }
        return pm(context).instantAppCookie
    }

    fun getInstantAppCookieMaxBytes(context: Context): Int {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return -1
        }
        return pm(context).instantAppCookieMaxBytes
    }

    fun clearInstantAppCookie(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            pm(context).clearInstantAppCookie()
        }
    }

    fun updateInstantAppCookie(context: Context, cookie: ByteArray?) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            throw UnsupportedOperationException(
                "updateInstantAppCookie requires Android API 26 (O) or higher.",
            )
        }
        pm(context).updateInstantAppCookie(cookie)
    }

    fun getSuspendedPackageAppExtrasJson(context: Context): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) {
            return null
        }
        val extras = pm(context).suspendedPackageAppExtras ?: return null
        return PackageJsonEncoder.encodeBundle(extras).toString()
    }

    // --- Enabled settings, launching & verification ---

    fun getApplicationEnabledSetting(context: Context, packageName: String): Int =
        try {
            pm(context).getApplicationEnabledSetting(packageName)
        } catch (_: IllegalArgumentException) {
            -1
        }

    fun setApplicationEnabledSetting(
        context: Context,
        packageName: String,
        newState: Int,
        flags: Int,
    ) {
        pm(context).setApplicationEnabledSetting(packageName, newState, flags)
    }

    fun getComponentEnabledSetting(context: Context, pkg: String, cls: String): Int =
        try {
            pm(context).getComponentEnabledSetting(ComponentName(pkg, cls))
        } catch (_: IllegalArgumentException) {
            -1
        }

    fun setComponentEnabledSetting(
        context: Context,
        pkg: String,
        cls: String,
        newState: Int,
        flags: Int,
    ) {
        pm(context).setComponentEnabledSetting(ComponentName(pkg, cls), newState, flags)
    }

    fun setApplicationCategoryHint(context: Context, packageName: String, categoryHint: Int) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            throw UnsupportedOperationException(
                "setApplicationCategoryHint requires Android API 26 (O) or higher.",
            )
        }
        pm(context).setApplicationCategoryHint(packageName, categoryHint)
    }

    fun verifyPendingInstall(context: Context, id: Int, verificationCode: Int) {
        pm(context).verifyPendingInstall(id, verificationCode)
    }

    fun openApp(context: Context, packageName: String): Boolean {
        val app = appContext(context)
        val launchIntent = app.packageManager.getLaunchIntentForPackage(packageName) ?: return false
        launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        app.startActivity(launchIntent)
        return true
    }

    fun launchLeanback(context: Context, packageName: String): Boolean {
        val app = appContext(context)
        val launchIntent = app.packageManager.getLeanbackLaunchIntentForPackage(packageName)
            ?: return false
        launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        app.startActivity(launchIntent)
        return true
    }
}
