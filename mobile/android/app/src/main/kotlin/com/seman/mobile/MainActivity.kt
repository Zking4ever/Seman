package com.seman.mobile

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import android.telephony.SmsManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val SMS_CHANNEL = "com.seman.mobile/sms"
        private const val SMS_PERMISSION_REQUEST_CODE = 4091
    }

    private var pendingPermissionResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SMS_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasSmsPermission" -> {
                        result.success(hasSendSmsPermission())
                    }

                    "requestSmsPermission" -> {
                        if (hasSendSmsPermission()) {
                            result.success(true)
                        } else {
                            pendingPermissionResult = result
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.SEND_SMS),
                                SMS_PERMISSION_REQUEST_CODE
                            )
                        }
                    }

                    "sendDirectSms" -> {
                        if (!hasSendSmsPermission()) {
                            result.error(
                                "PERMISSION_DENIED",
                                "SEND_SMS permission is required",
                                null
                            )
                            return@setMethodCallHandler
                        }

                        val phones = call.argument<List<String>>("phones") ?: emptyList()
                        val message = call.argument<String>("message") ?: ""
                        if (phones.isEmpty() || message.isBlank()) {
                            result.error(
                                "INVALID_ARGS",
                                "phones and message are required",
                                null
                            )
                            return@setMethodCallHandler
                        }

                        try {
                            val smsManager: SmsManager =
                                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                                    getSystemService(SmsManager::class.java)
                                } else {
                                    @Suppress("DEPRECATION")
                                    SmsManager.getDefault()
                                }

                            var sentCount = 0
                            for (phone in phones) {
                                val parts = smsManager.divideMessage(message)
                                if (parts.size > 1) {
                                    smsManager.sendMultipartTextMessage(
                                        phone,
                                        null,
                                        parts,
                                        null,
                                        null
                                    )
                                } else {
                                    smsManager.sendTextMessage(
                                        phone,
                                        null,
                                        message,
                                        null,
                                        null
                                    )
                                }
                                sentCount++
                            }

                            result.success(mapOf("sentCount" to sentCount))
                        } catch (e: Exception) {
                            result.error("SMS_FAILED", e.localizedMessage, null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun hasSendSmsPermission(): Boolean {
        return ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.SEND_SMS
        ) == PackageManager.PERMISSION_GRANTED
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == SMS_PERMISSION_REQUEST_CODE) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingPermissionResult?.success(granted)
            pendingPermissionResult = null
        }
    }
}
