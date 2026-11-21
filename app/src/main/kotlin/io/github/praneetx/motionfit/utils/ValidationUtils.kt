package io.github.praneetx.motionfit.utils

/**
 * Input validation helpers shared by every form in the app.
 *
 * Each parser returns a [ParsedInt] that either holds a valid value or a
 * specific [ValidationError]. Activities map the error to a friendly message
 * so the user always knows exactly what went wrong.
 */
object ValidationUtils {

    /** Why a piece of text was rejected. */
    enum class ValidationError {
        NONE,
        EMPTY,
        NOT_A_NUMBER,
        NEGATIVE,
        ZERO_NOT_ALLOWED,
        TOO_LARGE,
    }

    /** Result of parsing one text field. */
    class ParsedInt internal constructor(
        @JvmField val value: Int,
        @JvmField val error: ValidationError,
    ) {
        fun isValid(): Boolean = error == ValidationError.NONE
    }

    // Practical upper bounds so absurd values can never be stored.
    const val MAX_STEPS = 1_000_000
    const val MAX_MINUTES = 24 * 60
    const val MAX_STEP_GOAL = 1_000_000
    const val MAX_MINUTES_GOAL = 24 * 60

    /**
     * Parses a whole number that must be zero or greater (used for step totals,
     * where 0 is a valid value).
     */
    @JvmStatic
    fun parseNonNegative(raw: String?, max: Int): ParsedInt {
        val text = raw?.trim().orEmpty()
        if (text.isEmpty()) {
            return invalid(ValidationError.EMPTY)
        }
        if (text[0] == '-') {
            // Explicitly detect negatives so the user gets a clear message.
            val digits = text.substring(1)
            return invalid(if (isAllDigits(digits)) ValidationError.NEGATIVE else ValidationError.NOT_A_NUMBER)
        }
        if (!isAllDigits(text)) {
            return invalid(ValidationError.NOT_A_NUMBER)
        }
        val value = try {
            Integer.parseInt(text)
        } catch (e: NumberFormatException) {
            return invalid(ValidationError.TOO_LARGE)
        }
        if (value > max) {
            return invalid(ValidationError.TOO_LARGE)
        }
        return ParsedInt(value, ValidationError.NONE)
    }

    /**
     * Parses a whole number that must be strictly greater than zero (durations
     * and goals). Zero is rejected with [ValidationError.ZERO_NOT_ALLOWED].
     */
    @JvmStatic
    fun parsePositive(raw: String?, max: Int): ParsedInt {
        val parsed = parseNonNegative(raw, max)
        if (!parsed.isValid()) {
            return parsed
        }
        if (parsed.value == 0) {
            return invalid(ValidationError.ZERO_NOT_ALLOWED)
        }
        return parsed
    }

    private fun invalid(error: ValidationError): ParsedInt = ParsedInt(0, error)

    private fun isAllDigits(text: String): Boolean {
        if (text.isEmpty()) {
            return false
        }
        // Manual loop instead of a regex keeps this cheap and easy to read.
        for (character in text) {
            if (!Character.isDigit(character)) {
                return false
            }
        }
        return true
    }
}
