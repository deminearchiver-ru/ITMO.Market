package ru.deminearchiver.itmo_market.toast

import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.Message
import android.widget.Toast

/**
 * Minimal JNI entry point wrapping [android.widget.Toast].
 *
 * Only `@JvmStatic` methods (`show`, `cancel`) are exposed to JNIgen via an
 * explicit allowlist in `tool/jnigen.dart`. All state mutations execute
 * sequentially on Android's main Looper thread.
 */
object ToastPlugin {
    private const val MAX_TRACKED_TOASTS = 5

    private val showToken = Any()
    private val queueLock = Any()
    private val mainHandler by lazy { Handler(Looper.getMainLooper()) }
    private val activeToasts = ArrayDeque<Toast>()

    @JvmStatic
    fun show(context: Context, message: String, isLong: Boolean) {
        val appContext = context.applicationContext ?: context
        val duration = if (isLong) Toast.LENGTH_LONG else Toast.LENGTH_SHORT
        val msg = Message.obtain(mainHandler) {
            showOnMainThread(appContext, message, duration)
        }.apply {
            obj = showToken
        }
        synchronized(queueLock) {
            mainHandler.sendMessage(msg)
        }
    }

    @JvmStatic
    fun cancel() {
        synchronized(queueLock) {
            mainHandler.removeCallbacksAndMessages(showToken)
            mainHandler.post { cancelOnMainThread() }
        }
    }

    private fun showOnMainThread(context: Context, message: String, duration: Int) {
        val toast = Toast.makeText(context, message, duration)
        trackToast(toast)
        toast.show()
    }

    private fun cancelOnMainThread() {
        val snapshot = activeToasts.toList()
        activeToasts.clear()
        for (toast in snapshot) {
            toast.cancel()
        }
    }

    private fun trackToast(toast: Toast) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Api30Impl.registerCleanupCallback(toast) {
                activeToasts.remove(toast)
            }
        }
        while (activeToasts.size >= MAX_TRACKED_TOASTS) {
            activeToasts.removeFirst()
        }
        activeToasts.addLast(toast)
    }

    private object Api30Impl {
        @Suppress("NewApi")
        fun registerCleanupCallback(toast: Toast, onHidden: () -> Unit) {
            toast.addCallback(
                object : Toast.Callback() {
                    override fun onToastHidden() {
                        onHidden()
                    }
                },
            )
        }
    }
}
