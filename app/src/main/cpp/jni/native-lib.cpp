#include <jni.h>
#include <android/log.h>
#include <android/native_window_jni.h>
#include <memory>
#include "render/RenderBackendFactory.h"

#define LOG_TAG "MSVPEngine"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)

static std::unique_ptr<IRenderBackend> g_renderBackend;
static ANativeWindow* g_window = nullptr;

extern "C" JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM* vm, void* reserved) {
    LOGI("MSV Player native engine loaded. RIFE_ENABLED=%d, HW_ACCEL_FULL=%d",
         MSVP_RIFE_ENABLED, MSVP_HW_ACCEL_FULL);
    return JNI_VERSION_1_6;
}

extern "C" JNIEXPORT jboolean JNICALL
Java_com_accr_msvp_NativeBridge_isRifeEnabled(JNIEnv*, jobject) {
    return MSVP_RIFE_ENABLED ? JNI_TRUE : JNI_FALSE;
}

extern "C" JNIEXPORT void JNICALL
Java_com_accr_msvp_NativeBridge_nativeSurfaceCreated(JNIEnv* env, jobject, jobject surface) {
    g_window = ANativeWindow_fromSurface(env, surface);
    g_renderBackend = RenderBackendFactory::create(RenderBackendType::OPENGL_ES);
    if (!g_renderBackend->init(g_window)) {
        LOGI("Gagal inisialisasi render backend");
    }
}

extern "C" JNIEXPORT void JNICALL
Java_com_accr_msvp_NativeBridge_nativeSurfaceChanged(JNIEnv*, jobject, jint width, jint height) {
    if (g_renderBackend) g_renderBackend->resize(width, height);
}

extern "C" JNIEXPORT void JNICALL
Java_com_accr_msvp_NativeBridge_nativeSurfaceDestroyed(JNIEnv*, jobject) {
    if (g_renderBackend) {
        g_renderBackend->shutdown();
        g_renderBackend.reset();
    }
    if (g_window) {
        ANativeWindow_release(g_window);
        g_window = nullptr;
    }
}

extern "C" JNIEXPORT void JNICALL
Java_com_accr_msvp_NativeBridge_nativeRenderFrame(JNIEnv*, jobject) {
    if (g_renderBackend) g_renderBackend->renderFrame();
}
