#pragma once
#include <EGL/egl.h>
#include <GLES3/gl3.h>
#include "graphics/IRenderBackend.h"

class GLBackend : public IRenderBackend {
public:
    bool init(ANativeWindow* window) override;
    void resize(int width, int height) override;
    void renderFrame() override;
    void shutdown() override;
    RenderBackendType type() const override { return RenderBackendType::OPENGL_ES; }

private:
    bool createContext(ANativeWindow* window);
    void destroyContext();

    EGLDisplay display_ = EGL_NO_DISPLAY;
    EGLSurface surface_ = EGL_NO_SURFACE;
    EGLContext context_ = EGL_NO_CONTEXT;
    EGLint width_ = 0;
    EGLint height_ = 0;
    float clearHue_ = 0.0f; // test-pattern; dilepas saat pipeline decoder masuk
};
