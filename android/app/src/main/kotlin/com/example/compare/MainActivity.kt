

package com.example.compare

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "notes_storage")
            .setMethodCallHandler { call, result ->
                val preferences = getSharedPreferences("notes", MODE_PRIVATE)
                when (call.method) {
                    "load" -> result.success(preferences.getString("items", null))
                    "save" -> {
                        val json = call.arguments as? String
                        if (json == null) {
                            result.error("invalid_data", "Expected serialized notes", null)
                        } else {
                            preferences.edit().putString("items", json).apply()
                            result.success(null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
