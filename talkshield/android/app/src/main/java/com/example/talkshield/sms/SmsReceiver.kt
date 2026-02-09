package com.example.talkshield.sms

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import io.flutter.plugin.common.EventChannel

class SmsReceiver : BroadcastReceiver() {

    companion object {
        var events: EventChannel.EventSink? = null
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (Telephony.Sms.Intents.SMS_RECEIVED_ACTION == intent.action) {
            for (sms in Telephony.Sms.Intents.getMessagesFromIntent(intent)) {
                val message = mapOf(
                    "address" to sms.originatingAddress,
                    "body" to sms.messageBody
                )
                events?.success(message)
            }
        }
    }
}
