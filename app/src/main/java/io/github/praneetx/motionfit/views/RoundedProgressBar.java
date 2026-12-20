package io.github.praneetx.motionfit.views;

import android.animation.ValueAnimator;
import android.content.Context;
import android.content.res.TypedArray;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.RectF;
import android.provider.Settings;
import android.util.AttributeSet;
import android.view.animation.DecelerateInterpolator;
import android.widget.ProgressBar;

import androidx.annotation.Nullable;

import io.github.praneetx.motionfit.R;

/**
 * Rounded goal progress bar (Night Track). Tracks fill at full height with
 * pill-shaped ends; the filled width is clamped to the track even when the
 * goal is exceeded. Extends {@link ProgressBar} so existing fields keep working.
 */
public class RoundedProgressBar extends ProgressBar {

    private final Paint trackPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint barPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final RectF rect = new RectF();

    /** Currently drawn fraction (0..1); animates toward getProgress()/max. */
    private float shownFraction;
    private ValueAnimator animator;

    public RoundedProgressBar(Context context) {
        super(context);
        init(context, null);
    }

    public RoundedProgressBar(Context context, @Nullable AttributeSet attrs) {
        super(context, attrs);
        init(context, attrs);
    }

    public RoundedProgressBar(Context context, @Nullable AttributeSet attrs, int defStyleAttr) {
        super(context, attrs, defStyleAttr);
        init(context, attrs);
    }

    private void init(Context context, @Nullable AttributeSet attrs) {
        int barColor = context.getColor(R.color.accent);
        int trackColor = context.getColor(R.color.slate_top);
        if (attrs != null) {
            TypedArray a = context.obtainStyledAttributes(attrs, R.styleable.RoundedProgressBar);
            try {
                barColor = a.getColor(R.styleable.RoundedProgressBar_barColor, barColor);
                trackColor = a.getColor(R.styleable.RoundedProgressBar_trackColor, trackColor);
            } finally {
                a.recycle();
            }
        }
        trackPaint.setColor(trackColor);
        barPaint.setColor(barColor);
        setMax(100);
        setIndeterminate(false);
        setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_NO);
    }

    @Override
    public synchronized void setProgress(int progress) {
        super.setProgress(progress);
        if (trackPaint == null) {
            // Called from the ProgressBar super constructor before fields exist.
            return;
        }
        float target = Math.max(0f, Math.min(1f, progress / (float) Math.max(1, getMax())));
        cancelAnimation();
        if (isReduceMotion() || shownFraction == 0f) {
            shownFraction = target;
            invalidate();
            return;
        }
        animator = ValueAnimator.ofFloat(shownFraction, target);
        animator.setDuration(420L);
        animator.setInterpolator(new DecelerateInterpolator());
        animator.addUpdateListener(animation -> {
            shownFraction = (float) animation.getAnimatedValue();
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
        float width = getWidth();
        float height = getHeight();
        if (width <= 0f || height <= 0f) {
            return;
        }
        float radius = height / 2f;
        rect.set(0f, 0f, width, height);
        canvas.drawRoundRect(rect, radius, radius, trackPaint);

        float filled = width * Math.max(0f, Math.min(1f, shownFraction));
        if (filled > 0f) {
            rect.set(0f, 0f, filled, height);
            canvas.drawRoundRect(rect, radius, radius, barPaint);
        }
    }

    @Override
    protected void onDetachedFromWindow() {
        cancelAnimation();
        super.onDetachedFromWindow();
    }
}
