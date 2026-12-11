package com.dustn06.basiccalculator;

import android.app.Activity;
import android.app.AlertDialog;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

public final class MainActivity extends Activity {
    static {
        System.loadLibrary("calculator_engine");
    }

    private static final int SHELL = Color.rgb(31, 32, 35);
    private static final int KEY = Color.rgb(49, 50, 54);
    private static final int DISPLAY = Color.rgb(190, 211, 190);
    private static final int GOLD = Color.rgb(238, 204, 112);

    private final StringBuilder expression = new StringBuilder();
    private final List<String> history = new ArrayList<>();
    private TextView statusView;
    private TextView expressionView;
    private TextView resultView;
    private LinearLayout display;
    private int cursor;
    private int historyIndex = -1;
    private boolean degreeMode = true;
    private boolean shiftMode;
    private String previousAnswer = "0";

    private native double calculateNative(String expression, boolean degreeMode);

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        getWindow().setStatusBarColor(Color.rgb(16, 17, 19));
        getWindow().setNavigationBarColor(Color.rgb(16, 17, 19));
        setContentView(createCalculator());
        updateDisplay();
    }

    private View createCalculator() {
        ScrollView scroll = new ScrollView(this);
        scroll.setFillViewport(true);
        scroll.setBackgroundColor(Color.rgb(16, 17, 19));

        LinearLayout shell = new LinearLayout(this);
        shell.setOrientation(LinearLayout.VERTICAL);
        shell.setPadding(dp(14), dp(12), dp(14), dp(14));
        shell.setBackground(round(SHELL, 34, Color.rgb(84, 85, 88), 2));
        ScrollView.LayoutParams shellParams = new ScrollView.LayoutParams(
                Math.min(getResources().getDisplayMetrics().widthPixels - dp(24), dp(460)),
                ScrollView.LayoutParams.WRAP_CONTENT);
        shellParams.gravity = Gravity.CENTER_HORIZONTAL;
        shell.setLayoutParams(shellParams);

        TextView brand = text("STUDY CALCULATOR", 15, Color.LTGRAY, true);
        brand.setPadding(dp(5), dp(4), 0, 0);
        shell.addView(brand);
        TextView model = text("SCIENTIFIC • VIRTUAL EDITION", 9, Color.GRAY, false);
        model.setPadding(dp(5), 0, 0, dp(8));
        shell.addView(model);

        display = new LinearLayout(this);
        display.setOrientation(LinearLayout.VERTICAL);
        display.setPadding(dp(10), dp(8), dp(10), dp(9));
        display.setBackground(round(DISPLAY, 8, Color.rgb(102, 122, 103), 1));
        LinearLayout.LayoutParams displayParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, dp(142));
        displayParams.setMargins(dp(2), dp(2), dp(2), dp(10));
        shell.addView(display, displayParams);

        statusView = text("CALCULATE                    DEG", 11, Color.rgb(35, 55, 39), true);
        display.addView(statusView);
        TextView menu = text("CALCULATOR          SCIENTIFIC", 9,
                Color.rgb(55, 73, 57), false);
        menu.setPadding(0, dp(5), 0, dp(7));
        display.addView(menu);

        expressionView = text("", 18, Color.rgb(37, 51, 40), false);
        expressionView.setGravity(Gravity.END | Gravity.CENTER_VERTICAL);
        display.addView(expressionView, new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, 0, 1));
        resultView = text("0", 30, Color.rgb(25, 39, 28), true);
        resultView.setGravity(Gravity.END | Gravity.CENTER_VERTICAL);
        display.addView(resultView, new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, dp(42)));

        addNavigationRow(shell);
        addFunctionRow(shell);
        addKeyRow(shell, new Key[]{
                key("sin", "sin⁻¹", "sin(", "asin(", KEY),
                key("cos", "cos⁻¹", "cos(", "acos(", KEY),
                key("tan", "tan⁻¹", "tan(", "atan(", KEY),
                key("log", "10ˣ", "log(", "10^(", KEY),
                key("ln", "eˣ", "ln(", "e^(", KEY)
        });
        addKeyRow(shell, new Key[]{
                key("√", "∛", "sqrt(", "cbrt(", KEY),
                key("x²", "x³", "^2", "^3", KEY),
                key("xʸ", "x⁻¹", "^", "^-1", KEY),
                key("!", "", "!", null, KEY),
                key("(", "", "(", null, KEY),
                key(")", "", ")", null, KEY)
        });
        addKeyRow(shell, new Key[]{
                key("7", "", "7", null, KEY),
                key("8", "", "8", null, KEY),
                key("9", "", "9", null, KEY),
                key("DEL", "", "DEL", null, Color.rgb(74, 76, 80)),
                key("AC", "", "AC", null, Color.rgb(74, 76, 80))
        });
        addKeyRow(shell, new Key[]{
                key("4", "", "4", null, KEY),
                key("5", "", "5", null, KEY),
                key("6", "", "6", null, KEY),
                key("×", "", "*", null, KEY),
                key("÷", "", "/", null, KEY)
        });
        addKeyRow(shell, new Key[]{
                key("1", "", "1", null, KEY),
                key("2", "", "2", null, KEY),
                key("3", "", "3", null, KEY),
                key("+", "", "+", null, KEY),
                key("−", "", "-", null, KEY)
        });
        addKeyRow(shell, new Key[]{
                key("0", "", "0", null, KEY),
                key(".", "", ".", null, KEY),
                key("π", "e", "pi", "e", KEY),
                key("Ans", "", "ANS", null, KEY),
                key("EXE", "", "EXE", null, Color.rgb(84, 86, 91))
        });

        TextView hint = text("Tap the physical-style keys to enter and evaluate expressions.",
                10, Color.LTGRAY, false);
        hint.setGravity(Gravity.CENTER);
        hint.setPadding(0, dp(9), 0, 0);
        shell.addView(hint);

        scroll.addView(shell);
        return scroll;
    }

    private void addNavigationRow(LinearLayout parent) {
        addKeyRow(parent, new Key[]{
                key("SET", "", "SETTINGS", null, KEY),
                key("HOME", "", "HOME", null, KEY),
                key("◀", "", "LEFT", null, KEY),
                key("▲", "", "UP", null, KEY),
                key("▼", "", "DOWN", null, KEY),
                key("▶", "", "RIGHT", null, KEY)
        });
    }

    private void addFunctionRow(LinearLayout parent) {
        addKeyRow(parent, new Key[]{
                key("SHIFT", "", "SHIFT", null, Color.rgb(151, 131, 77)),
                key("ALPHA", "", "ALPHA", null, KEY),
                key("FUNC", "", "FUNCTION", null, KEY),
                key("CAT", "", "CATALOG", null, KEY),
                key("TOOLS", "", "TOOLS", null, KEY),
                key("abs", "", "abs(", null, KEY)
        });
    }

    private void addKeyRow(LinearLayout parent, Key[] keys) {
        LinearLayout row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        LinearLayout.LayoutParams rowParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, dp(51));
        rowParams.setMargins(0, dp(1), 0, dp(1));
        parent.addView(row, rowParams);

        for (Key key : keys) {
            LinearLayout button = new LinearLayout(this);
            button.setOrientation(LinearLayout.VERTICAL);
            button.setGravity(Gravity.CENTER);
            button.setPadding(dp(2), dp(2), dp(2), dp(2));
            button.setBackground(round(key.color, 22, Color.rgb(19, 20, 22), 1));
            LinearLayout.LayoutParams buttonParams = new LinearLayout.LayoutParams(
                    0, LinearLayout.LayoutParams.MATCH_PARENT, 1);
            buttonParams.setMargins(dp(2), dp(2), dp(2), dp(2));
            row.addView(button, buttonParams);

            if (!key.secondary.isEmpty()) {
                TextView secondary = text(key.secondary, 8, GOLD, false);
                secondary.setGravity(Gravity.CENTER);
                button.addView(secondary, new LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.MATCH_PARENT, 0, 0.7f));
            }
            TextView primary = text(key.label, key.label.length() > 4 ? 10 : 16,
                    Color.WHITE, true);
            primary.setGravity(Gravity.CENTER);
            button.addView(primary, new LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT, 0,
                    key.secondary.isEmpty() ? 1 : 1.3f));
            button.setContentDescription(key.label);
            button.setOnClickListener(view -> press(key));
        }
    }

    private void press(Key key) {
        switch (key.action) {
            case "SHIFT":
                shiftMode = !shiftMode;
                updateDisplay();
                return;
            case "SETTINGS":
                showAngleModeDialog();
                return;
            case "HOME":
                showHomeMenu();
                return;
            case "FUNCTION":
                showFunctionList();
                return;
            case "CATALOG":
            case "TOOLS":
                showFunctionList();
                return;
            case "LEFT":
                cursor = Math.max(0, cursor - 1);
                updateDisplay();
                return;
            case "RIGHT":
                cursor = Math.min(expression.length(), cursor + 1);
                updateDisplay();
                return;
            case "UP":
                recallHistory(-1);
                return;
            case "DOWN":
                recallHistory(1);
                return;
            case "DEL":
                deletePrevious();
                return;
            case "AC":
                expression.setLength(0);
                cursor = 0;
                resultView.setText("0");
                updateDisplay();
                return;
            case "EXE":
                evaluate();
                return;
            case "ANS":
                insert(previousAnswer);
                return;
            case "ALPHA":
                Toast.makeText(this, "Use π and Ans for supported constants.",
                        Toast.LENGTH_SHORT).show();
                return;
            default:
                String token = shiftMode && key.shifted != null
                        ? key.shifted : key.action;
                shiftMode = false;
                insert(token);
        }
    }

    private void insert(String token) {
        expression.insert(cursor, token);
        cursor += token.length();
        resultView.setText("");
        updateDisplay();
    }

    private void deletePrevious() {
        if (cursor == 0) return;
        int start = cursor - 1;
        if (expression.charAt(start) == '(') {
            int nameStart = start;
            while (nameStart > 0 && Character.isLetter(expression.charAt(nameStart - 1))) {
                nameStart--;
            }
            if (nameStart < start) start = nameStart;
        } else if (Character.isLetter(expression.charAt(start))) {
            while (start > 0 && Character.isLetter(expression.charAt(start - 1))) {
                start--;
            }
        }
        expression.delete(start, cursor);
        cursor = start;
        resultView.setText("");
        updateDisplay();
    }

    private void evaluate() {
        if (expression.length() == 0) return;
        String input = expression.toString()
                .replace("×", "*")
                .replace("÷", "/")
                .replace("−", "-")
                .replace("π", "pi")
                .replace("√(", "sqrt(");
        try {
            double value = calculateNative(input, degreeMode);
            previousAnswer = format(value);
            resultView.setText(previousAnswer);
            history.add(0, expression + " = " + previousAnswer);
            if (history.size() > 50) history.remove(history.size() - 1);
            historyIndex = -1;
        } catch (IllegalArgumentException error) {
            resultView.setText("Syntax error");
            Toast.makeText(this, error.getMessage(), Toast.LENGTH_SHORT).show();
        }
        updateDisplay();
    }

    private void updateDisplay() {
        if (statusView == null || expressionView == null) return;
        String angle = degreeMode ? "DEG" : "RAD";
        String shift = shiftMode ? "SHIFT" : "CALCULATE";
        statusView.setText(String.format(Locale.getDefault(), "%s                 %s",
                shift, angle));
        expressionView.setText(expression.substring(0, cursor) + "▏"
                + expression.substring(cursor));
    }

    private void showAngleModeDialog() {
        String[] options = {"Degrees (DEG)", "Radians (RAD)"};
        new AlertDialog.Builder(this)
                .setTitle("Angle unit")
                .setSingleChoiceItems(options, degreeMode ? 0 : 1, (dialog, which) -> {
                    degreeMode = which == 0;
                    dialog.dismiss();
                    updateDisplay();
                })
                .setNegativeButton("Cancel", null)
                .show();
    }

    private void showHomeMenu() {
        new AlertDialog.Builder(this)
                .setTitle("Calculator menu")
                .setItems(new String[]{"Calculate", "Settings", "History"}, (dialog, which) -> {
                    if (which == 1) {
                        showAngleModeDialog();
                    } else if (which == 2) {
                        showHistory();
                    }
                })
                .show();
    }

    private void showFunctionList() {
        new AlertDialog.Builder(this)
                .setTitle("Available functions")
                .setMessage("sin, cos, tan, asin, acos, atan, ln, log, sqrt, abs, "
                        + "powers, factorial, π, e, and Ans")
                .setPositiveButton("OK", null)
                .show();
    }

    private void showHistory() {
        if (history.isEmpty()) {
            Toast.makeText(this, "No calculations yet", Toast.LENGTH_SHORT).show();
            return;
        }
        new AlertDialog.Builder(this)
                .setTitle("History")
                .setItems(history.toArray(new String[0]), (dialog, which) -> {
                    String record = history.get(which);
                    int separator = record.lastIndexOf(" = ");
                    expression.setLength(0);
                    expression.append(record, 0, separator);
                    cursor = expression.length();
                    resultView.setText(record.substring(separator + 3));
                    updateDisplay();
                })
                .setNegativeButton("Close", null)
                .show();
    }

    private void recallHistory(int index) {
        if (history.isEmpty()) return;
        if (index < 0) {
            historyIndex = Math.min(historyIndex + 1, history.size() - 1);
        } else {
            historyIndex = Math.max(historyIndex - 1, 0);
        }
        String record = history.get(historyIndex);
        int separator = record.lastIndexOf(" = ");
        expression.setLength(0);
        expression.append(record, 0, separator);
        cursor = expression.length();
        resultView.setText(record.substring(separator + 3));
        updateDisplay();
    }

    private TextView text(String value, int sizeSp, int color, boolean bold) {
        TextView view = new TextView(this);
        view.setText(value);
        view.setTextColor(color);
        view.setTextSize(sizeSp);
        view.setGravity(Gravity.CENTER_VERTICAL);
        view.setTypeface(bold ? Typeface.DEFAULT_BOLD : Typeface.DEFAULT);
        return view;
    }

    private GradientDrawable round(int color, int radiusDp, int strokeColor, int strokeDp) {
        GradientDrawable drawable = new GradientDrawable();
        drawable.setColor(color);
        drawable.setCornerRadius(dp(radiusDp));
        drawable.setStroke(dp(strokeDp), strokeColor);
        return drawable;
    }

    private int dp(float value) {
        return Math.round(value * getResources().getDisplayMetrics().density);
    }

    private static String format(double value) {
        if (value == 0) return "0";
        if (Math.abs(value) >= 1e12 || Math.abs(value) < 1e-8) {
            return String.format(Locale.US, "%.8e", value);
        }
        return String.format(Locale.US, "%.10f", value)
                .replaceAll("0+$", "")
                .replaceAll("\\.$", "");
    }

    private static Key key(String label, String secondary, String action,
                           String shifted, int color) {
        return new Key(label, secondary, action, shifted, color);
    }

    private static final class Key {
        final String label;
        final String secondary;
        final String action;
        final String shifted;
        final int color;

        Key(String label, String secondary, String action, String shifted, int color) {
            this.label = label;
            this.secondary = secondary;
            this.action = action;
            this.shifted = shifted;
            this.color = color;
        }
    }
}
