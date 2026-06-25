package expo.modules.aliyunpush

import android.os.Bundle
import android.os.Parcelable
import java.io.Serializable

@Suppress("DEPRECATION")
fun Bundle.toMap(): Map<String, Any?> {
    val map = mutableMapOf<String, Any?>()

    for (key in keySet()) {
        val value = get(key)
        map[key] = when (value) {
            // 基本类型
            is String, is Int, is Long, is Double, is Boolean, is Float -> value

            // 数组
            is IntArray -> value.toList()
            is LongArray -> value.toList()
            is DoubleArray -> value.toList()
            is FloatArray -> value.toList()
            is BooleanArray -> value.toList()

            // Bundle 嵌套
            is Bundle -> value.toMap()

            // List / ArrayList
            is ArrayList<*> -> value.map { item ->
                if (item is Bundle) item.toMap() else item
            }

            // Parcelable / Serializable（根据需要处理）
            is Parcelable, is Serializable -> value  // 简单处理，复杂对象可能需要额外转换

            // 其他可序列化对象
            else -> value?.toString()  // 兜底，转字符串或自定义处理
        }
    }
    return map
}

fun Throwable.toMap(): Map<String, String?> {
    return mapOf("message" to message, "cause" to cause?.message)
}