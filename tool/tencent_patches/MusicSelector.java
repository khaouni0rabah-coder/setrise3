package com.yunxiao.tavmagic.flutterkit.tavmgic_cut_flutter.impl.music;

import android.Manifest;
import android.app.Activity;
import android.app.AlertDialog;
import android.content.ContentUris;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.database.Cursor;
import android.media.MediaExtractor;
import android.media.MediaFormat;
import android.media.MediaMetadataRetriever;
import android.media.MediaMuxer;
import android.net.Uri;
import android.os.Build;
import android.provider.MediaStore;
import android.provider.OpenableColumns;
import android.util.Log;
import android.widget.ArrayAdapter;
import android.widget.Toast;

import androidx.activity.result.ActivityResult;
import androidx.activity.result.ActivityResultCallback;
import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.core.content.ContextCompat;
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
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * SetRise patch v2: TikTok-style music choice for Tencent editor/recorder.
 *
 * launch() shows a dialog listing the phone's music library directly
 * (MediaStore.Audio, permission READ_MEDIA_AUDIO is already declared in the
 * plugin manifest), plus two actions at the top:
 *   - extract music from a video on the phone (MediaExtractor -> .m4a)
 *   - browse audio files (previous ACTION_OPEN_DOCUMENT behaviour, fallback)
 *
 * The chosen/extracted audio is copied into app storage (the editor needs a
 * real file path, not a content:// Uri) and returned through the same
 * Callback as the original MusicSelector, so editor and recorder both work.
 * Single file: no new Activity, no manifest change.
 */
public class MusicSelector {

    private static final String TAG = "MusicSelector";
    private static final ExecutorService IO = Executors.newSingleThreadExecutor();

    private final FragmentActivity mActivity;
    private Callback mCallback;
    private final ActivityResultLauncher<Intent> mDocLauncher;
    private final ActivityResultLauncher<String> mPermLauncher;
    private int mRequestCode = -1;
    private boolean mPickingVideo = false;

    public interface Callback {
        void onSelectMusicResult(int requestCode, TAVBgmResource resource);
    }

    private static class Song {
        final Uri uri;
        final String title;
        final String artist;
        final long durationMs;

        Song(Uri uri, String title, String artist, long durationMs) {
            this.uri = uri;
            this.title = title;
            this.artist = artist;
            this.durationMs = durationMs;
        }
    }

    public MusicSelector(FragmentActivity activity) {
        this.mActivity = activity;
        mDocLauncher = activity.registerForActivityResult(
                new ActivityResultContracts.StartActivityForResult(),
                new ActivityResultCallback<ActivityResult>() {
                    @Override
                    public void onActivityResult(ActivityResult result) {
                        if (result.getResultCode() != Activity.RESULT_OK) return;
                        Intent data = result.getData();
                        Uri uri = data == null ? null : data.getData();
                        if (uri == null) return;
                        if (mPickingVideo) {
                            onVideoPicked(uri);
                        } else {
                            onAudioPicked(uri);
                        }
                    }
                });
        mPermLauncher = activity.registerForActivityResult(
                new ActivityResultContracts.RequestPermission(),
                new ActivityResultCallback<Boolean>() {
                    @Override
                    public void onActivityResult(Boolean granted) {
                        if (Boolean.TRUE.equals(granted)) {
                            showMusicList();
                        } else {
                            // No library access: fall back to the file picker.
                            openDocumentPicker(false);
                        }
                    }
                });
    }

    public void registerCallback(Callback callback) {
        mCallback = callback;
    }

    public void launch(int requestCode) {
        mRequestCode = requestCode;
        String permission = Build.VERSION.SDK_INT >= 33
                ? Manifest.permission.READ_MEDIA_AUDIO
                : Manifest.permission.READ_EXTERNAL_STORAGE;
        if (ContextCompat.checkSelfPermission(mActivity, permission)
                == PackageManager.PERMISSION_GRANTED) {
            showMusicList();
        } else {
            mPermLauncher.launch(permission);
        }
    }

    // ---- Phone music list (MediaStore) ----

    private void showMusicList() {
        final int requestCode = mRequestCode;
        IO.execute(new Runnable() {
            @Override
            public void run() {
                final List<Song> songs = queryPhoneMusic(mActivity);
                mActivity.runOnUiThread(new Runnable() {
                    @Override
                    public void run() {
                        if (mActivity.isFinishing()) return;
                        List<String> labels = new ArrayList<>();
                        labels.add("🎬  Extract music from a video");
                        labels.add("📁  Browse audio files");
                        for (Song s : songs) {
                            String label = s.title;
                            if (s.artist != null && !s.artist.isEmpty()
                                    && !"<unknown>".equals(s.artist)) {
                                label += " — " + s.artist;
                            }
                            labels.add("🎵  " + label);
                        }
                        if (songs.isEmpty()) {
                            labels.add("(No music found on this phone)");
                        }
                        new AlertDialog.Builder(mActivity)
                                .setTitle("Music from your phone")
                                .setAdapter(new ArrayAdapter<>(mActivity,
                                                android.R.layout.simple_list_item_1, labels),
                                        (dialog, which) -> {
                                            if (which == 0) {
                                                openDocumentPicker(true);
                                            } else if (which == 1) {
                                                openDocumentPicker(false);
                                            } else if (which - 2 < songs.size()) {
                                                mRequestCode = requestCode;
                                                onAudioPicked(songs.get(which - 2).uri);
                                            }
                                        })
                                .setNegativeButton(android.R.string.cancel, null)
                                .show();
                    }
                });
            }
        });
    }

    private static List<Song> queryPhoneMusic(Context ctx) {
        List<Song> songs = new ArrayList<>();
        String[] projection = new String[]{
                MediaStore.Audio.Media._ID,
                MediaStore.Audio.Media.TITLE,
                MediaStore.Audio.Media.ARTIST,
                MediaStore.Audio.Media.DURATION
        };
        Cursor c = null;
        try {
            c = ctx.getContentResolver().query(
                    MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                    projection,
                    MediaStore.Audio.Media.IS_MUSIC + " != 0",
                    null,
                    MediaStore.Audio.Media.TITLE + " ASC");
            if (c != null) {
                int idCol = c.getColumnIndexOrThrow(MediaStore.Audio.Media._ID);
                int titleCol = c.getColumnIndexOrThrow(MediaStore.Audio.Media.TITLE);
                int artistCol = c.getColumnIndexOrThrow(MediaStore.Audio.Media.ARTIST);
                int durCol = c.getColumnIndexOrThrow(MediaStore.Audio.Media.DURATION);
                while (c.moveToNext()) {
                    long id = c.getLong(idCol);
                    Uri uri = ContentUris.withAppendedId(
                            MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, id);
                    String title = c.getString(titleCol);
                    songs.add(new Song(uri,
                            title == null ? "music" : title,
                            c.getString(artistCol),
                            c.getLong(durCol)));
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "Could not query phone music", e);
        } finally {
            if (c != null) c.close();
        }
        return songs;
    }

    // ---- Pickers / result handling ----

    private void openDocumentPicker(boolean video) {
        mPickingVideo = video;
        Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
        intent.addCategory(Intent.CATEGORY_OPENABLE);
        intent.setType(video ? "video/*" : "audio/*");
        mDocLauncher.launch(intent);
    }

    private void onAudioPicked(final Uri uri) {
        deliver(new IoTask() {
            @Override
            public TAVBgmResource run(Context app) throws IOException {
                return copyAndBuild(app, uri);
            }
        });
    }

    private void onVideoPicked(final Uri uri) {
        deliver(new IoTask() {
            @Override
            public TAVBgmResource run(Context app) throws IOException {
                return extractAudioFromVideo(app, uri);
            }
        });
    }

    private interface IoTask {
        TAVBgmResource run(Context app) throws IOException;
    }

    private void deliver(final IoTask task) {
        final Context app = mActivity.getApplicationContext();
        final int requestCode = mRequestCode;
        IO.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    final TAVBgmResource resource = task.run(app);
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
                            Toast.makeText(mActivity,
                                    "Could not use this audio file",
                                    Toast.LENGTH_SHORT).show();
                        }
                    });
                }
            }
        });
    }

    // ---- Copy picked audio into app storage (from patch v1, unchanged) ----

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

        File out = new File(pickedDir(ctx), System.currentTimeMillis() + ext);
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
        return buildResource(out, title);
    }

    // ---- Extract audio track from a picked video into .m4a ----

    private static TAVBgmResource extractAudioFromVideo(Context ctx, Uri uri)
            throws IOException {
        String displayName = queryDisplayName(ctx, uri);
        int dot = displayName.lastIndexOf('.');
        String title = dot > 0 ? displayName.substring(0, dot) : displayName;

        File out = new File(pickedDir(ctx), System.currentTimeMillis() + ".m4a");
        MediaExtractor extractor = new MediaExtractor();
        MediaMuxer muxer = null;
        try {
            extractor.setDataSource(ctx, uri, null);
            int audioTrack = -1;
            MediaFormat audioFormat = null;
            for (int i = 0; i < extractor.getTrackCount(); i++) {
                MediaFormat format = extractor.getTrackFormat(i);
                String mime = format.getString(MediaFormat.KEY_MIME);
                if (mime != null && mime.startsWith("audio/")) {
                    audioTrack = i;
                    audioFormat = format;
                    break;
                }
            }
            if (audioTrack < 0 || audioFormat == null) {
                throw new IOException("Video has no audio track");
            }
            extractor.selectTrack(audioTrack);
            muxer = new MediaMuxer(out.getAbsolutePath(),
                    MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);
            int muxerTrack = muxer.addTrack(audioFormat);
            muxer.start();

            ByteBuffer buffer = ByteBuffer.allocate(256 * 1024);
            android.media.MediaCodec.BufferInfo info =
                    new android.media.MediaCodec.BufferInfo();
            while (true) {
                int size = extractor.readSampleData(buffer, 0);
                if (size < 0) break;
                info.offset = 0;
                info.size = size;
                info.presentationTimeUs = extractor.getSampleTime();
                info.flags = extractor.getSampleFlags();
                muxer.writeSampleData(muxerTrack, buffer, info);
                extractor.advance();
            }
            muxer.stop();
        } finally {
            extractor.release();
            if (muxer != null) {
                try {
                    muxer.release();
                } catch (Exception ignored) {
                    // already stopped/released
                }
            }
        }
        return buildResource(out, title);
    }

    private static File pickedDir(Context ctx) throws IOException {
        File dir = new File(ctx.getFilesDir(), "picked_music");
        if (!dir.exists() && !dir.mkdirs()) {
            throw new IOException("Cannot create " + dir);
        }
        return dir;
    }

    private static TAVBgmResource buildResource(File out, String title)
            throws IOException {
        long durationUs = 0;
        String author = "";
        MediaMetadataRetriever retriever = new MediaMetadataRetriever();
        try {
            retriever.setDataSource(out.getAbsolutePath());
            String d = retriever.extractMetadata(
                    MediaMetadataRetriever.METADATA_KEY_DURATION);
            if (d != null) {
                durationUs = Long.parseLong(d) * 1000;
            }
            String a = retriever.extractMetadata(
                    MediaMetadataRetriever.METADATA_KEY_ARTIST);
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
            c = ctx.getContentResolver().query(uri,
                    new String[]{OpenableColumns.DISPLAY_NAME}, null, null, null);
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
