package com.spirits.five

import android.app.PendingIntent
import android.content.Intent
import android.content.IntentFilter
import android.nfc.NdefMessage
import android.nfc.NfcAdapter
import android.nfc.Tag
import android.nfc.tech.IsoDep
import android.nfc.tech.MifareClassic
import android.nfc.tech.MifareUltralight
import android.nfc.tech.Ndef
import android.nfc.tech.NdefFormatable
import android.nfc.tech.NfcA
import android.nfc.tech.NfcB
import android.nfc.tech.NfcF
import android.nfc.tech.NfcV
import android.os.Build
import android.os.Bundle
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {

    private var nfcAdapter: NfcAdapter? = null
    private var methodChannel: MethodChannel? = null
    private var pendingNfcTag: HashMap<String, Any?>? = null
    private var isFlutterReady = false

    companion object {
        private const val TAG = "NfcMainActivity"
        private const val CHANNEL = "com.spirits.five/nfc"
        private const val FSIN_MIME_TYPE = "application/x-fsin"
        // Magic "FSIN" in ASCII: 0x46, 0x53, 0x49, 0x4E
        private val FSIN_MAGIC = byteArrayOf(0x46, 0x53, 0x49, 0x4E)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        nfcAdapter = NfcAdapter.getDefaultAdapter(this)
        handleNfcIntent(intent, isLaunch = true)
    }

    override fun onResume() {
        super.onResume()
        enableForegroundDispatch()
    }

    override fun onPause() {
        super.onPause()
        disableForegroundDispatch()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleNfcIntent(intent, isLaunch = false)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel = channel

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getInitialNfcTag" -> {
                    isFlutterReady = true
                    val data = pendingNfcTag
                    pendingNfcTag = null
                    result.success(data)
                }
                "setFlutterReady" -> {
                    isFlutterReady = true
                    val data = pendingNfcTag
                    if (data != null) {
                        pendingNfcTag = null
                        channel.invokeMethod("onNfcScanned", data)
                    }
                    result.success(true)
                }
                "enableForegroundDispatch" -> {
                    enableForegroundDispatch()
                    result.success(true)
                }
                "disableForegroundDispatch" -> {
                    disableForegroundDispatch()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    /**
     * Keep Android from displaying the default system NFC Manager or Tag Viewer
     * by routing all foreground NFC events directly to this activity.
     */
    private fun enableForegroundDispatch() {
        val adapter = nfcAdapter ?: return
        if (!adapter.isEnabled) return

        val intent = Intent(this, javaClass).apply {
            addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP)
        }
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            PendingIntent.FLAG_MUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val pendingIntent = PendingIntent.getActivity(this, 0, intent, flags)

        val ndefFilter = IntentFilter(NfcAdapter.ACTION_NDEF_DISCOVERED).apply {
            try {
                addDataType(FSIN_MIME_TYPE)
            } catch (e: IntentFilter.MalformedMimeTypeException) {
                Log.e(TAG, "MalformedMimeTypeException", e)
            }
        }
        val techFilter = IntentFilter(NfcAdapter.ACTION_TECH_DISCOVERED)
        val tagFilter = IntentFilter(NfcAdapter.ACTION_TAG_DISCOVERED)
        val filters = arrayOf(ndefFilter, techFilter, tagFilter)

        val techLists = arrayOf(
            arrayOf(Ndef::class.java.name),
            arrayOf(NfcA::class.java.name),
            arrayOf(MifareUltralight::class.java.name),
            arrayOf(NdefFormatable::class.java.name),
            arrayOf(IsoDep::class.java.name),
            arrayOf(MifareClassic::class.java.name),
            arrayOf(NfcB::class.java.name),
            arrayOf(NfcF::class.java.name),
            arrayOf(NfcV::class.java.name)
        )

        try {
            adapter.enableForegroundDispatch(this, pendingIntent, filters, techLists)
        } catch (e: Exception) {
            Log.e(TAG, "Failed to enable foreground dispatch", e)
        }
    }

    private fun disableForegroundDispatch() {
        try {
            nfcAdapter?.disableForegroundDispatch(this)
        } catch (e: Exception) {
            Log.e(TAG, "Failed to disable foreground dispatch", e)
        }
    }

    private fun handleNfcIntent(intent: Intent?, isLaunch: Boolean) {
        if (intent == null) return
        val action = intent.action ?: return
        if (action != NfcAdapter.ACTION_NDEF_DISCOVERED &&
            action != NfcAdapter.ACTION_TECH_DISCOVERED &&
            action != NfcAdapter.ACTION_TAG_DISCOVERED
        ) {
            return
        }

        thread {
            val data = extractTagData(intent) ?: return@thread
            runOnUiThread {
                if (isFlutterReady && methodChannel != null) {
                    methodChannel?.invokeMethod("onNfcScanned", data)
                } else {
                    pendingNfcTag = data
                }
            }
        }
    }

    private fun extractTagData(intent: Intent): HashMap<String, Any?>? {
        val tag: Tag? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(NfcAdapter.EXTRA_TAG, Tag::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra(NfcAdapter.EXTRA_TAG)
        }

        val tagIdBytes = intent.getByteArrayExtra(NfcAdapter.EXTRA_ID) ?: tag?.id
        val tagIdHex = tagIdBytes?.joinToString("") { "%02X".format(it) } ?: ""

        var payloadBytes: ByteArray? = null

        // 1. First attempt: check EXTRA_NDEF_MESSAGES
        val rawNdef = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableArrayExtra(NfcAdapter.EXTRA_NDEF_MESSAGES, NdefMessage::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableArrayExtra(NfcAdapter.EXTRA_NDEF_MESSAGES)
        }

        if (rawNdef != null && rawNdef.isNotEmpty()) {
            val message = rawNdef[0] as? NdefMessage
            payloadBytes = extractFsinPayload(message)
        }

        // 2. Second attempt: read directly from Tag if not populated in intent extras
        if (payloadBytes == null && tag != null) {
            val ndef = Ndef.get(tag)
            if (ndef != null) {
                try {
                    ndef.connect()
                    val message = ndef.ndefMessage
                    ndef.close()
                    payloadBytes = extractFsinPayload(message)
                } catch (e: Exception) {
                    Log.e(TAG, "Error connecting to NDEF tag", e)
                }
            }
        }

        val result = HashMap<String, Any?>()
        result["tagId"] = tagIdHex
        result["action"] = intent.action
        if (payloadBytes != null) {
            result["payload"] = payloadBytes
        }
        return result
    }

    private fun extractFsinPayload(message: NdefMessage?): ByteArray? {
        if (message == null) return null
        val records = message.records ?: return null

        // Look for a record whose payload starts with "FSIN"
        for (record in records) {
            val payload = record.payload ?: continue
            if (payload.size >= 4 &&
                payload[0] == FSIN_MAGIC[0] &&
                payload[1] == FSIN_MAGIC[1] &&
                payload[2] == FSIN_MAGIC[2] &&
                payload[3] == FSIN_MAGIC[3]
            ) {
                return payload
            }
        }

        // If none has FSIN magic, fallback to the first record with payload
        for (record in records) {
            val payload = record.payload
            if (payload != null && payload.isNotEmpty()) {
                return payload
            }
        }
        return null
    }
}
