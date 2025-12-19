# Ignorar las clases de los modelos que NO estamos usando para que no de error al compilar
-dontwarn com.google.android.gms.internal.mlkit_vision_text_common.**
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
-dontwarn com.google.mlkit.vision.text.devanagari.**

# Reglas para corregir el error de uCrop / image_cropper
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }
-dontwarn okhttp3.**
-dontwarn com.yalantis.ucrop.**

# Reglas generales para que R8 no rompa las librerías de Google
-keep class com.google.android.gms.** { *; }
-keep class com.google.mlkit.** { *; }