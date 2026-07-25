#pragma once
#include <memory>
#include "graphics/IRenderBackend.h"

class RenderBackendFactory {
public:
    static std::unique_ptr<IRenderBackend> create(RenderBackendType type);
};
