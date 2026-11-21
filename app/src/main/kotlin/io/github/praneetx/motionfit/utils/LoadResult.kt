package io.github.praneetx.motionfit.utils

/**
 * A small success/data/error wrapper for read operations.
 *
 * Screens use this to distinguish a real empty result from a failed load.
 * It deliberately carries no Android types so it can be unit-tested on the JVM.
 */
class LoadResult<out T> private constructor(
    private val success: Boolean,
    val data: T?,
    val errorMessage: String?,
) {

    fun isSuccess(): Boolean = success

    companion object {
        @JvmStatic
        fun <T> success(data: T): LoadResult<T> = LoadResult(true, data, null)

        @JvmStatic
        fun <T> error(message: String?): LoadResult<T> = LoadResult(false, null, message)
    }
}
