#pragma once
#include <android/native_window.h>
#include "graphics/RenderBackendType.h"

class IRenderBackend {
public:
    virtual ~IRenderBackend() = default;
    virtual bool init(ANativeWindow* window) = 0;
    virtual void resize(int width, int height) = 0;
    virtual void renderFrame() = 0;
    virtual void shutdown() = 0;
    virtual RenderBackendType type() const = 0;
};
