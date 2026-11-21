package io.github.praneetx.motionfit.utils;

import android.app.Activity;
import android.graphics.Color;
import android.os.Build;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.widget.ScrollView;

import androidx.annotation.NonNull;
import androidx.core.graphics.Insets;
import androidx.core.view.ViewCompat;
import androidx.core.view.WindowCompat;
import androidx.core.view.WindowInsetsCompat;
import androidx.core.view.WindowInsetsControllerCompat;
import androidx.recyclerview.widget.RecyclerView;

import java.util.ArrayList;
import java.util.List;

/**
 * Applies edge-to-edge in the pre-Compose screens.
 *
 * <p>Apps targeting API 35+ are forced edge-to-edge, so the status and
 * navigation bars are transparent and the content must keep itself clear of
 * them. The screen root is padded by the status bar/cutout and, on screens
 * without the floating nav, by the navigation bar (or IME). Screens with the
 * floating nav leave the bottom to {@code FloatingNavView}, which already adds
 * the navigation inset to its margin; their scroll containers get an extra
 * bottom padding so the last card can scroll clear of the pill.</p>
 */
public final class EdgeToEdge {

    private EdgeToEdge() {
        // Utility class: never instantiate.
    }

    public static void apply(@NonNull Activity activity, @NonNull View root,
                             boolean hasFloatingNav) {
        Window window = activity.getWindow();
        WindowCompat.setDecorFitsSystemWindows(window, false);

        WindowInsetsControllerCompat controller =
                WindowCompat.getInsetsController(window, root);
        controller.setAppearanceLightStatusBars(true);
        controller.setAppearanceLightNavigationBars(true);

        // Edge-to-edge is enforced from API 35; older versions need the
        // transparent bar colours set explicitly.
        if (Build.VERSION.SDK_INT < 35) {
            window.setStatusBarColor(Color.TRANSPARENT);
            window.setNavigationBarColor(Color.TRANSPARENT);
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            window.setNavigationBarContrastEnforced(false);
        }

        int baseLeft = root.getPaddingLeft();
        int baseTop = root.getPaddingTop();
        int baseRight = root.getPaddingRight();
        int baseBottom = root.getPaddingBottom();

        List<View> scrollables = new ArrayList<>();
        collectScrollables(root, scrollables);
        int[] scrollBottomPadding = new int[scrollables.size()];
        for (int i = 0; i < scrollables.size(); i++) {
            scrollBottomPadding[i] = scrollables.get(i).getPaddingBottom();
        }

        ViewCompat.setOnApplyWindowInsetsListener(root, (view, windowInsets) -> {
            Insets bars = windowInsets.getInsets(
                    WindowInsetsCompat.Type.systemBars()
                            | WindowInsetsCompat.Type.displayCutout());
            Insets ime = windowInsets.getInsets(WindowInsetsCompat.Type.ime());
            int bottomInset = Math.max(bars.bottom, ime.bottom);

            view.setPadding(
                    baseLeft + bars.left,
                    baseTop + bars.top,
                    baseRight + bars.right,
                    baseBottom + (hasFloatingNav ? 0 : bottomInset));

            if (hasFloatingNav) {
                for (int i = 0; i < scrollables.size(); i++) {
                    View scrollable = scrollables.get(i);
                    scrollable.setPadding(
                            scrollable.getPaddingLeft(),
                            scrollable.getPaddingTop(),
                            scrollable.getPaddingRight(),
                            scrollBottomPadding[i] + bars.bottom);
                }
            }
            // Not consumed: FloatingNavView still receives the bottom inset.
            return windowInsets;
        });
        ViewCompat.requestApplyInsets(root);
    }

    private static void collectScrollables(View view, List<View> out) {
        if (view instanceof ScrollView || view instanceof RecyclerView) {
            out.add(view);
            return;
        }
        if (view instanceof ViewGroup) {
            ViewGroup group = (ViewGroup) view;
            for (int i = 0; i < group.getChildCount(); i++) {
                collectScrollables(group.getChildAt(i), out);
            }
        }
    }
}
