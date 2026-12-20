package io.github.praneetx.motionfit.views;

import android.animation.ValueAnimator;
import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.RectF;
import android.provider.Settings;
import android.util.AttributeSet;
import android.view.animation.DecelerateInterpolator;
import android.widget.ProgressBar;

import androidx.annotation.Nullable;
import androidx.core.graphics.ColorUtils;

import io.github.praneetx.motionfit.R;

/**
 * The Night Track steps ring.
 *
 * <p>Extends {@link ProgressBar} on purpose so the dashboard field
 * {@code stepsProgress} can stay a {@code ProgressBar} type. Draws a 10dp
 * rounded stroke from 12 o'clock: accent-track rail, amber progress arc and a
 * bright marker at the arc tip. {@link #setProgressAnimated(int)} fills once
 * over 800ms (ease-out cubic) and is skipped when the user enabled
 * "Remove animations".</p>
 */
public class StepsRingView extends ProgressBar {

    private static final long RING_DURATION_MS = 800L;

    private final Paint trackPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint progressPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint markerPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final RectF arcBounds = new RectF();

    private float strokeWidth;
    private int markerColor;
    /** -1 means "use getProgress()"; otherwise an in-flight animated fraction. */
    private float animatedProgress = -1f;
    private ValueAnimator animator;

    public StepsRingView(Context context) {
        super(context);
        init(context);
    }

    public StepsRingView(Context context, @Nullable AttributeSet attrs) {
        super(context, attrs);
        init(context);
    }

    public StepsRingView(Context context, @Nullable AttributeSet attrs, int defStyleAttr) {
        super(context, attrs, defStyleAttr);
        init(context);
    }

    public StepsRingView(Context context, @Nullable AttributeSet attrs, int defStyleAttr, int defStyleRes) {
        super(context, attrs, defStyleAttr, defStyleRes);
        init(context);
    }

    private void init(Context context) {
        strokeWidth = getResources().getDimension(R.dimen.ring_stroke);
        int progressColor = context.getColor(R.color.accent);
        markerColor = ColorUtils.blendARGB(progressColor, Color.WHITE, 0.6f);

        trackPaint.setStyle(Paint.Style.STROKE);
        trackPaint.setStrokeWidth(strokeWidth);
        trackPaint.setStrokeCap(Paint.Cap.ROUND);
        trackPaint.setColor(context.getColor(R.color.accent_track));

        progressPaint.setStyle(Paint.Style.STROKE);
        progressPaint.setStrokeWidth(strokeWidth);
        progressPaint.setStrokeCap(Paint.Cap.ROUND);
        progressPaint.setColor(progressColor);

        markerPaint.setStyle(Paint.Style.FILL);
        markerPaint.setColor(markerColor);

        setMax(100);
        setIndeterminate(false);
        // The hero text next to the ring already announces the step total and
        // goal. The ring is visual reinforcement, not a second control.
        setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_NO);
    }

    /**
     * Animates the ring from empty to {@code progress} (0..100) over 800ms.
     * Honours the system "Remove animations" setting.
     */
    public void setProgressAnimated(int progress) {
        cancelAnimation();
        if (progress <= 0 || isReduceMotion()) {
            setProgress(progress);
            animatedProgress = -1f;
            invalidate();
            return;
        }
        animator = ValueAnimator.ofFloat(0f, progress);
        animator.setDuration(RING_DURATION_MS);
        // easeOutCubic: DecelerateInterpolator(factor) = 1 - (1 - t)^(2 * factor).
        animator.setInterpolator(new DecelerateInterpolator(1.5f));
        animator.addUpdateListener(animation -> {
            animatedProgress = (float) animation.getAnimatedValue();
            invalidate();
        });
        animator.start();
    }

    private void cancelAnimation() {
        if (animator != null) {
            animator.cancel();
            animator = null;
        }
    }

    private boolean isReduceMotion() {
        try {
            float scale = Settings.Global.getFloat(
                    getContext().getContentResolver(),
                    Settings.Global.ANIMATOR_DURATION_SCALE,
                    1f);
            return scale == 0f;
        } catch (RuntimeException e) {
            return false;
        }
    }

    @Override
    protected synchronized void onDraw(Canvas canvas) {
        float size = Math.min(getWidth(), getHeight());
        if (size <= 0f) {
            return;
        }
        float inset = strokeWidth / 2f;
        float radius = size / 2f - inset;
        float cx = getWidth() / 2f;
        float cy = getHeight() / 2f;
        arcBounds.set(cx - radius, cy - radius, cx + radius, cy + radius);

        // Track: full circle in accent-track.
        canvas.drawCircle(cx, cy, radius, trackPaint);

        // Progress: from 12 o'clock, clockwise.
        float fraction;
        if (animatedProgress >= 0f) {
            fraction = animatedProgress / Math.max(1, getMax());
        } else {
            fraction = getProgress() / (float) Math.max(1, getMax());
        }
        fraction = Math.max(0f, Math.min(1f, fraction));
        if (fraction > 0f) {
            float sweep = 360f * fraction;
            canvas.drawArc(arcBounds, -90f, sweep, false, progressPaint);
            if (fraction < 0.999f) {
                double angle = Math.toRadians(-90f + sweep);
                float markerX = cx + (float) Math.cos(angle) * radius;
                float markerY = cy + (float) Math.sin(angle) * radius;
                canvas.drawCircle(markerX, markerY, strokeWidth * 0.3f, markerPaint);
            }
        }
    }

    @Override
    protected void onDetachedFromWindow() {
        cancelAnimation();
        super.onDetachedFromWindow();
    }
}
