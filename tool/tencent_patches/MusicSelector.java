package com.yunxiao.tavmagic.flutterkit.tavmgic_cut_flutter.impl.music;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.database.Cursor;
import android.media.MediaMetadataRetriever;
import android.net.Uri;
import android.provider.OpenableColumns;
import android.util.Log;
import android.widget.Toast;

import androidx.activity.result.ActivityResult;
import androidx.activity.result.ActivityResultCallback;
import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.fragment.app.FragmentActivity;

import com.yunxiao.tavmagic.uikit.data.resource.TAVBgmResource;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * SetRise patch: replaces Tencent's built-in music list with the Android
 * system audio picker, so users can add music from their phone.
 *
 * The picked file is copied into app storage (the editor needs a real file
 * path, not a content:// Uri) and returned through the same callback as the
 * original MusicSelector, so the editor and the recorder both use it.
 */
public class MusicSelector {

    private static final String TAG = "MusicSelector";
    private static final ExecutorService IO = Executors.newSingleThreadExecutor();

    private final FragmentActivity mActivity;
    private Callback mCallback;
    private final ActivityResultLauncher<Intent> mLauncher;
    private int mRequestCode = -1;

    public interface Callback {
        void onSelectMusicResult(int requestCode, TAVBgmResource resource);
    }

    public MusicSelector(FragmentActivity activity) {
        this.mActivity = activity;
        mLauncher = activity.registerForActivityResult(new ActivityResultContracts.StartActivityForResult()
                , new ActivityResultCallback<ActivityResult>() {
                    @Override
                    public void onActivityResult(ActivityResult result) {
                        if (result.getResultCode() != Activity.RESULT_OK) {
                            return;
                        }
                        Intent data = result.getData();
                        Uri uri = data == null ? null : data.getData();
                        if (uri == null) {
                            return;
                        }
                        onPicked(uri);
                    }
                });
    }

    public void registerCallback(Callback callback) {
        mCallback = callback;
    }

    public void launch(int requestCode) {
        mRequestCode = requestCode;
        Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
        intent.addCategory(Intent.CATEGORY_OPENABLE);
        intent.setType("audio/*");
        mLauncher.launch(intent);
    }

    private void onPicked(final Uri uri) {
        final Context app = mActivity.getApplicationContext();
        final int requestCode = mRequestCode;
        IO.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    final TAVBgmResource resource = copyAndBuild(app, uri);
                    mActivity.runOnUiThread(new Runnable() {
                        @Override
                        public void run() {
                            if (mCallback != null) {
                                mCallback.onSelectMusicResult(requestCode, resource);
                            }
                        }
                    });
                } catch (final Exception e) {
                    Log.e(TAG, "Could not use the selected audio", e);
                    mActivity.runOnUiThread(new Runnable() {
                        @Override
                        public void run() {
                            Toast.makeText(mActivity, "Could not use this audio file", Toast.LENGTH_SHORT).show();
                        }
                    });
                }
            }
        });
    }

    private static TAVBgmResource copyAndBuild(Context ctx, Uri uri) throws IOException {
        String displayName = queryDisplayName(ctx, uri);
        String ext = ".mp3";
        int dot = displayName.lastIndexOf('.');
        if (dot > 0 && dot < displayName.length() - 1) {
            String e = displayName.substring(dot).replaceAll("[^A-Za-z0-9.]", "");
            if (e.length() > 1 && e.length() <= 8) {
                ext = e;
            }
        }
        String title = dot > 0 ? displayName.substring(0, dot) : displayName;

        File dir = new File(ctx.getFilesDir(), "picked_music");
        if (!dir.exists() && !dir.mkdirs()) {
            throw new IOException("Cannot create " + dir);
        }
        File out = new File(dir, System.currentTimeMillis() + ext);

        InputStream in = ctx.getContentResolver().openInputStream(uri);
        if (in == null) {
            throw new IOException("Cannot open " + uri);
        }
        try {
            OutputStream os = new FileOutputStream(out);
            try {
                byte[] buf = new byte[64 * 1024];
                int n;
                while ((n = in.read(buf)) > 0) {
                    os.write(buf, 0, n);
                }
            } finally {
                os.close();
            }
        } finally {
            in.close();
        }

        long durationUs = 0;
        String author = "";
        MediaMetadataRetriever retriever = new MediaMetadataRetriever();
        try {
            retriever.setDataSource(out.getAbsolutePath());
            String d = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION);
            if (d != null) {
                durationUs = Long.parseLong(d) * 1000;
            }
            String a = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_ARTIST);
            if (a != null) {
                author = a;
            }
        } catch (Exception e) {
            Log.e(TAG, "Error reading audio metadata", e);
        } finally {
            retriever.release();
        }
        if (durationUs <= 0) {
            //noinspection ResultOfMethodCallIgnored
            out.delete();
            throw new IOException("Unreadable audio file");
        }
        return new TAVBgmResource(out.getAbsolutePath(), title, author, durationUs);
    }

    private static String queryDisplayName(Context ctx, Uri uri) {
        Cursor c = null;
        try {
            c = ctx.getContentResolver().query(uri, new String[]{OpenableColumns.DISPLAY_NAME}, null, null, null);
            if (c != null && c.moveToFirst()) {
                String n = c.getString(0);
                if (n != null && !n.isEmpty()) {
                    return n;
                }
            }
        } catch (Exception ignored) {
            // fall through to the default name
        } finally {
            if (c != null) {
                c.close();
            }
        }
        return "music";
    }
}
