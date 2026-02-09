package com.example.talkshield.sms

import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

class SmsService {
    companion object {
        const val SMS_CHANNEL = "talkshield/sms_stream"

        // Accept a FlutterEngine instance (provided by the Activity) to avoid
        // accessing protected members from outside the Activity subclass.
        fun setupChannel(engine: FlutterEngine) {
            EventChannel(engine.dartExecutor.binaryMessenger, SMS_CHANNEL)
                .setStreamHandler(object : EventChannel.StreamHandler {

                    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                        SmsReceiver.events = events
                    }

                    override fun onCancel(arguments: Any?) {
                        SmsReceiver.events = null
                    }
                })
        }
    }
}
