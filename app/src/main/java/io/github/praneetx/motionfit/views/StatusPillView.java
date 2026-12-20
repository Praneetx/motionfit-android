package io.github.praneetx.motionfit.views;

import android.content.Context;
import android.content.res.ColorStateList;
import android.graphics.PorterDuff;
import android.util.AttributeSet;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;

import androidx.annotation.Nullable;
import androidx.core.content.res.ResourcesCompat;

import io.github.praneetx.motionfit.R;

/**
 * Compact status pill (Night Track): 16% tone fill, 30% tone border, stadium
 * shape, an 8dp dot (or 14dp icon) and a 12sp semibold label in the tone.
 * The label always spells out the state so colour is never the only signal.
 */
public class StatusPillView extends LinearLayout {

    public static final int TONE_MIST = 0;
    public static final int TONE_MINT = 1;
    public static final int TONE_AMBER = 2;
    public static final int TONE_YELLOW = 3;
    public static final int TONE_RED = 4;

    private View dotView;
    private ImageView iconView;
    private TextView labelView;

    public StatusPillView(Context context) {
        this(context, null);
    }

    public StatusPillView(Context context, @Nullable AttributeSet attrs) {
        this(context, attrs, 0);
    }

    public StatusPillView(Context context, @Nullable AttributeSet attrs, int defStyleAttr) {
        super(context, attrs, defStyleAttr);
        init(context);
    }

    private void init(Context context) {
        setOrientation(HORIZONTAL);
        setGravity(Gravity.CENTER_VERTICAL);
        int padH = dp(context, 12);
        int padV = dp(context, 4);
        setPadding(padH, padV, padH, padV);
        setBackgroundResource(R.drawable.bg_pill_mist);

        int dotSize = dp(context, 8);
        dotView = new View(context);
        dotView.setBackgroundResource(R.drawable.bg_dot_mist);
        LayoutParams dotParams = new LayoutParams(dotSize, dotSize);
        addView(dotView, dotParams);

        int iconSize = dp(context, 14);
        iconView = new ImageView(context);
        iconView.setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_NO);
        iconView.setVisibility(GONE);
        LayoutParams iconParams = new LayoutParams(iconSize, iconSize);
        addView(iconView, iconParams);

        labelView = new TextView(context);
        labelView.setSingleLine(true);
        labelView.setEllipsize(android.text.TextUtils.TruncateAt.END);
        labelView.setIncludeFontPadding(false);
        labelView.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12);
        labelView.setTypeface(ResourcesCompat.getFont(context, R.font.inter_semibold));
        labelView.setTextColor(context.getColor(R.color.mist));
        LayoutParams labelParams = new LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        labelParams.setMarginStart(dp(context, 8));
        addView(labelView, labelParams);
    }

    public void setPill(CharSequence label, int tone) {
        setPill(label, tone, 0);
    }

    /** @param iconRes optional 24dp vector icon; 0 falls back to the tone dot. */
    public void setPill(CharSequence label, int tone, int iconRes) {
        int bgRes;
        int dotRes;
        int colorRes;
        switch (tone) {
            case TONE_MINT:
                bgRes = R.drawable.bg_pill_mint;
                dotRes = R.drawable.bg_dot_mint;
                colorRes = R.color.signal_mint;
                break;
            case TONE_AMBER:
                bgRes = R.drawable.bg_pill_amber;
                dotRes = R.drawable.bg_dot_amber;
                colorRes = R.color.accent;
                break;
            case TONE_YELLOW:
                bgRes = R.drawable.bg_pill_yellow;
                dotRes = R.drawable.bg_dot_yellow;
                colorRes = R.color.caution_yellow;
                break;
            case TONE_RED:
                bgRes = R.drawable.bg_pill_red;
                dotRes = R.drawable.bg_dot_red;
                colorRes = R.color.false_start_red;
                break;
            case TONE_MIST:
            default:
                bgRes = R.drawable.bg_pill_mist;
                dotRes = R.drawable.bg_dot_mist;
                colorRes = R.color.mist;
                break;
        }
        int color = getContext().getColor(colorRes);
        setBackgroundResource(bgRes);
        if (iconRes != 0) {
            dotView.setVisibility(GONE);
            iconView.setVisibility(VISIBLE);
            iconView.setImageResource(iconRes);
            iconView.setImageTintList(ColorStateList.valueOf(color));
            iconView.setImageTintMode(PorterDuff.Mode.SRC_IN);
        } else {
            iconView.setVisibility(GONE);
            dotView.setVisibility(VISIBLE);
            dotView.setBackgroundResource(dotRes);
        }
        labelView.setText(label);
        labelView.setTextColor(color);
        if (label != null) {
            setContentDescription(label);
        }
    }

    private static int dp(Context context, int value) {
        return Math.round(value * context.getResources().getDisplayMetrics().density);
    }
}
