package ru.deminearchiver.itmo_market.android_package_installer_manager

import android.annotation.TargetApi
import android.content.pm.ActivityInfo
import android.content.pm.ApkChecksum
import android.content.pm.ApplicationInfo
import android.content.pm.ChangedPackages
import android.content.pm.ComponentInfo
import android.content.pm.ConfigurationInfo
import android.content.pm.FeatureGroupInfo
import android.content.pm.FeatureInfo
import android.content.pm.InstallSourceInfo
import android.content.pm.InstrumentationInfo
import android.content.pm.ModuleInfo
import android.content.pm.PackageInfo
import android.content.pm.PackageItemInfo
import android.content.pm.PackageManager
import android.content.pm.PermissionGroupInfo
import android.content.pm.PermissionInfo
import android.content.pm.ProviderInfo
import android.content.pm.ServiceInfo
import android.content.pm.SigningInfo
import android.os.Build
import android.os.Bundle
import android.util.Base64
import org.json.JSONArray
import org.json.JSONObject
import java.security.PublicKey
import java.security.cert.Certificate
import java.security.cert.CertificateEncodingException

internal object PackageJsonEncoder {
    fun <T> encodeList(items: List<T>, encoder: (T) -> JSONObject): JSONArray {
        val array = JSONArray()
        for (item in items) {
            array.put(encoder(item))
        }
        return array
    }

    fun encodePackageInfo(info: PackageInfo): JSONObject = JSONObject().apply {
        putOpt("packageName", info.packageName)
        putStringArray("splitNames", info.splitNames)
        putOpt("versionName", info.versionName)
        @Suppress("DEPRECATION")
        put("versionCode", info.versionCode)
        putOpt("sharedUserId", info.sharedUserId)
        put("sharedUserLabel", info.sharedUserLabel)
        info.applicationInfo?.let { put("applicationInfo", encodeApplicationInfo(it)) }
        put("firstInstallTime", info.firstInstallTime)
        put("lastUpdateTime", info.lastUpdateTime)
        putIntArray("gids", info.gids)
        info.activities?.let { put("activities", encodeList(it.asList(), ::encodeActivityInfo)) }
        info.receivers?.let { put("receivers", encodeList(it.asList(), ::encodeActivityInfo)) }
        info.services?.let { put("services", encodeList(it.asList(), ::encodeServiceInfo)) }
        info.providers?.let { put("providers", encodeList(it.asList(), ::encodeProviderInfo)) }
        info.instrumentation?.let {
            put("instrumentation", encodeList(it.asList(), ::encodeInstrumentationInfo))
        }
        info.permissions?.let {
            put("permissions", encodeList(it.asList(), ::encodePermissionInfo))
        }
        putStringArray("requestedPermissions", info.requestedPermissions)
        putIntArray("requestedPermissionsFlags", info.requestedPermissionsFlags)
        info.configPreferences?.let {
            put("configPreferences", encodeList(it.asList(), ::encodeConfigurationInfo))
        }
        info.reqFeatures?.let { put("reqFeatures", encodeList(it.asList(), ::encodeFeatureInfo)) }
        info.featureGroups?.let {
            put("featureGroups", encodeList(it.asList(), ::encodeFeatureGroupInfo))
        }
        put("installLocation", info.installLocation)
        put("baseRevisionCode", info.baseRevisionCode)
        putIntArray("splitRevisionCodes", info.splitRevisionCodes)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            put("longVersionCode", info.longVersionCode)
            info.signingInfo?.let { put("signingInfo", encodeSigningInfo(it)) }
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            put("isApex", info.isApex)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            info.attributions?.let { attributions ->
                val arr = JSONArray()
                for (attr in attributions) {
                    arr.put(
                        JSONObject().apply {
                            put("label", attr.label)
                            putOpt("tag", attr.tag)
                        },
                    )
                }
                put("attributions", arr)
            }
        }
    }

    fun encodeApplicationInfo(info: ApplicationInfo): JSONObject =
        encodePackageItemInfo(info).apply {
            putOpt("backupAgentName", info.backupAgentName)
            putOpt("className", info.className)
            put("compatibleWidthLimitDp", info.compatibleWidthLimitDp)
            putOpt("dataDir", info.dataDir)
            put("descriptionRes", info.descriptionRes)
            put("enabled", info.enabled)
            put("flags", info.flags)
            put("largestWidthLimitDp", info.largestWidthLimitDp)
            putOpt("manageSpaceActivityName", info.manageSpaceActivityName)
            putOpt("nativeLibraryDir", info.nativeLibraryDir)
            putOpt("permission", info.permission)
            putOpt("processName", info.processName)
            putOpt("publicSourceDir", info.publicSourceDir)
            put("requiresSmallestWidthDp", info.requiresSmallestWidthDp)
            putStringArray("sharedLibraryFiles", info.sharedLibraryFiles)
            putOpt("sourceDir", info.sourceDir)
            putStringArray("splitPublicSourceDirs", info.splitPublicSourceDirs)
            putStringArray("splitSourceDirs", info.splitSourceDirs)
            put("targetSdkVersion", info.targetSdkVersion)
            putOpt("taskAffinity", info.taskAffinity)
            put("theme", info.theme)
            put("uiOptions", info.uiOptions)
            put("uid", info.uid)
            putOpt("deviceProtectedDataDir", info.deviceProtectedDataDir)
            put("minSdkVersion", info.minSdkVersion)

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                put("category", info.category)
                putStringArray("splitNames", info.splitNames)
                putOpt("storageUuid", info.storageUuid?.toString())
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                put("isVirtualPreload", info.isVirtualPreload)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                putOpt("appComponentFactory", info.appComponentFactory)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put("isProfileableByShell", info.isProfileableByShell)
                put("isResourceOverlay", info.isResourceOverlay)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                put("gwpAsanMode", info.gwpAsanMode)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                put("compileSdkVersion", info.compileSdkVersion)
                putOpt("compileSdkVersionCodename", info.compileSdkVersionCodename)
                put("isProfileable", info.isProfileable)
                put("memtagMode", info.memtagMode)
                put("nativeHeapZeroInitialized", info.nativeHeapZeroInitialized)
                put("requestRawExternalStorageAccess", info.requestRawExternalStorageAccess)
                put("areAttributionsUserVisible", info.areAttributionsUserVisible())
            }
        }

    fun encodeActivityInfo(info: ActivityInfo): JSONObject =
        encodeComponentInfo(info).apply {
            put("theme", info.theme)
            put("launchMode", info.launchMode)
            put("documentLaunchMode", info.documentLaunchMode)
            put("persistableMode", info.persistableMode)
            put("maxRecents", info.maxRecents)
            putOpt("permission", info.permission)
            putOpt("taskAffinity", info.taskAffinity)
            putOpt("targetActivity", info.targetActivity)
            put("flags", info.flags)
            put("screenOrientation", info.screenOrientation)
            put("configChanges", info.configChanges)
            put("softInputMode", info.softInputMode)
            put("uiOptions", info.uiOptions)
            putOpt("parentActivityName", info.parentActivityName)
            put("themeResource", info.themeResource)
            info.windowLayout?.let { put("windowLayout", encodeWindowLayout(it)) }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                put("colorMode", info.colorMode)
            }
        }

    private fun encodeWindowLayout(layout: ActivityInfo.WindowLayout): JSONObject =
        JSONObject().apply {
            put("gravity", layout.gravity)
            put("height", layout.height)
            put("heightFraction", layout.heightFraction.toDouble())
            put("minHeight", layout.minHeight)
            put("minWidth", layout.minWidth)
            put("width", layout.width)
            put("widthFraction", layout.widthFraction.toDouble())
        }

    fun encodeServiceInfo(info: ServiceInfo): JSONObject =
        encodeComponentInfo(info).apply {
            putOpt("permission", info.permission)
            put("flags", info.flags)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put("foregroundServiceType", info.foregroundServiceType)
            }
        }

    fun encodeProviderInfo(info: ProviderInfo): JSONObject =
        encodeComponentInfo(info).apply {
            putOpt("authority", info.authority)
            putOpt("readPermission", info.readPermission)
            putOpt("writePermission", info.writePermission)
            put("grantUriPermissions", info.grantUriPermissions)
            put("multiprocess", info.multiprocess)
            put("initOrder", info.initOrder)
            put("flags", info.flags)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put("forceUriPermissions", info.forceUriPermissions)
            }
        }

    fun encodePermissionInfo(info: PermissionInfo): JSONObject =
        encodePackageItemInfo(info).apply {
            put("descriptionRes", info.descriptionRes)
            put("flags", info.flags)
            putOpt("group", info.group)
            putOpt("nonLocalizedDescription", info.nonLocalizedDescription?.toString())
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                put("protection", info.protection)
                put("protectionFlags", info.protectionFlags)
            } else {
                @Suppress("DEPRECATION")
                val level = info.protectionLevel
                put("protection", level and PermissionInfo.PROTECTION_MASK_BASE)
                @Suppress("DEPRECATION")
                put("protectionFlags", level and PermissionInfo.PROTECTION_MASK_FLAGS)
            }
        }

    fun encodePermissionGroupInfo(info: PermissionGroupInfo): JSONObject =
        encodePackageItemInfo(info).apply {
            put("descriptionRes", info.descriptionRes)
            put("flags", info.flags)
            put("priority", info.priority)
            putOpt("nonLocalizedDescription", info.nonLocalizedDescription?.toString())
        }

    fun encodeInstrumentationInfo(info: InstrumentationInfo): JSONObject =
        encodePackageItemInfo(info).apply {
            putOpt("targetPackage", info.targetPackage)
            putOpt("sourceDir", info.sourceDir)
            putOpt("publicSourceDir", info.publicSourceDir)
            putStringArray("splitSourceDirs", info.splitSourceDirs)
            putStringArray("splitPublicSourceDirs", info.splitPublicSourceDirs)
            putOpt("dataDir", info.dataDir)
            put("handleProfiling", info.handleProfiling)
            put("functionalTest", info.functionalTest)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                putStringArray("splitNames", info.splitNames)
                putOpt("targetProcesses", info.targetProcesses)
            }
        }

    fun encodeFeatureInfo(info: FeatureInfo): JSONObject = JSONObject().apply {
        putOpt("name", info.name)
        put("version", info.version)
        put("reqGlEsVersion", info.reqGlEsVersion)
        put("flags", info.flags)
        putOpt("glEsVersion", info.glEsVersion)
    }

    private fun encodeFeatureGroupInfo(info: FeatureGroupInfo): JSONObject = JSONObject().apply {
        val features = info.features?.asList() ?: emptyList()
        put("features", encodeList(features, ::encodeFeatureInfo))
    }

    fun encodeConfigurationInfo(info: ConfigurationInfo): JSONObject = JSONObject().apply {
        putOpt("glEsVersion", info.glEsVersion)
        put("reqGlEsVersion", info.reqGlEsVersion)
        put("reqInputFeatures", info.reqInputFeatures)
        put("reqKeyboardType", info.reqKeyboardType)
        put("reqNavigation", info.reqNavigation)
        put("reqTouchScreen", info.reqTouchScreen)
    }

    @TargetApi(Build.VERSION_CODES.R)
    fun encodeInstallSourceInfo(info: InstallSourceInfo): JSONObject = JSONObject().apply {
        putOpt("initiatingPackageName", info.initiatingPackageName)
        putOpt("installingPackageName", info.installingPackageName)
        putOpt("originatingPackageName", info.originatingPackageName)
        info.initiatingPackageSigningInfo?.let {
            put("initiatingPackageSigningInfo", encodeSigningInfo(it))
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            put("packageSource", info.packageSource)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            putOpt("updateOwnerPackageName", info.updateOwnerPackageName)
        }
    }

    @TargetApi(Build.VERSION_CODES.P)
    fun encodeSigningInfo(info: SigningInfo): JSONObject = JSONObject().apply {
        info.signingCertificateHistory?.let { history ->
            val arr = JSONArray()
            for (sig in history) {
                arr.put(Base64.encodeToString(sig.toByteArray(), Base64.NO_WRAP))
            }
            put("signingCertificateHistory", arr)
        }
        info.apkContentsSigners?.let { signers ->
            val arr = JSONArray()
            for (sig in signers) {
                arr.put(Base64.encodeToString(sig.toByteArray(), Base64.NO_WRAP))
            }
            put("apkContentsSigners", arr)
        }
        put("hasPastSigningCertificates", info.hasPastSigningCertificates())
        put("hasMultipleSigners", info.hasMultipleSigners())
    }

    @TargetApi(Build.VERSION_CODES.O)
    fun encodeChangedPackages(changed: ChangedPackages): JSONObject = JSONObject().apply {
        put("sequenceNumber", changed.sequenceNumber)
        val names = JSONArray()
        for (name in changed.packageNames) {
            names.put(name)
        }
        put("packageNames", names)
    }

    @TargetApi(Build.VERSION_CODES.Q)
    fun encodeModuleInfo(info: ModuleInfo): JSONObject = JSONObject().apply {
        put("isHidden", info.isHidden)
        putOpt("name", info.name?.toString())
        putOpt("packageName", info.packageName)
    }

    @TargetApi(Build.VERSION_CODES.S)
    fun encodeProperty(prop: PackageManager.Property): JSONObject = JSONObject().apply {
        putOpt("className", prop.className)
        putOpt("name", prop.name)
        putOpt("packageName", prop.packageName)
        when {
            prop.isBoolean -> {
                put("valueType", "boolean")
                put("value", prop.boolean)
            }
            prop.isFloat -> {
                put("valueType", "float")
                put("value", prop.float.toDouble())
            }
            prop.isInteger -> {
                put("valueType", "integer")
                put("value", prop.integer)
            }
            prop.isResourceId -> {
                put("valueType", "resourceId")
                put("value", prop.resourceId)
            }
            prop.isString -> {
                put("valueType", "string")
                putOpt("value", prop.string)
            }
            else -> {
                put("valueType", "null")
            }
        }
    }

    @TargetApi(Build.VERSION_CODES.S)
    fun encodeApkChecksum(checksum: ApkChecksum): JSONObject = JSONObject().apply {
        checksum.installerCertificate?.let {
            put("installerCertificate", encodeCertificate(it))
        }
        putOpt("installerPackageName", checksum.installerPackageName)
        putOpt("splitName", checksum.splitName)
        put("type", checksum.type)
        put("value", Base64.encodeToString(checksum.value, Base64.NO_WRAP))
    }

    private fun encodeCertificate(cert: Certificate): JSONObject = JSONObject().apply {
        val encoded = try {
            Base64.encodeToString(cert.encoded, Base64.NO_WRAP)
        } catch (_: CertificateEncodingException) {
            null
        }
        putOpt("encoded", encoded)
        cert.publicKey?.let { put("publicKey", encodePublicKey(it)) }
        putOpt("type", cert.type)
    }

    private fun encodePublicKey(key: PublicKey): JSONObject = JSONObject().apply {
        putOpt("algorithm", key.algorithm)
        key.encoded?.let { put("encoded", Base64.encodeToString(it, Base64.NO_WRAP)) }
        putOpt("format", key.format)
    }

    private fun encodeComponentInfo(info: ComponentInfo): JSONObject =
        encodePackageItemInfo(info).apply {
            info.applicationInfo?.let { put("applicationInfo", encodeApplicationInfo(it)) }
            putOpt("processName", info.processName)
            put("descriptionRes", info.descriptionRes)
            put("enabled", info.enabled)
            put("exported", info.exported)
            put("isEnabled", info.isEnabled)
            put("iconResource", info.iconResource)
            put("logoResource", info.logoResource)
            put("bannerResource", info.bannerResource)
            put("directBootAware", info.directBootAware)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                putOpt("splitName", info.splitName)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                putStringArray("attributionTags", info.attributionTags)
            }
        }

    private fun encodePackageItemInfo(info: PackageItemInfo): JSONObject = JSONObject().apply {
        putOpt("name", info.name)
        putOpt("packageName", info.packageName)
        put("labelRes", info.labelRes)
        putOpt("nonLocalizedLabel", info.nonLocalizedLabel?.toString())
        put("icon", info.icon)
        put("banner", info.banner)
        put("logo", info.logo)
        info.metaData?.let { put("metaData", encodeBundle(it)) }
    }

    fun encodeBundle(bundle: Bundle): JSONObject {
        val json = JSONObject()
        for (key in bundle.keySet()) {
            @Suppress("DEPRECATION")
            val value = bundle.get(key)
            json.put(key, encodeBundleValue(value))
        }
        return json
    }

    private fun encodeBundleValue(value: Any?): Any = when (value) {
        null -> JSONObject.NULL
        is Boolean, is Int, is Long, is String -> value
        is Float -> if (value.isFinite()) value.toDouble() else value.toString()
        is Double -> if (value.isFinite()) value else value.toString()
        is Short -> value.toInt()
        is Byte -> value.toInt()
        is Char -> value.toString()
        is CharSequence -> value.toString()
        is Bundle -> encodeBundle(value)
        is BooleanArray -> JSONArray().apply { value.forEach { put(it) } }
        is IntArray -> JSONArray().apply { value.forEach { put(it) } }
        is LongArray -> JSONArray().apply { value.forEach { put(it) } }
        is FloatArray -> JSONArray().apply {
            value.forEach { put(if (it.isFinite()) it.toDouble() else it.toString()) }
        }
        is DoubleArray -> JSONArray().apply {
            value.forEach { put(if (it.isFinite()) it else it.toString()) }
        }
        is ByteArray -> Base64.encodeToString(value, Base64.NO_WRAP)
        is Array<*> -> JSONArray().apply { value.forEach { put(encodeBundleValue(it)) } }
        is Collection<*> -> JSONArray().apply { value.forEach { put(encodeBundleValue(it)) } }
        else -> value.toString()
    }

    private fun JSONObject.putStringArray(key: String, values: Array<String>?) {
        if (values == null) return
        val arr = JSONArray()
        for (item in values) {
            arr.put(item)
        }
        put(key, arr)
    }

    private fun JSONObject.putIntArray(key: String, values: IntArray?) {
        if (values == null) return
        val arr = JSONArray()
        for (item in values) {
            arr.put(item)
        }
        put(key, arr)
    }
}
