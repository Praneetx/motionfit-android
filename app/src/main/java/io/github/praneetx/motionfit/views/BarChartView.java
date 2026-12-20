package io.github.praneetx.motionfit.views;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.DashPathEffect;
import android.graphics.Paint;
import android.graphics.RectF;
import android.util.AttributeSet;
import android.view.View;

import androidx.annotation.Nullable;
import androidx.core.graphics.ColorUtils;

import io.github.praneetx.motionfit.R;

/**
 * Dependency-free bar chart in the Night Track style: narrow rounded bars
 * (34% of the slot, clamped to 4..16dp), optional dimmed non-highlighted bars,
 * a dashed goal line and a caption row of labels under the plot.
 */
public class BarChartView extends View {

    private float[] values = new float[0];
    private String[] labels = new String[0];
    private float goalValue = -1f;
    /** Optional caller-supplied TalkBack text; null means "describe the data". */
    private String accessibilitySummary;

    /** Index of the "today" bar: drawn at full strength, others dimmed. -1 = none. */
    private int highlightIndex = -1;
    private float dimAlphaFactor = 0.28f;

    private int barColor;
    private int labelColor;
    private int goalColor;
    private int emptyColor;

    private final Paint barPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint goalPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint labelPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint emptyPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final RectF barRect = new RectF();

    public BarChartView(Context context) {
        super(context);
        init(context);
    }

    public BarChartView(Context context, @Nullable AttributeSet attrs) {
        super(context, attrs);
        init(context);
    }

    public BarChartView(Context context, @Nullable AttributeSet attrs, int defStyleAttr) {
        super(context, attrs, defStyleAttr);
        init(context);
    }

    private void init(Context context) {
        barColor = context.getColor(R.color.accent);
        labelColor = context.getColor(R.color.dusk);
        goalColor = context.getColor(R.color.accent_muted);
        emptyColor = context.getColor(R.color.mist);

        barPaint.setStyle(Paint.Style.FILL);
        goalPaint.setStyle(Paint.Style.STROKE);
    }

    /**
     * Sets the palette. Call before or after {@link #setData}; both re-draw.
     *
     * @param barColor   colour of positive bars
     * @param trackColor retained for call-site compatibility (unused: no baseline)
     * @param labelColor colour of the labels under the plot
     * @param goalColor  colour of the dashed goal line
     * @param emptyColor colour of the "no activity" message
     */
    public void configure(int barColor, int trackColor, int labelColor, int goalColor, int emptyColor) {
        this.barColor = barColor;
        this.labelColor = labelColor;
        this.goalColor = goalColor;
        this.emptyColor = emptyColor;
        invalidate();
    }

    /** Highlights one bar (today) and dims the rest. */
    public void setHighlightIndex(int index) {
        this.highlightIndex = index;
        invalidate();
    }

    public void setDimAlphaFactor(float factor) {
        this.dimAlphaFactor = Math.max(0f, Math.min(1f, factor));
        invalidate();
    }

    /**
     * @param values    one value per bar
     * @param labels    short label per bar
     * @param goalValue optional goal line; pass a value &lt;= 0 to hide it
     */
    public void setData(float[] values, String[] labels, float goalValue) {
        this.values = values == null ? new float[0] : values.clone();
        this.labels = labels == null ? new String[0] : labels.clone();
        this.goalValue = goalValue;
        updateAccessibilitySummary();
        invalidate();
    }

    /**
     * Overrides the auto-generated TalkBack summary. Pass {@code null} or an
     * empty string to return to the data-derived summary.
     */
    public void setAccessibilitySummary(@Nullable String summary) {
        this.accessibilitySummary = summary == null ? null : summary.trim();
        updateAccessibilitySummary();
    }

    private void updateAccessibilitySummary() {
        if (accessibilitySummary != null && !accessibilitySummary.isEmpty()) {
            setContentDescription(accessibilitySummary);
            return;
        }
        if (values.length == 0) {
            setContentDescription(getResources().getString(R.string.progress_empty));
            return;
        }

        float highest = 0f;
        for (float value : values) {
            if (value > highest) {
                highest = value;
            }
        }
        setContentDescription(getResources().getString(
                R.string.chart_accessibility_summary,
                values.length,
                Math.round(highest)));
    }

    @Override
    protected void onMeasure(int widthMeasureSpec, int heightMeasureSpec) {
        int width = resolveSize(getSuggestedMinimumWidth(), widthMeasureSpec);
        float density = getResources().getDisplayMetrics().density;
        // 160dp plot + 20dp label strip.
        int defaultHeight = (int) ((160f + 20f) * density);
        int height = resolveSize(defaultHeight, heightMeasureSpec);
        setMeasuredDimension(width, height);
    }

    @Override
    protected void onDraw(Canvas canvas) {
        super.onDraw(canvas);
        float density = getResources().getDisplayMetrics().density;
        float scaledDensity = getResources().getDisplayMetrics().scaledDensity;

        labelPaint.setColor(labelColor);
        labelPaint.setTextSize(12f * scaledDensity);
        labelPaint.setTextAlign(Paint.Align.CENTER);
        Paint.FontMetrics labelMetrics = labelPaint.getFontMetrics();

        emptyPaint.setColor(emptyColor);
        emptyPaint.setTextSize(14f * scaledDensity);
        emptyPaint.setTextAlign(Paint.Align.CENTER);

        goalPaint.setColor(goalColor);
        goalPaint.setStrokeWidth(1.5f * density);
        goalPaint.setPathEffect(new DashPathEffect(new float[]{10f * density, 8f * density}, 0f));

        int count = values.length;
        if (count == 0) {
            canvas.drawText(getResources().getString(R.string.progress_empty),
                    getWidth() / 2f, getHeight() / 2f, emptyPaint);
            return;
        }

        float labelArea = 20f * density;
        float labelBaseline = getHeight() - 4f * density - labelMetrics.descent;
        float plotBottom = labelBaseline + labelMetrics.ascent - 8f * density;
        float plotTop = 2f * density;
        float plotHeight = Math.max(1f, plotBottom - plotTop);

        float max = 1f;
        for (float value : values) {
            if (value > max) {
                max = value;
            }
        }
        if (goalValue > max) {
            max = goalValue;
        }

        float slot = getWidth() / (float) count;
        float barWidth = Math.max(4f * density, Math.min(16f * density, slot * 0.34f));
        float radius = Math.min(barWidth / 2f, 6f * density);

        int dimmedColor = ColorUtils.setAlphaComponent(barColor, Math.round(255f * dimAlphaFactor));

        for (int i = 0; i < count; i++) {
            float value = values[i];
            if (value <= 0f) {
                continue;
            }
            float centerX = slot * i + slot / 2f;
            boolean dimmed = highlightIndex >= 0 && i != highlightIndex;
            barPaint.setColor(dimmed ? dimmedColor : barColor);

            float barHeight = (value / max) * plotHeight;
            barRect.set(centerX - barWidth / 2f, plotBottom - barHeight,
                    centerX + barWidth / 2f, plotBottom);
            canvas.drawRoundRect(barRect, radius, radius, barPaint);
        }

        if (goalValue > 0f) {
            float goalY = plotBottom - (goalValue / max) * plotHeight;
            canvas.drawLine(0f, goalY, getWidth(), goalY, goalPaint);
        }

        float widestLabel = 0f;
        for (String label : labels) {
            if (label != null) {
                widestLabel = Math.max(widestLabel, labelPaint.measureText(label));
            }
        }
        int maxLabels = Math.max(1, (int) Math.floor(getWidth() / (widestLabel + 20f * density)));
        int labelEvery = Math.max(1, (int) Math.ceil(count / (float) maxLabels));
        for (int i = 0; i < count; i++) {
            if (i % labelEvery != 0) {
                boolean lastTooClose = i == count - 1
                        && i % labelEvery < (labelEvery + 1) / 2;
                if (i != count - 1 || lastTooClose) {
                    continue;
                }
            }
            String text = i < labels.length && labels[i] != null ? labels[i] : "";
            if (text.isEmpty()) {
                continue;
            }
            float halfText = labelPaint.measureText(text) / 2f;
            float centerX = slot * i + slot / 2f;
            centerX = Math.min(Math.max(centerX, halfText + 2f * density),
                    getWidth() - halfText - 2f * density);
            canvas.drawText(text, centerX, labelBaseline, labelPaint);
        }
    }
}
