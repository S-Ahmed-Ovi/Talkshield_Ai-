package com.example.talkshield  // replace with your package name

import android.app.Activity
import android.app.role.RoleManager
import android.content.Intent
import android.os.Build
import android.os.Bundle
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.example.talkshield.sms.SmsService

private const val CHANNEL = "talkshield/default_sms"
private const val REQUEST_ROLE_SMS = 1234

class MainActivity: FlutterActivity() {
	override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
		super.configureFlutterEngine(flutterEngine)

		// Setup SMS event channel using the provided FlutterEngine
		SmsService.setupChannel(flutterEngine)

		MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
			when (call.method) {
				"requestDefaultSmsRole" -> {
					requestSmsRole()
					result.success(true)

				}
				"getAllSms" -> {
					try {
						val smsList = getAllSmsFromProvider()
						result.success(smsList)
					} catch (e: Exception) {
						result.error("sms_error", e.message, null)
					}
				}
                "insertSms" -> {
                    try {
                        val args = call.arguments as? Map<*, *>
                        val address = args?.get("address") as? String
                        val body = args?.get("body") as? String
                        val date = (args?.get("date") as? Number)?.toLong() ?: System.currentTimeMillis()
                        val id = insertSmsToProvider(address, body, date)
                        result.success(id)
                    } catch (e: Exception) {
                        result.error("insert_error", e.message, null)
                    }
                }
				else -> result.notImplemented()
			}
		}
	}


	private fun getAllSmsFromProvider(): List<Map<String, Any?>> {
		val list = ArrayList<Map<String, Any?>>()
		val uri = android.net.Uri.parse("content://sms/inbox")
		val projection = arrayOf("_id", "address", "body", "date")
		val cursor = contentResolver.query(uri, projection, null, null, "date DESC")
		cursor?.use { c ->
			val idIdx = c.getColumnIndex("_id")
			val addrIdx = c.getColumnIndex("address")
			val bodyIdx = c.getColumnIndex("body")
			val dateIdx = c.getColumnIndex("date")
			while (c.moveToNext()) {
				val map = HashMap<String, Any?>()
				map["sms_id"] = if (idIdx >= 0) c.getLong(idIdx) else null
				map["address"] = if (addrIdx >= 0) c.getString(addrIdx) else null
				map["body"] = if (bodyIdx >= 0) c.getString(bodyIdx) else null
				map["date"] = if (dateIdx >= 0) c.getLong(dateIdx) else null
				list.add(map)
			}
		}
		return list
	}

	private fun insertSmsToProvider(address: String?, body: String?, date: Long): Long? {
		// Only allow insertion if this app is the default SMS app (Android Q+ uses RoleManager)
		if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.Q) {
			val roleManager = getSystemService(RoleManager::class.java)
			if (roleManager == null || !roleManager.isRoleHeld(RoleManager.ROLE_SMS)) {
				throw Exception("App is not the default SMS app")
			}
		}

		val values = android.content.ContentValues().apply {
			put("address", address)
			put("body", body)
			put("date", date)
			put("read", 0)
			put("type", 1) // 1 = inbox
		}

		val uri = android.net.Uri.parse("content://sms/inbox")
		val resUri = contentResolver.insert(uri, values)
		return resUri?.lastPathSegment?.toLongOrNull()
	}

	private fun requestSmsRole() {
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
			val roleManager = getSystemService(RoleManager::class.java)
			if (roleManager != null && !roleManager.isRoleHeld(RoleManager.ROLE_SMS)) {
				val intent = roleManager.createRequestRoleIntent(RoleManager.ROLE_SMS)
				startActivityForResult(intent, REQUEST_ROLE_SMS)
			}
		} else {
			val pkg = applicationContext.packageName
			val intent = Intent("android.provider.Telephony.ACTION_CHANGE_DEFAULT")
			intent.putExtra("package", pkg)
			startActivityForResult(intent, REQUEST_ROLE_SMS)
		}
	}

	override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
		super.onActivityResult(requestCode, resultCode, data)
		// You can handle the result here if needed.
		if (requestCode == REQUEST_ROLE_SMS) {
			// no-op: Flutter side can check default status if needed
		}
	}
}
