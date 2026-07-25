# Jaga semua method native JNI agar tidak di-strip/di-obfuscate R8
-keepclasseswithmembernames class * {
    native <methods>;
}
-keep class com.accr.msvp.NativeBridge { *; }
