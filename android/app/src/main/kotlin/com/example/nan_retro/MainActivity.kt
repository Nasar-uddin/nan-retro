package com.example.nan_retro

import android.app.role.RoleManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.BatteryManager
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    companion object {
        private const val METHOD_CHANNEL = "com.nan_retro.launcher/apps"
        private const val EVENT_CHANNEL = "com.nan_retro.launcher/app_events"

        private const val METHOD_LIST_INSTALLED_APPS = "listInstalledApps"
        private const val METHOD_GET_APP_ICON = "getAppIcon"
        private const val METHOD_LAUNCH_APP = "launchApp"
        private const val METHOD_OPEN_APP_INFO = "openAppInfo"
        private const val METHOD_UNINSTALL_APP = "uninstallApp"
        private const val METHOD_IS_DEFAULT_LAUNCHER = "isDefaultLauncher"
        private const val METHOD_REQUEST_DEFAULT_LAUNCHER = "requestDefaultLauncher"
        private const val METHOD_GET_BATTERY_LEVEL = "getBatteryLevel"

        private const val ARG_PACKAGE_NAME = "packageName"
        private const val ARG_CLASS_NAME = "className"

        private const val KEY_LABEL = "label"
        private const val KEY_TYPE = "type"

        private const val EVENT_ADDED = "added"
        private const val EVENT_CHANGED = "changed"
        private const val EVENT_REMOVED = "removed"

        private const val ICON_SIZE_PX = 144
        private const val REQUEST_CODE_ROLE_HOME = 1001
    }

    private var eventSink: EventChannel.EventSink? = null
    private var packageReceiver: BroadcastReceiver? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            METHOD_CHANNEL,
        ).setMethodCallHandler(::handleMethodCall)

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            EVENT_CHANNEL,
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events
                registerPackageReceiver()
            }

            override fun onCancel(arguments: Any?) {
                unregisterPackageReceiver()
                eventSink = null
            }
        })
    }

    override fun onDestroy() {
        unregisterPackageReceiver()
        super.onDestroy()
    }

    private fun handleMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                METHOD_LIST_INSTALLED_APPS -> {
                    result.success(listInstalledApps())
                }

                METHOD_GET_APP_ICON -> {
                    val packageName = call.argument<String>(ARG_PACKAGE_NAME)
                    val className = call.argument<String>(ARG_CLASS_NAME)
                    if (packageName.isNullOrBlank()) {
                        result.error("INVALID_ARGS", "packageName is required", null)
                        return
                    }
                    result.success(getAppIconBytes(packageName, className))
                }

                METHOD_LAUNCH_APP -> {
                    val packageName = call.argument<String>(ARG_PACKAGE_NAME)
                    val className = call.argument<String>(ARG_CLASS_NAME)
                    if (packageName.isNullOrBlank()) {
                        result.error("INVALID_ARGS", "packageName is required", null)
                        return
                    }
                    result.success(launchApp(packageName, className))
                }

                METHOD_OPEN_APP_INFO -> {
                    val packageName = call.argument<String>(ARG_PACKAGE_NAME)
                    if (packageName.isNullOrBlank()) {
                        result.error("INVALID_ARGS", "packageName is required", null)
                        return
                    }
                    openAppInfo(packageName)
                    result.success(true)
                }

                METHOD_UNINSTALL_APP -> {
                    val packageName = call.argument<String>(ARG_PACKAGE_NAME)
                    if (packageName.isNullOrBlank()) {
                        result.error("INVALID_ARGS", "packageName is required", null)
                        return
                    }
                    uninstallApp(packageName)
                    result.success(true)
                }

                METHOD_IS_DEFAULT_LAUNCHER -> {
                    result.success(isDefaultLauncher())
                }

                METHOD_REQUEST_DEFAULT_LAUNCHER -> {
                    requestDefaultLauncher()
                    result.success(true)
                }

                METHOD_GET_BATTERY_LEVEL -> {
                    result.success(getBatteryLevel())
                }

                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            result.error("PLATFORM_ERROR", e.message ?: "Unexpected Android error", null)
        }
    }

    private fun listInstalledApps(): List<Map<String, String>> {
        val intent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }
        val resolveInfos = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            packageManager.queryIntentActivities(
                intent,
                PackageManager.ResolveInfoFlags.of(0L),
            )
        } else {
            @Suppress("DEPRECATION")
            packageManager.queryIntentActivities(intent, 0)
        }

        val selfPackage = packageName
        return resolveInfos
            .mapNotNull { info ->
                val activityInfo = info.activityInfo ?: return@mapNotNull null
                val pkg = activityInfo.packageName ?: return@mapNotNull null
                if (pkg == selfPackage) return@mapNotNull null
                val cls = activityInfo.name ?: return@mapNotNull null
                val label = info.loadLabel(packageManager)?.toString()?.trim().orEmpty()
                mapOf(
                    ARG_PACKAGE_NAME to pkg,
                    ARG_CLASS_NAME to cls,
                    KEY_LABEL to if (label.isNotEmpty()) label else pkg,
                )
            }
            .distinctBy { "${it[ARG_PACKAGE_NAME]}/${it[ARG_CLASS_NAME]}" }
            .sortedBy { it[KEY_LABEL]?.lowercase() ?: "" }
    }

    private fun getAppIconBytes(packageName: String, className: String?): ByteArray? {
        val drawable: Drawable = try {
            if (!className.isNullOrBlank()) {
                packageManager.getActivityIcon(ComponentName(packageName, className))
            } else {
                packageManager.getApplicationIcon(packageName)
            }
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }

        val bitmap = drawableToBitmap(drawable)
        val output = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, output)
        return output.toByteArray()
    }

    private fun drawableToBitmap(drawable: Drawable): Bitmap {
        if (drawable is BitmapDrawable && drawable.bitmap != null) {
            val existing = drawable.bitmap
            return if (existing.width > ICON_SIZE_PX || existing.height > ICON_SIZE_PX) {
                Bitmap.createScaledBitmap(existing, ICON_SIZE_PX, ICON_SIZE_PX, true)
            } else {
                existing
            }
        }

        val width = if (drawable.intrinsicWidth > 0) {
            minOf(drawable.intrinsicWidth, ICON_SIZE_PX)
        } else {
            ICON_SIZE_PX
        }
        val height = if (drawable.intrinsicHeight > 0) {
            minOf(drawable.intrinsicHeight, ICON_SIZE_PX)
        } else {
            ICON_SIZE_PX
        }
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, canvas.width, canvas.height)
        drawable.draw(canvas)
        return bitmap
    }

    private fun launchApp(packageName: String, className: String?): Boolean {
        val launchIntent = if (!className.isNullOrBlank()) {
            Intent(Intent.ACTION_MAIN).apply {
                addCategory(Intent.CATEGORY_LAUNCHER)
                component = ComponentName(packageName, className)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED
            }
        } else {
            packageManager.getLaunchIntentForPackage(packageName)?.apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED
            }
        }

        if (launchIntent == null) return false
        startActivity(launchIntent)
        return true
    }

    private fun openAppInfo(packageName: String) {
        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
            data = Uri.fromParts("package", packageName, null)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(intent)
    }

    private fun uninstallApp(packageName: String) {
        val intent = Intent(Intent.ACTION_DELETE).apply {
            data = Uri.fromParts("package", packageName, null)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(intent)
    }

    private fun isDefaultLauncher(): Boolean {
        val homeIntent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
        }
        val resolveInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            packageManager.resolveActivity(
                homeIntent,
                PackageManager.ResolveInfoFlags.of(PackageManager.MATCH_DEFAULT_ONLY.toLong()),
            )
        } else {
            @Suppress("DEPRECATION")
            packageManager.resolveActivity(homeIntent, PackageManager.MATCH_DEFAULT_ONLY)
        }
        return resolveInfo?.activityInfo?.packageName == packageName
    }

    private fun requestDefaultLauncher() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val roleManager = getSystemService(RoleManager::class.java)
            if (roleManager != null &&
                roleManager.isRoleAvailable(RoleManager.ROLE_HOME) &&
                !roleManager.isRoleHeld(RoleManager.ROLE_HOME)
            ) {
                @Suppress("DEPRECATION")
                startActivityForResult(
                    roleManager.createRequestRoleIntent(RoleManager.ROLE_HOME),
                    REQUEST_CODE_ROLE_HOME,
                )
                return
            }
        }
        val intent = Intent(Settings.ACTION_HOME_SETTINGS).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(intent)
    }

    private fun getBatteryLevel(): Int {
        val batteryManager = getSystemService(Context.BATTERY_SERVICE) as? BatteryManager
        val capacity = batteryManager?.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
        return if (capacity != null && capacity in 0..100) capacity else -1
    }

    private fun registerPackageReceiver() {
        if (packageReceiver != null) return

        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_PACKAGE_ADDED)
            addAction(Intent.ACTION_PACKAGE_REMOVED)
            addAction(Intent.ACTION_PACKAGE_CHANGED)
            addAction(Intent.ACTION_PACKAGE_REPLACED)
            addDataScheme("package")
        }

        val receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                val pkg = intent?.data?.schemeSpecificPart ?: return
                val isReplacing = intent.getBooleanExtra(Intent.EXTRA_REPLACING, false)
                val eventType = when (intent.action) {
                    Intent.ACTION_PACKAGE_ADDED -> if (isReplacing) EVENT_CHANGED else EVENT_ADDED
                    Intent.ACTION_PACKAGE_REMOVED -> if (isReplacing) return else EVENT_REMOVED
                    Intent.ACTION_PACKAGE_CHANGED,
                    Intent.ACTION_PACKAGE_REPLACED -> EVENT_CHANGED
                    else -> return
                }
                eventSink?.success(
                    mapOf(
                        KEY_TYPE to eventType,
                        ARG_PACKAGE_NAME to pkg,
                    ),
                )
            }
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(receiver, filter, Context.RECEIVER_EXPORTED)
        } else {
            registerReceiver(receiver, filter)
        }
        packageReceiver = receiver
    }

    private fun unregisterPackageReceiver() {
        packageReceiver?.let { receiver ->
            try {
                unregisterReceiver(receiver)
            } catch (_: IllegalArgumentException) {
                // Already unregistered.
            }
        }
        packageReceiver = null
    }
}
