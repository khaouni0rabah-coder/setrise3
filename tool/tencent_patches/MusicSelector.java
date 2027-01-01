package com.yunxiao.tavmagic.flutterkit.tavmgic_cut_flutter.impl.music;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.ContentUris;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.database.Cursor;
import android.media.MediaCodec;
import android.media.MediaExtractor;
import android.media.MediaFormat;
import android.media.MediaMetadataRetriever;
import android.media.MediaMuxer;
import android.net.Uri;
import android.os.Build;
import android.provider.MediaStore;
import android.provider.OpenableColumns;
import android.text.Editable;
import android.text.TextWatcher;
import android.util.Log;
import android.view.View;
import android.view.ViewGroup;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ListView;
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
import java.nio.ByteBuffer;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * SetRise patch: replaces Tencent's built-in music list with music from the
 * phone, TikTok style:
 *  - a searchable list of the songs on the phone (MediaStore),
 *  - "Audio from a video" (extracts the audio track of a chosen video),
 *  - "Browse files" (the Android file picker) as a fallback.
 *
 * The chosen audio is copied into app storage (the editor needs a real file
 * path, not a content:// Uri) and returned through the same callback as the
 * original MusicSelector, so the editor and the recorder both use it.
 */
public class MusicSelector {

    private static final String TAG = "MusicSelector";
    private static final ExecutorService IO = Executors.newSingleThreadExecutor();
    private static final int MAX_TRACKS = 1000;

    private static final class Track {
        final long id;
        final String title;
        final String artist;
        final long durationMs;

        Track(long id, String title, String artist, long durationMs) {
            this.id = id;
            this.title = title;
            this.artist = artist;
            this.durationMs = durationMs;
        }

        String label() {
            long s = durationMs / 1000;
            String time = (s / 60) + ":" + (s % 60 < 10 ? "0" : "") + (s % 60);
            String who = (artist == null || artist.isEmpty() || artist.startsWith("<")) ? "" : " - " + artist;
            return title + who + "  (" + time + ")";
        }
    }

    private final FragmentActivity mActivity;
    private Callback mCallback;
    private int mRequestCode = -1;
    private final ActivityResultLauncher<Intent> mAudioLauncher;
    private final ActivityResultLauncher<Intent> mVideoLauncher;
    private final ActivityResultLauncher<String> mPermissionLauncher;

    public interface Callback {
        void onSelectMusicResult(int requestCode, TAVBgmResource resource);
    }

    public MusicSelector(FragmentActivity activity) {
        this.mActivity = activity;
        mAudioLauncher = activity.registerForActivityResult(new ActivityResultContracts.StartActivityForResult()
                , new ActivityResultCallback<ActivityResult>() {
                    @Override
                    public void onActivityResult(ActivityResult result) {
                        handleFileResult(result, false);
                    }
                });
        mVideoLauncher = activity.registerForActivityResult(new ActivityResultContracts.StartActivityForResult()
                , new ActivityResultCallback<ActivityResult>() {
                    @Override
                    public void onActivityResult(ActivityResult result) {
                        handleFileResult(result, true);
                    }
                });
        mPermissionLauncher = activity.registerForActivityResult(new ActivityResultContracts.RequestPermission()
                , new ActivityResultCallback<Boolean>() {
                    @Override
                    public void onActivityResult(Boolean granted) {
                        if (granted != null && granted) {
                            showMusicList();
                        } else {
                            launchFilePicker("audio/*", mAudioLauncher);
                        }
                    }
                });
    }

    public void registerCallback(Callback callback) {
        mCallback = callback;
    }

    public void launch(int requestCode) {
        mRequestCode = requestCode;
        if (hasAudioPermission()) {
            showMusicList();
        } else {
            mPermissionLauncher.launch(audioPermission());
        }
    }

    private static String audioPermission() {
        return Build.VERSION.SDK_INT >= 33
                ? "android.permission.READ_MEDIA_AUDIO"
                : "android.permission.READ_EXTERNAL_STORAGE";
    }

    private boolean hasAudioPermission() {
        if (Build.VERSION.SDK_INT < 23) {
            return true;
        }
        return mActivity.checkSelfPermission(audioPermission()) == PackageManager.PERMISSION_GRANTED;
    }

    private void launchFilePicker(String mimeType, ActivityResultLauncher<Intent> launcher) {
        Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
        intent.addCategory(Intent.CATEGORY_OPENABLE);
        intent.setType(mimeType);
        launcher.launch(intent);
    }

    private void handleFileResult(ActivityResult result, boolean fromVideo) {
        if (result.getResultCode() != Activity.RESULT_OK) {
            return;
        }
        Intent data = result.getData();
        Uri uri = data == null ? null : data.getData();
        if (uri != null) {
            process(uri, fromVideo);
        }
    }

    // ---------------------------------------------------------------- list

    private void showMusicList() {
        IO.execute(new Runnable() {
            @Override
            public void run() {
                final List<Track> tracks = queryTracks();
                mActivity.runOnUiThread(new Runnable() {
                    @Override
                    public void run() {
                        showDialog(tracks);
                    }
                });
            }
        });
    }

    private List<Track> queryTracks() {
        List<Track> list = new ArrayList<Track>();
        Cursor c = null;
        try {
            String[] projection = new String[]{
                    MediaStore.Audio.Media._ID,
                    MediaStore.Audio.Media.TITLE,
                    MediaStore.Audio.Media.ARTIST,
                    MediaStore.Audio.Media.DURATION};
            c = mActivity.getContentResolver().query(
                    MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, projection,
                    MediaStore.Audio.Media.DURATION + " > 5000", null,
                    MediaStore.Audio.Media.DATE_ADDED + " DESC");
            while (c != null && c.moveToNext() && list.size() < MAX_TRACKS) {
                String title = c.getString(1);
                list.add(new Track(c.getLong(0), title == null ? "Unknown" : title, c.getString(2), c.getLong(3)));
            }
        } catch (Exception e) {
            Log.e(TAG, "Could not read the music library", e);
        } finally {
            if (c != null) {
                c.close();
            }
        }
        return list;
    }

    private int dp(int v) {
        return (int) (v * mActivity.getResources().getDisplayMetrics().density + 0.5f);
    }

    private static List<String> labels(List<Track> tracks) {
        List<String> out = new ArrayList<String>();
        for (Track t : tracks) {
            out.add(t.label());
        }
        return out;
    }

    private void showDialog(final List<Track> all) {
        LinearLayout root = new LinearLayout(mActivity);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(dp(16), dp(8), dp(16), 0);

        final EditText search = new EditText(mActivity);
        search.setHint("Search");
        search.setSingleLine(true);
        root.addView(search, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT));

        LinearLayout actions = new LinearLayout(mActivity);
        actions.setOrientation(LinearLayout.HORIZONTAL);
        Button fromVideo = new Button(mActivity);
        fromVideo.setText("Audio from a video");
        Button browse = new Button(mActivity);
        browse.setText("Browse files");
        actions.addView(fromVideo, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        actions.addView(browse, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        root.addView(actions, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT));

        final List<Track> shown = new ArrayList<Track>(all);
        final ArrayAdapter<String> adapter = new ArrayAdapter<String>(mActivity,
                android.R.layout.simple_list_item_1, labels(shown));
        ListView listView = new ListView(mActivity);
        listView.setAdapter(adapter);
        root.addView(listView, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(360)));

        AlertDialog.Builder builder = new AlertDialog.Builder(mActivity);
        builder.setTitle(all.isEmpty() ? "No music found on this phone" : "Music from your phone");
        builder.setView(root);
        builder.setNegativeButton("Cancel", null);
        final AlertDialog dialog = builder.create();

        search.addTextChangedListener(new TextWatcher() {
            @Override
            public void beforeTextChanged(CharSequence s, int start, int count, int after) {
            }

            @Override
            public void onTextChanged(CharSequence s, int start, int before, int count) {
            }

            @Override
            public void afterTextChanged(Editable s) {
                String q = s.toString().trim().toLowerCase(Locale.ROOT);
                shown.clear();
                for (Track t : all) {
                    if (q.isEmpty() || t.label().toLowerCase(Locale.ROOT).contains(q)) {
                        shown.add(t);
                    }
                }
                adapter.clear();
                adapter.addAll(labels(shown));
                adapter.notifyDataSetChanged();
            }
        });

        listView.setOnItemClickListener(new AdapterView.OnItemClickListener() {
            @Override
            public void onItemClick(AdapterView<?> parent, View view, int position, long id) {
                if (position < 0 || position >= shown.size()) {
                    return;
                }
                dialog.dismiss();
                Uri uri = ContentUris.withAppendedId(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                        shown.get(position).id);
                process(uri, false);
            }
        });
        fromVideo.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                dialog.dismiss();
                launchFilePicker("video/*", mVideoLauncher);
            }
        });
        browse.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                dialog.dismiss();
                launchFilePicker("audio/*", mAudioLauncher);
            }
        });
        dialog.show();
    }

    // ------------------------------------------------------------- results

    private void process(final Uri uri, final boolean fromVideo) {
        final Context app = mActivity.getApplicationContext();
        final int requestCode = mRequestCode;
        IO.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    final TAVBgmResource resource = copyAndBuild(app, uri, fromVideo);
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
                            Toast.makeText(mActivity, fromVideo
                                    ? "Could not get audio from this video"
                                    : "Could not use this audio file", Toast.LENGTH_SHORT).show();
                        }
                    });
                }
            }
        });
    }

    private static File musicDir(Context ctx) throws IOException {
        File dir = new File(ctx.getFilesDir(), "picked_music");
        if (!dir.exists() && !dir.mkdirs()) {
            throw new IOException("Cannot create " + dir);
        }
        return dir;
    }

    private static TAVBgmResource copyAndBuild(Context ctx, Uri uri, boolean fromVideo) throws IOException {
        String displayName = queryDisplayName(ctx, uri);
        int dot = displayName.lastIndexOf('.');
        String title = dot > 0 ? displayName.substring(0, dot) : displayName;
        File out;
        if (fromVideo) {
            out = extractAudio(ctx, uri);
            title = title + " (audio)";
        } else {
            String ext = ".mp3";
            if (dot > 0 && dot < displayName.length() - 1) {
                String e = displayName.substring(dot).replaceAll("[^A-Za-z0-9.]", "");
                if (e.length() > 1 && e.length() <= 8) {
                    ext = e;
                }
            }
            out = copyToStorage(ctx, uri, ext);
        }
        return buildResource(out, title);
    }

    private static File copyToStorage(Context ctx, Uri uri, String ext) throws IOException {
        File out = new File(musicDir(ctx), System.currentTimeMillis() + ext);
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
        return out;
    }

    /** Copies the first audio track of a video into an .m4a file (no re-encoding). */
    private static File extractAudio(Context ctx, Uri uri) throws IOException {
        File out = new File(musicDir(ctx), System.currentTimeMillis() + ".m4a");
        MediaExtractor extractor = new MediaExtractor();
        MediaMuxer muxer = null;
        boolean started = false;
        try {
            extractor.setDataSource(ctx, uri, null);
            int track = -1;
            MediaFormat format = null;
            for (int i = 0; i < extractor.getTrackCount(); i++) {
                MediaFormat f = extractor.getTrackFormat(i);
                String mime = f.getString(MediaFormat.KEY_MIME);
                if (mime != null && mime.startsWith("audio/")) {
                    track = i;
                    format = f;
                    break;
                }
            }
            if (track < 0) {
                throw new IOException("This video has no audio track");
            }
            extractor.selectTrack(track);
            muxer = new MediaMuxer(out.getAbsolutePath(), MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);
            int dst = muxer.addTrack(format);
            muxer.start();
            started = true;
            ByteBuffer buffer = ByteBuffer.allocate(1024 * 1024);
            MediaCodec.BufferInfo info = new MediaCodec.BufferInfo();
            while (true) {
                buffer.clear();
                int size = extractor.readSampleData(buffer, 0);
                if (size < 0) {
                    break;
                }
                info.offset = 0;
                info.size = size;
                info.presentationTimeUs = extractor.getSampleTime();
                info.flags = (extractor.getSampleFlags() & MediaExtractor.SAMPLE_FLAG_SYNC) != 0
                        ? MediaCodec.BUFFER_FLAG_KEY_FRAME : 0;
                muxer.writeSampleData(dst, buffer, info);
                extractor.advance();
            }
            muxer.stop();
            started = false;
            return out;
        } catch (RuntimeException e) {
            //noinspection ResultOfMethodCallIgnored
            out.delete();
            throw new IOException("Audio extraction failed: " + e.getMessage());
        } finally {
            try {
                if (muxer != null) {
                    if (started) {
                        muxer.stop();
                    }
                    muxer.release();
                }
            } catch (Exception ignored) {
                // nothing more to clean up
            }
            extractor.release();
        }
    }

    private static TAVBgmResource buildResource(File out, String title) throws IOException {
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
