package com.yunxiao.tavmagic.flutterkit.tavmgic_cut_flutter.impl.music;

import android.app.Activity;
import android.app.Dialog;
import android.content.ContentUris;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.database.Cursor;
import android.graphics.Color;
import android.graphics.drawable.ColorDrawable;
import android.graphics.drawable.GradientDrawable;
import android.media.MediaCodec;
import android.media.MediaExtractor;
import android.media.MediaFormat;
import android.media.MediaMetadataRetriever;
import android.media.MediaMuxer;
import android.media.MediaPlayer;
import android.net.Uri;
import android.os.Build;
import android.provider.MediaStore;
import android.provider.OpenableColumns;
import android.text.Editable;
import android.text.TextUtils;
import android.text.TextWatcher;
import android.util.Log;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.view.WindowManager;
import android.widget.BaseAdapter;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.ListView;
import android.widget.TextView;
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
 * SetRise patch v3: replaces Tencent's built-in music list with music from the
 * phone, TikTok style:
 *  - a dark bottom sheet with two tabs: "Songs" (the music on the phone) and
 *    "From video" (the videos on the phone; the audio track is extracted),
 *  - search, and a play button to preview a song before choosing it,
 *  - "Browse files" (the Android file picker) as a fallback,
 *  - copies of chosen audio are cached in app storage, reused for the same
 *    source, and deleted after KEEP_MS without use.
 *
 * The chosen audio is copied into app storage (the editor needs a real file
 * path, not a content:// Uri) and returned through the same callback as the
 * original MusicSelector, so the editor and the recorder both use it.
 */
public class MusicSelector {

    private static final String TAG = "MusicSelector";
    private static final ExecutorService IO = Executors.newSingleThreadExecutor();
    private static final int MAX_ITEMS = 1000;
    /** Copied music that was not used for this long is deleted. */
    private static final long KEEP_MS = 30L * 24 * 60 * 60 * 1000;

    private static final int COLOR_SHEET = 0xFF1C1C1E;
    private static final int COLOR_FIELD = 0xFF2C2C2E;
    private static final int COLOR_ACCENT = 0xFFFE2C55;
    private static final int COLOR_TEXT = 0xFFFFFFFF;
    private static final int COLOR_MUTED = 0xFF9A9AA0;

    private static final class Item {
        final long id;
        final String title;
        final String subtitle;
        final long durationMs;
        final boolean video;

        Item(long id, String title, String subtitle, long durationMs, boolean video) {
            this.id = id;
            this.title = title;
            this.subtitle = subtitle == null ? "" : subtitle;
            this.durationMs = durationMs;
            this.video = video;
        }

        String detail() {
            long s = durationMs / 1000;
            String time = (s / 60) + ":" + (s % 60 < 10 ? "0" : "") + (s % 60);
            if (subtitle.isEmpty() || subtitle.startsWith("<")) {
                return time;
            }
            return subtitle + "  \u00B7  " + time;
        }

        String searchText() {
            return (title + " " + subtitle).toLowerCase(Locale.ROOT);
        }
    }

    private final FragmentActivity mActivity;
    private Callback mCallback;
    private int mRequestCode = -1;
    private final ActivityResultLauncher<Intent> mAudioLauncher;
    private final ActivityResultLauncher<Intent> mVideoLauncher;
    private final ActivityResultLauncher<String> mPermissionLauncher;

    // Sheet state (touched on the main thread only).
    private Dialog mDialog;
    private ItemAdapter mAdapter;
    private TextView mEmptyView;
    private TextView mTabSongs;
    private TextView mTabVideos;
    private EditText mSearch;
    private List<Item> mAudio = new ArrayList<Item>();
    private List<Item> mVideos; // null until loaded
    private final List<Item> mShown = new ArrayList<Item>();
    private boolean mVideoMode = false;
    private boolean mWantVideoList = false;
    private MediaPlayer mPlayer;
    private long mPlayingId = -1;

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
                        boolean ok = granted != null && granted;
                        if (mWantVideoList) {
                            mWantVideoList = false;
                            if (ok) {
                                loadVideos();
                            } else {
                                mVideos = new ArrayList<Item>();
                                applyFilter();
                                Toast.makeText(mActivity, "Allow access to videos, or use Browse files",
                                        Toast.LENGTH_LONG).show();
                            }
                        } else if (ok) {
                            openSheet();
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
        cleanOldFilesAsync();
        mWantVideoList = false;
        if (hasPermission(audioPermission())) {
            openSheet();
        } else {
            mPermissionLauncher.launch(audioPermission());
        }
    }

    // --------------------------------------------------------- permissions

    private static String audioPermission() {
        return Build.VERSION.SDK_INT >= 33
                ? "android.permission.READ_MEDIA_AUDIO"
                : "android.permission.READ_EXTERNAL_STORAGE";
    }

    private static String videoPermission() {
        return Build.VERSION.SDK_INT >= 33
                ? "android.permission.READ_MEDIA_VIDEO"
                : "android.permission.READ_EXTERNAL_STORAGE";
    }

    private boolean hasPermission(String permission) {
        if (Build.VERSION.SDK_INT < 23) {
            return true;
        }
        return mActivity.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED;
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
            process(uri, fromVideo, null);
        }
    }

    // ------------------------------------------------------------- queries

    private void openSheet() {
        IO.execute(new Runnable() {
            @Override
            public void run() {
                final List<Item> items = queryAudio();
                mActivity.runOnUiThread(new Runnable() {
                    @Override
                    public void run() {
                        mAudio = items;
                        mVideos = null;
                        mVideoMode = false;
                        showSheet();
                    }
                });
            }
        });
    }

    private void loadVideos() {
        IO.execute(new Runnable() {
            @Override
            public void run() {
                final List<Item> items = queryVideos();
                mActivity.runOnUiThread(new Runnable() {
                    @Override
                    public void run() {
                        mVideos = items;
                        applyFilter();
                    }
                });
            }
        });
    }

    private List<Item> queryAudio() {
        List<Item> list = new ArrayList<Item>();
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
            while (c != null && c.moveToNext() && list.size() < MAX_ITEMS) {
                String title = c.getString(1);
                list.add(new Item(c.getLong(0), title == null ? "Unknown" : title,
                        c.getString(2), c.getLong(3), false));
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

    private List<Item> queryVideos() {
        List<Item> list = new ArrayList<Item>();
        Cursor c = null;
        try {
            String[] projection = new String[]{
                    MediaStore.Video.Media._ID,
                    MediaStore.Video.Media.TITLE,
                    MediaStore.Video.Media.DURATION};
            c = mActivity.getContentResolver().query(
                    MediaStore.Video.Media.EXTERNAL_CONTENT_URI, projection,
                    MediaStore.Video.Media.DURATION + " > 1000", null,
                    MediaStore.Video.Media.DATE_ADDED + " DESC");
            while (c != null && c.moveToNext() && list.size() < MAX_ITEMS) {
                String title = c.getString(1);
                list.add(new Item(c.getLong(0), title == null ? "Video" : title,
                        "", c.getLong(2), true));
            }
        } catch (Exception e) {
            Log.e(TAG, "Could not read the video library", e);
        } finally {
            if (c != null) {
                c.close();
            }
        }
        return list;
    }

    private static Uri uriOf(Item item) {
        Uri base = item.video ? MediaStore.Video.Media.EXTERNAL_CONTENT_URI
                : MediaStore.Audio.Media.EXTERNAL_CONTENT_URI;
        return ContentUris.withAppendedId(base, item.id);
    }

    // --------------------------------------------------------------- sheet

    private int dp(int v) {
        return (int) (v * mActivity.getResources().getDisplayMetrics().density + 0.5f);
    }

    private GradientDrawable rounded(int color, int radiusDp) {
        GradientDrawable d = new GradientDrawable();
        d.setColor(color);
        d.setCornerRadius(dp(radiusDp));
        return d;
    }

    private TextView text(String value, int sp, int color, boolean bold) {
        TextView t = new TextView(mActivity);
        t.setText(value);
        t.setTextSize(sp);
        t.setTextColor(color);
        if (bold) {
            t.setTypeface(t.getTypeface(), android.graphics.Typeface.BOLD);
        }
        return t;
    }

    private void showSheet() {
        if (mDialog != null) {
            mDialog.dismiss();
        }
        final Dialog dialog = new Dialog(mActivity);
        dialog.requestWindowFeature(Window.FEATURE_NO_TITLE);
        mDialog = dialog;

        LinearLayout root = new LinearLayout(mActivity);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(dp(16), dp(14), dp(16), dp(8));
        GradientDrawable sheetBg = new GradientDrawable();
        sheetBg.setColor(COLOR_SHEET);
        float r = dp(22);
        sheetBg.setCornerRadii(new float[]{r, r, r, r, 0, 0, 0, 0});
        root.setBackground(sheetBg);

        // Title row.
        LinearLayout titleRow = new LinearLayout(mActivity);
        titleRow.setOrientation(LinearLayout.HORIZONTAL);
        titleRow.setGravity(Gravity.CENTER_VERTICAL);
        TextView title = text("Choose a sound", 18, COLOR_TEXT, true);
        titleRow.addView(title, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        TextView close = text("\u2715", 20, COLOR_MUTED, false);
        close.setPadding(dp(12), dp(4), dp(4), dp(4));
        close.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                dialog.dismiss();
            }
        });
        titleRow.addView(close, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT));
        root.addView(titleRow, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT));

        // Tabs.
        LinearLayout tabs = new LinearLayout(mActivity);
        tabs.setOrientation(LinearLayout.HORIZONTAL);
        mTabSongs = text("Songs", 14, COLOR_TEXT, true);
        mTabVideos = text("From video", 14, COLOR_TEXT, true);
        mTabSongs.setGravity(Gravity.CENTER);
        mTabVideos.setGravity(Gravity.CENTER);
        LinearLayout.LayoutParams tabLp = new LinearLayout.LayoutParams(0, dp(40), 1f);
        tabLp.setMargins(0, 0, dp(6), 0);
        tabs.addView(mTabSongs, tabLp);
        LinearLayout.LayoutParams tabLp2 = new LinearLayout.LayoutParams(0, dp(40), 1f);
        tabs.addView(mTabVideos, tabLp2);
        LinearLayout.LayoutParams tabsLp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT);
        tabsLp.setMargins(0, dp(12), 0, 0);
        root.addView(tabs, tabsLp);

        // Search.
        mSearch = new EditText(mActivity);
        mSearch.setHint("Search");
        mSearch.setHintTextColor(COLOR_MUTED);
        mSearch.setTextColor(COLOR_TEXT);
        mSearch.setTextSize(15);
        mSearch.setSingleLine(true);
        mSearch.setBackground(rounded(COLOR_FIELD, 12));
        mSearch.setPadding(dp(14), dp(10), dp(14), dp(10));
        LinearLayout.LayoutParams searchLp = new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT);
        searchLp.setMargins(0, dp(10), 0, dp(6));
        root.addView(mSearch, searchLp);

        // List + empty text.
        FrameLayout listFrame = new FrameLayout(mActivity);
        ListView listView = new ListView(mActivity);
        listView.setDivider(null);
        listView.setDividerHeight(0);
        listView.setCacheColorHint(Color.TRANSPARENT);
        listView.setSelector(new ColorDrawable(Color.TRANSPARENT));
        mAdapter = new ItemAdapter();
        listView.setAdapter(mAdapter);
        mEmptyView = text("", 14, COLOR_MUTED, false);
        mEmptyView.setGravity(Gravity.CENTER);
        mEmptyView.setPadding(dp(24), dp(24), dp(24), dp(24));
        listFrame.addView(listView, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT));
        listFrame.addView(mEmptyView, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT));
        listView.setEmptyView(mEmptyView);
        root.addView(listFrame, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        // Fallback.
        TextView browse = text("Browse files", 14, COLOR_ACCENT, true);
        browse.setGravity(Gravity.CENTER);
        browse.setPadding(dp(8), dp(12), dp(8), dp(12));
        browse.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                boolean video = mVideoMode;
                dialog.dismiss();
                if (video) {
                    launchFilePicker("video/*", mVideoLauncher);
                } else {
                    launchFilePicker("audio/*", mAudioLauncher);
                }
            }
        });
        root.addView(browse, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT));

        // Behaviour.
        mTabSongs.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                selectTab(false);
            }
        });
        mTabVideos.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                selectTab(true);
            }
        });
        mSearch.addTextChangedListener(new TextWatcher() {
            @Override
            public void beforeTextChanged(CharSequence s, int start, int count, int after) {
            }

            @Override
            public void onTextChanged(CharSequence s, int start, int before, int count) {
            }

            @Override
            public void afterTextChanged(Editable s) {
                applyFilter();
            }
        });
        listView.setOnItemClickListener(new android.widget.AdapterView.OnItemClickListener() {
            @Override
            public void onItemClick(android.widget.AdapterView<?> parent, View view, int position, long id) {
                if (position < 0 || position >= mShown.size()) {
                    return;
                }
                Item item = mShown.get(position);
                stopPreview();
                dialog.dismiss();
                process(uriOf(item), item.video, (item.video ? "v" : "a") + item.id);
            }
        });
        dialog.setOnDismissListener(new android.content.DialogInterface.OnDismissListener() {
            @Override
            public void onDismiss(android.content.DialogInterface d) {
                stopPreview();
                if (mDialog == dialog) {
                    mDialog = null;
                }
            }
        });

        dialog.setContentView(root);
        Window window = dialog.getWindow();
        if (window != null) {
            window.setBackgroundDrawable(new ColorDrawable(Color.TRANSPARENT));
            window.setGravity(Gravity.BOTTOM);
            window.setLayout(ViewGroup.LayoutParams.MATCH_PARENT,
                    (int) (mActivity.getResources().getDisplayMetrics().heightPixels * 0.8f));
            window.setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_STATE_HIDDEN
                    | WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE);
        }
        updateTabs();
        applyFilter();
        dialog.show();
    }

    private void selectTab(boolean video) {
        if (mVideoMode == video) {
            return;
        }
        stopPreview();
        mVideoMode = video;
        updateTabs();
        if (video && mVideos == null) {
            if (hasPermission(videoPermission())) {
                loadVideos();
            } else {
                mWantVideoList = true;
                mPermissionLauncher.launch(videoPermission());
            }
        }
        applyFilter();
    }

    private void updateTabs() {
        mTabSongs.setBackground(rounded(mVideoMode ? COLOR_FIELD : COLOR_ACCENT, 20));
        mTabVideos.setBackground(rounded(mVideoMode ? COLOR_ACCENT : COLOR_FIELD, 20));
    }

    private void applyFilter() {
        if (mAdapter == null) {
            return;
        }
        List<Item> source = mVideoMode ? mVideos : mAudio;
        String q = mSearch == null ? "" : mSearch.getText().toString().trim().toLowerCase(Locale.ROOT);
        mShown.clear();
        if (source != null) {
            for (Item item : source) {
                if (q.isEmpty() || item.searchText().contains(q)) {
                    mShown.add(item);
                }
            }
        }
        if (mEmptyView != null) {
            if (mVideoMode && mVideos == null) {
                mEmptyView.setText("Loading videos...");
            } else if (mVideoMode) {
                mEmptyView.setText("No videos found.\nTry Browse files.");
            } else {
                mEmptyView.setText("No music found.\nTry Browse files.");
            }
        }
        mAdapter.notifyDataSetChanged();
    }

    private final class ItemAdapter extends BaseAdapter {
        @Override
        public int getCount() {
            return mShown.size();
        }

        @Override
        public Object getItem(int position) {
            return mShown.get(position);
        }

        @Override
        public long getItemId(int position) {
            return position;
        }

        @Override
        public View getView(int position, View convertView, ViewGroup parent) {
            final Item item = mShown.get(position);
            LinearLayout row = new LinearLayout(mActivity);
            row.setOrientation(LinearLayout.HORIZONTAL);
            row.setGravity(Gravity.CENTER_VERTICAL);
            row.setPadding(0, dp(8), 0, dp(8));

            TextView cover = text(item.video ? "\u25B6" : "\u266A", 18, COLOR_MUTED, false);
            cover.setGravity(Gravity.CENTER);
            cover.setBackground(rounded(COLOR_FIELD, 10));
            row.addView(cover, new LinearLayout.LayoutParams(dp(46), dp(46)));

            LinearLayout column = new LinearLayout(mActivity);
            column.setOrientation(LinearLayout.VERTICAL);
            TextView name = text(item.title, 15, COLOR_TEXT, false);
            name.setSingleLine(true);
            name.setEllipsize(TextUtils.TruncateAt.END);
            TextView detail = text(item.detail(), 12, COLOR_MUTED, false);
            detail.setSingleLine(true);
            detail.setEllipsize(TextUtils.TruncateAt.END);
            column.addView(name);
            column.addView(detail);
            LinearLayout.LayoutParams columnLp = new LinearLayout.LayoutParams(0,
                    ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
            columnLp.setMargins(dp(12), 0, dp(8), 0);
            row.addView(column, columnLp);

            if (!item.video) {
                boolean playing = mPlayingId == item.id;
                TextView play = text(playing ? "\u25A0" : "\u25B6", 16, COLOR_TEXT, false);
                play.setGravity(Gravity.CENTER);
                play.setBackground(rounded(playing ? COLOR_ACCENT : COLOR_FIELD, 20));
                play.setFocusable(false);
                play.setOnClickListener(new View.OnClickListener() {
                    @Override
                    public void onClick(View v) {
                        togglePreview(item);
                    }
                });
                row.addView(play, new LinearLayout.LayoutParams(dp(40), dp(40)));
            }
            return row;
        }
    }

    // ------------------------------------------------------------- preview

    private void togglePreview(Item item) {
        if (mPlayingId == item.id) {
            stopPreview();
            return;
        }
        stopPreview();
        MediaPlayer player = new MediaPlayer();
        try {
            player.setDataSource(mActivity, uriOf(item));
            player.setOnPreparedListener(new MediaPlayer.OnPreparedListener() {
                @Override
                public void onPrepared(MediaPlayer mp) {
                    mp.start();
                }
            });
            player.setOnCompletionListener(new MediaPlayer.OnCompletionListener() {
                @Override
                public void onCompletion(MediaPlayer mp) {
                    stopPreview();
                }
            });
            player.setOnErrorListener(new MediaPlayer.OnErrorListener() {
                @Override
                public boolean onError(MediaPlayer mp, int what, int extra) {
                    stopPreview();
                    Toast.makeText(mActivity, "Cannot play this file", Toast.LENGTH_SHORT).show();
                    return true;
                }
            });
            mPlayer = player;
            mPlayingId = item.id;
            player.prepareAsync();
        } catch (Exception e) {
            Log.e(TAG, "Preview failed", e);
            player.release();
            mPlayer = null;
            mPlayingId = -1;
            Toast.makeText(mActivity, "Cannot play this file", Toast.LENGTH_SHORT).show();
        }
        if (mAdapter != null) {
            mAdapter.notifyDataSetChanged();
        }
    }

    private void stopPreview() {
        MediaPlayer player = mPlayer;
        mPlayer = null;
        mPlayingId = -1;
        if (player != null) {
            try {
                player.stop();
            } catch (Exception ignored) {
                // was not started yet
            }
            player.release();
        }
        if (mAdapter != null) {
            mAdapter.notifyDataSetChanged();
        }
    }

    // ------------------------------------------------------------- results

    private void process(final Uri uri, final boolean fromVideo, final String key) {
        final Context app = mActivity.getApplicationContext();
        final int requestCode = mRequestCode;
        IO.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    final TAVBgmResource resource = copyAndBuild(app, uri, fromVideo, key);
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

    private void cleanOldFilesAsync() {
        final Context app = mActivity.getApplicationContext();
        IO.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    File[] files = musicDir(app).listFiles();
                    if (files == null) {
                        return;
                    }
                    long limit = System.currentTimeMillis() - KEEP_MS;
                    for (File f : files) {
                        if (f.isFile() && f.lastModified() < limit) {
                            //noinspection ResultOfMethodCallIgnored
                            f.delete();
                        }
                    }
                } catch (Exception e) {
                    Log.e(TAG, "Could not clean old music files", e);
                }
            }
        });
    }

    /**
     * key is a stable name for the source (for example "a123" or "v45"): the same
     * source is copied once and then reused. A null key always makes a new copy.
     */
    private static TAVBgmResource copyAndBuild(Context ctx, Uri uri, boolean fromVideo, String key)
            throws IOException {
        String displayName = queryDisplayName(ctx, uri);
        int dot = displayName.lastIndexOf('.');
        String title = dot > 0 ? displayName.substring(0, dot) : displayName;
        File dir = musicDir(ctx);
        long now = System.currentTimeMillis();
        File out;
        if (fromVideo) {
            File target = new File(dir, (key != null ? key : String.valueOf(now)) + ".m4a");
            if (key != null && target.length() > 0) {
                //noinspection ResultOfMethodCallIgnored
                target.setLastModified(now);
                out = target;
            } else {
                out = extractAudio(ctx, uri, target);
            }
            title = title + " (audio)";
        } else {
            String ext = ".mp3";
            if (dot > 0 && dot < displayName.length() - 1) {
                String e = displayName.substring(dot).replaceAll("[^A-Za-z0-9.]", "");
                if (e.length() > 1 && e.length() <= 8) {
                    ext = e;
                }
            }
            File target = new File(dir, (key != null ? key : String.valueOf(now)) + ext);
            if (key != null && target.length() > 0) {
                //noinspection ResultOfMethodCallIgnored
                target.setLastModified(now);
                out = target;
            } else {
                out = copyToStorage(ctx, uri, target);
            }
        }
        return buildResource(out, title);
    }

    private static File copyToStorage(Context ctx, Uri uri, File target) throws IOException {
        File part = new File(target.getPath() + ".part");
        InputStream in = ctx.getContentResolver().openInputStream(uri);
        if (in == null) {
            throw new IOException("Cannot open " + uri);
        }
        boolean done = false;
        try {
            OutputStream os = new FileOutputStream(part);
            try {
                byte[] buf = new byte[64 * 1024];
                int n;
                while ((n = in.read(buf)) > 0) {
                    os.write(buf, 0, n);
                }
            } finally {
                os.close();
            }
            if (target.exists() && !target.delete()) {
                throw new IOException("Cannot replace " + target);
            }
            if (!part.renameTo(target)) {
                throw new IOException("Cannot save " + target);
            }
            done = true;
        } finally {
            in.close();
            if (!done) {
                //noinspection ResultOfMethodCallIgnored
                part.delete();
            }
        }
        return target;
    }

    /** Copies the first audio track of a video into an .m4a file (no re-encoding). */
    private static File extractAudio(Context ctx, Uri uri, File target) throws IOException {
        File part = new File(target.getPath() + ".part");
        MediaExtractor extractor = new MediaExtractor();
        MediaMuxer muxer = null;
        boolean started = false;
        boolean done = false;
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
            muxer = new MediaMuxer(part.getAbsolutePath(), MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4);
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
            muxer.release();
            muxer = null;
            if (target.exists() && !target.delete()) {
                throw new IOException("Cannot replace " + target);
            }
            if (!part.renameTo(target)) {
                throw new IOException("Cannot save " + target);
            }
            done = true;
            return target;
        } catch (RuntimeException e) {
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
            if (!done) {
                //noinspection ResultOfMethodCallIgnored
                part.delete();
            }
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
