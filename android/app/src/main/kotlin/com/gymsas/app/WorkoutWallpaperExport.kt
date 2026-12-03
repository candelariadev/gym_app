package com.gymsas.app

import android.app.Activity
import android.content.ClipData
import android.content.ContentValues
import android.content.Intent
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

internal class WorkoutWallpaperExport(private val activity: Activity) {
    private data class PendingSave(val png: ByteArray, val result: MethodChannel.Result)

    private var pendingSave: PendingSave? = null

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, "gymsas/workout_wallpaper").setMethodCallHandler { call, result ->
            if (call.method != "share" && call.method != "save") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val png = call.argument<ByteArray>("png")
            if (png == null || png.isEmpty()) {
                result.error("invalid_image", "PNG data is required", null)
                return@setMethodCallHandler
            }
            try {
                val name = "gymzas-entrenamiento-${System.currentTimeMillis()}.png"
                when {
                    call.method == "share" -> {
                        share(png, name)
                        result.success(true)
                    }
                    Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q -> {
                        saveToPictures(png, name)
                        result.success(true)
                    }
                    pendingSave == null -> {
                        pendingSave = PendingSave(png, result)
                        startDocumentPicker(name)
                    }
                    else -> result.error("busy", "An image is already being saved", null)
                }
            } catch (_: Exception) {
                if (pendingSave?.result === result) pendingSave = null
                result.error("export_failed", "Could not export the workout image", null)
            }
        }
    }

    private fun share(png: ByteArray, name: String) {
        val directory = File(activity.cacheDir, "workout-wallpapers")
        directory.mkdirs()
        val cutoff = System.currentTimeMillis() - 24 * 60 * 60 * 1000
        directory.listFiles()?.filter { it.lastModified() < cutoff }?.forEach { it.delete() }
        val file = File(directory, name).apply { writeBytes(png) }
        val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.workout_wallpapers", file)
        val intent = Intent(Intent.ACTION_SEND).apply {
            type = "image/png"
            putExtra(Intent.EXTRA_STREAM, uri)
            clipData = ClipData.newUri(activity.contentResolver, name, uri)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        activity.startActivity(Intent.createChooser(intent, null))
    }

    @android.annotation.TargetApi(Build.VERSION_CODES.Q)
    private fun saveToPictures(png: ByteArray, name: String) {
        val resolver = activity.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, name)
            put(MediaStore.Images.Media.MIME_TYPE, "image/png")
            put(MediaStore.Images.Media.RELATIVE_PATH, "${Environment.DIRECTORY_PICTURES}/Gymzas")
            put(MediaStore.Images.Media.IS_PENDING, 1)
        }
        val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
            ?: error("Unable to create image")
        try {
            resolver.openOutputStream(uri)?.use { it.write(png) } ?: error("Unable to write image")
            values.clear()
            values.put(MediaStore.Images.Media.IS_PENDING, 0)
            check(resolver.update(uri, values, null, null) == 1)
        } catch (error: Exception) {
            runCatching { resolver.delete(uri, null, null) }
            throw error
        }
    }

    @Suppress("DEPRECATION")
    private fun startDocumentPicker(name: String) {
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "image/png"
            putExtra(Intent.EXTRA_TITLE, name)
        }
        activity.startActivityForResult(intent, saveRequest)
    }

    fun handleActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != saveRequest) return
        val pending = pendingSave ?: return
        pendingSave = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pending.result.success(false)
            return
        }
        try {
            activity.contentResolver.openOutputStream(uri)?.use { it.write(pending.png) }
                ?: error("Unable to write image")
            pending.result.success(true)
        } catch (_: Exception) {
            pending.result.error("export_failed", "Could not save the workout image", null)
        }
    }

    private companion object {
        const val saveRequest = 5931
    }
}
