package ee.funo.competitor;

import android.Manifest;
import android.app.Activity;
import android.content.ContentResolver;
import android.content.ContentValues;
import android.media.MediaScannerConnection;
import android.net.Uri;
import android.os.Build;
import android.os.Environment;
import android.provider.MediaStore;
import android.util.Base64;
import android.view.Window;
import android.view.WindowManager;

import androidx.annotation.RequiresApi;

import com.getcapacitor.JSObject;
import com.getcapacitor.PermissionState;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;
import com.getcapacitor.annotation.Permission;
import com.getcapacitor.annotation.PermissionCallback;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.OutputStream;

@CapacitorPlugin(
    name = "FunoApp",
    permissions = @Permission(alias = "legacyDownloads", strings = Manifest.permission.WRITE_EXTERNAL_STORAGE)
)
public class FunoAppPlugin extends Plugin {
    private static final String GPX_MIME_TYPE = "application/gpx+xml";
    private static final String LEGACY_DOWNLOADS_PERMISSION = "legacyDownloads";

    @PluginMethod
    public void saveGpx(PluginCall call) {
        String fileName = call.getString("fileName");
        String data = call.getString("data");
        if (fileName == null || !fileName.endsWith(".gpx") || fileName.contains("/") ||
            fileName.contains("\\") || data == null || data.isEmpty()) {
            call.reject("Missing or invalid GPX file.");
            return;
        }

        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
            getPermissionState(LEGACY_DOWNLOADS_PERMISSION) != PermissionState.GRANTED) {
            requestPermissionForAlias(LEGACY_DOWNLOADS_PERMISSION, call, "onLegacyDownloadsPermission");
            return;
        }
        writeGpx(call);
    }

    @PermissionCallback
    private void onLegacyDownloadsPermission(PluginCall call) {
        if (getPermissionState(LEGACY_DOWNLOADS_PERMISSION) != PermissionState.GRANTED) {
            call.reject("Storage permission is required to save GPX.");
            return;
        }
        getBridge().execute(() -> writeGpx(call));
    }

    private void writeGpx(PluginCall call) {
        try {
            String fileName = call.getString("fileName");
            byte[] content = Base64.decode(call.getString("data"), Base64.DEFAULT);
            if (content.length == 0) throw new IOException("GPX is empty.");
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                writeToDownloads(fileName, content);
            } else {
                writeToLegacyDownloads(fileName, content);
            }
            call.resolve();
        } catch (IOException | RuntimeException error) {
            call.reject("Unable to save GPX file.", error);
        }
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    private void writeToDownloads(String fileName, byte[] content) throws IOException {
        ContentResolver resolver = getContext().getContentResolver();
        ContentValues values = new ContentValues();
        values.put(MediaStore.Downloads.DISPLAY_NAME, fileName);
        values.put(MediaStore.Downloads.MIME_TYPE, GPX_MIME_TYPE);
        values.put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS);
        values.put(MediaStore.Downloads.IS_PENDING, 1);

        Uri destination = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values);
        if (destination == null) throw new IOException("Unable to create GPX download.");

        try {
            try (OutputStream output = resolver.openOutputStream(destination, "w")) {
                if (output == null) throw new IOException("Unable to open GPX download.");
                output.write(content);
            }
            values.clear();
            values.put(MediaStore.Downloads.IS_PENDING, 0);
            if (resolver.update(destination, values, null, null) != 1) {
                throw new IOException("Unable to publish GPX download.");
            }
        } catch (IOException | RuntimeException error) {
            try {
                resolver.delete(destination, null, null);
            } catch (RuntimeException cleanupError) {
                error.addSuppressed(cleanupError);
            }
            throw error;
        }
    }

    private void writeToLegacyDownloads(String fileName, byte[] content) throws IOException {
        File directory = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS);
        if (!directory.isDirectory() && !directory.mkdirs() && !directory.isDirectory()) {
            throw new IOException("Unable to create Downloads directory.");
        }

        File temporary = File.createTempFile(".funo-gpx-", ".tmp", directory);
        File destination = new File(directory, fileName);
        try {
            try (OutputStream output = new FileOutputStream(temporary)) {
                output.write(content);
            }
            String baseName = fileName.substring(0, fileName.length() - ".gpx".length());
            for (int copy = 1; destination.exists(); copy++) {
                destination = new File(directory, baseName + " (" + copy + ").gpx");
            }
            if (!temporary.renameTo(destination)) throw new IOException("Unable to publish GPX download.");
        } finally {
            temporary.delete();
        }
        MediaScannerConnection.scanFile(
            getContext(), new String[] { destination.getAbsolutePath() }, new String[] { GPX_MIME_TYPE }, null
        );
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
