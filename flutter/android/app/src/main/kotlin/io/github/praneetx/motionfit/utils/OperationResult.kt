package io.github.praneetx.motionfit.utils

/**
 * Small result object returned by repository write operations. It lets an
 * Activity show a friendly message without ever letting a database exception
 * crash the app.
 */
class OperationResult private constructor(
    private val success: Boolean,
    val message: String?,
) {

    fun isSuccess(): Boolean = success

    companion object {
        @JvmStatic
        fun ok(): OperationResult = OperationResult(true, null)

        @JvmStatic
        fun ok(message: String): OperationResult = OperationResult(true, message)

        @JvmStatic
        fun error(message: String?): OperationResult = OperationResult(false, message)
    }
}
