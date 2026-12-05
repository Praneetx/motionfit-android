package io.github.praneetx.motionfit.activities;

import android.view.View;
import android.view.ViewGroup;

import androidx.appcompat.app.AppCompatActivity;

import io.github.praneetx.motionfit.R;
import io.github.praneetx.motionfit.utils.EdgeToEdge;

/**
 * Applies edge-to-edge insets after every content view is installed, so the
 * existing XML screens remain usable when targetSdk 36 enforces edge-to-edge.
 */
public abstract class BaseActivity extends AppCompatActivity {

    private View insetsRoot;

    @Override
    public void setContentView(int layoutResID) {
        super.setContentView(layoutResID);
        installEdgeToEdge();
    }

    @Override
    public void setContentView(View view) {
        super.setContentView(view);
        installEdgeToEdge();
    }

    @Override
    public void setContentView(View view, ViewGroup.LayoutParams params) {
        super.setContentView(view, params);
        installEdgeToEdge();
    }

    private void installEdgeToEdge() {
        View content = findViewById(android.R.id.content);
        if (!(content instanceof ViewGroup)) {
            return;
        }
        ViewGroup group = (ViewGroup) content;
        if (group.getChildCount() == 0) {
            return;
        }
        View root = group.getChildAt(0);
        if (root == insetsRoot) {
            return;
        }
        insetsRoot = root;
        // The floating nav lives only in the Compose host now.
        EdgeToEdge.apply(this, root, false);
    }
}
