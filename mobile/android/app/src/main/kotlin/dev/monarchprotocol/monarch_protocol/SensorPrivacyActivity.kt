package dev.monarchprotocol.monarch_protocol

import android.app.Activity
import android.os.Bundle
import android.widget.ScrollView
import android.widget.TextView

/** Local readable rationale for the Health Connect permission screen. */
class SensorPrivacyActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        title = "Arise sensor privacy"
        val text = TextView(this).apply {
            setPadding(40, 40, 40, 40)
            textSize = 17f
            text = """
                Arise — optional sensor preview

                The live tools are optional. Camera frames are processed on this device for movement tracking; video and audio are not recorded. Food photos are shown in a temporary session log, with captured temporary files deleted after reading them. Photos and entered measurements are not uploaded or deliberately retained after leaving the session.

                Health Connect access is read-only, requested separately for the record type you select. Arise displays the source, time, and unit of an available record. It does not create health records, poll in the background, or infer missing values. Records may be manually entered or estimated by their source.

                Access can be declined and revoked in Android Settings > Health Connect > App permissions. Clear displayed session data by leaving the live tools. The original offline quest remains available without permissions. This prototype does not diagnose, prescribe treatment, or assess exercise safety.
            """.trimIndent()
        }
        setContentView(ScrollView(this).apply { addView(text) })
    }
}
