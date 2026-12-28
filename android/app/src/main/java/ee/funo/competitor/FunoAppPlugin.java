package ee.funo.competitor;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.util.Base64;
import android.view.Window;
import android.view.WindowManager;

import androidx.activity.result.ActivityResult;

import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.ActivityCallback;
import com.getcapacitor.annotation.CapacitorPlugin;

import java.io.IOException;
import java.io.OutputStream;

@CapacitorPlugin(name = "FunoApp")
public class FunoAppPlugin extends Plugin {
    @PluginMethod
    public void saveGpx(PluginCall call) {
        String fileName = call.getString("fileName");
        String data = call.getString("data");
        if (fileName == null || !fileName.endsWith(".gpx") || data == null || data.isEmpty()) {
            call.reject("Missing GPX file.");
            return;
        }

        Intent intent = new Intent(Intent.ACTION_CREATE_DOCUMENT);
        intent.addCategory(Intent.CATEGORY_OPENABLE);
        intent.setType("application/gpx+xml");
        intent.putExtra(Intent.EXTRA_TITLE, fileName);
        try {
            startActivityForResult(call, intent, "onGpxDestination");
        } catch (RuntimeException error) {
            call.reject("Unable to open the document picker.", error);
        }
    }

    @ActivityCallback
    private void onGpxDestination(PluginCall call, ActivityResult result) {
        if (call == null) return;
        if (result.getResultCode() == Activity.RESULT_CANCELED) {
            call.resolve();
            return;
        }
        Intent resultIntent = result.getData();
        Uri destination = resultIntent == null ? null : resultIntent.getData();
        if (result.getResultCode() != Activity.RESULT_OK || destination == null) {
            call.reject("Missing GPX destination.");
            return;
        }

        getBridge().execute(() -> {
            try (OutputStream output = getContext().getContentResolver().openOutputStream(destination, "w")) {
                if (output == null) throw new IOException("Unable to open GPX destination.");
                output.write(Base64.decode(call.getString("data"), Base64.DEFAULT));
            } catch (IOException | RuntimeException error) {
                call.reject("Unable to save GPX file.", error);
                return;
            }
            call.resolve();
        });
    }

    @PluginMethod
    public void setMapKeepAwake(PluginCall call) {
        final boolean enabled = call.getBoolean("enabled", false);
        final Activity activity = getActivity();
        if (activity == null) {
            call.reject("Activity is not available.");
            return;
        }

        activity.runOnUiThread(() -> {
            Window window = activity.getWindow();
            if (window == null) {
                call.reject("Window is not available.");
                return;
            }

            if (enabled) {
                window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
            } else {
                window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
            }

            JSObject result = new JSObject();
            result.put("enabled", enabled);
            call.resolve(result);
        });
    }
}
