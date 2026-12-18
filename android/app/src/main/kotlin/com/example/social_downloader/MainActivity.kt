package com.example.social_downloader

import io.flutter.embedding.android.FlutterActivity
import android.media.MediaScannerConnection
import android.webkit.MimeTypeMap
import com.chaquo.python.Python
import com.chaquo.python.android.AndroidPlatform
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread
import com.chaquo.python.PyObject
import org.json.JSONObject
import org.json.JSONTokener
import android.system.Os
import java.io.File

class MainActivity : FlutterActivity() {
    private val CHANNEL = "downloader_bridge"

    private fun scanMedia(path: String, callback: (Boolean) -> Unit) {
        val file = File(path)

        if (!file.exists() || !file.isFile) {
            callback(false)
            return
        }

        val mimeType = when (file.extension.lowercase()) {
            "mp4" -> "video/mp4"
            "mp3" -> "audio/mpeg"
            else -> MimeTypeMap.getSingleton()
                .getMimeTypeFromExtension(file.extension.lowercase())
        }

        MediaScannerConnection.scanFile(
            applicationContext,
            arrayOf(file.absolutePath),
            arrayOf(mimeType)
        ) { _, uri ->
            runOnUiThread {
                callback(uri != null)
            }
        }
    }

    private fun convert(value: Any?): Any? = when (value) {
        is JSONObject -> value.keys().asSequence().associateWith { convert(value.get(it)) }
        JSONObject.NULL -> null
        else -> value
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        if (!Python.isStarted()) {
            Python.start(AndroidPlatform(this))
        }

        val py = Python.getInstance()
        val downloader = py.getModule("downloader")

        val ffmpegDir = filesDir.absolutePath + "/ffmpeg"
        File(ffmpegDir).mkdirs()
        val link = File(ffmpegDir, "ffmpeg")
        link.delete()
        val target = File(applicationInfo.nativeLibraryDir, "libffmpeg.so")
        if (target.exists()) Os.symlink(target.absolutePath, link.absolutePath)
        downloader.callAttr("configure", ffmpegDir)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "scanMedia") {
                    val path = call.argument<String>("path")

                    if (path.isNullOrBlank()) {
                        result.error("INVALID_PATH", "File path is empty", null)
                    } else {
                        scanMedia(path) { success ->
                            result.success(success)
                        }
                    }
                }else {
                    thread {
                        try {
                            val output: Any? = when (call.method) {
                                "getContentInfo" -> {
                                    val url = call.argument<String>("url")!!
                                    val folder = call.argument<String>("folder")!!
                                    downloader.callAttr("get_content_info", url, folder)
                                }
                                "downloadVideo" -> {
                                    val res = call.argument<Int>("resolution")!!
                                    downloader.callAttr("download_video", res)
                                }
                                "downloadAudio" -> downloader.callAttr("download_audio")
                                "getProgress" -> downloader.callAttr("get_progress")
                                else -> null
                            }
                            val text = py.getModule("json").callAttr("dumps", output).toString()
                            val safe = convert(JSONTokener(text).nextValue())
                            runOnUiThread { result.success(safe) }
                        } catch (e: Exception) {
                            runOnUiThread { result.error("PY_ERROR", e.message, null) }
                        }
                    }
                }
            }
    }
}