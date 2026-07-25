#include "RenderBackendFactory.h"
#include "GLBackend.h"
#include <android/log.h>

#define LOG_TAG "MSVPRenderFactory"
#define LOGW(...) __android_log_print(ANDROID_LOG_WARN, LOG_TAG, __VA_ARGS__)

std::unique_ptr<IRenderBackend> RenderBackendFactory::create(RenderBackendType type) {
    switch (type) {
        case RenderBackendType::OPENGL_ES:
            return std::make_unique<GLBackend>();
        case RenderBackendType::VULKAN:
        case RenderBackendType::SKIA_VK:
        case RenderBackendType::SKIA_GL:
        case RenderBackendType::ANGLE:
            LOGW("Backend %d belum diimplementasikan — fallback ke OPENGL_ES.",
                 static_cast<int>(type));
            return std::make_unique<GLBackend>();
    }
    return nullptr;
}
