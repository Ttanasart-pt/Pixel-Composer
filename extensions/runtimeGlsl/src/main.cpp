// Cross-platform OpenGL GLSL rendering for GameMaker
#include <stdint.h>
#include <string>
#include <cstring>
#include <cstdarg>
#include <vector>
#include <GL/glew.h>

// Platform-specific exports
#if defined(_WIN32)
    #define GLSL_EXPORT extern "C" __declspec(dllexport)
#else
    #define GLSL_EXPORT extern "C"
#endif

// Platform detection and includes
#ifdef _WIN32
    #include <windows.h>
    #include <GL/wglext.h>
    
    struct GLContext {
        HDC hdc = nullptr;
        HGLRC hglrc = nullptr;
    };
#elif defined(__linux__)
    #include <GL/glx.h>
    #include <X11/Xlib.h>
    
    struct GLContext {
        Display* display = nullptr;
        GLXContext glxctx = nullptr;
        Window window = None;
    };
#elif defined(__APPLE__)
    #import <Cocoa/Cocoa.h>
    #import <OpenGL/OpenGL.h>
    
    struct GLContext {
        NSOpenGLContext* glctx = nullptr;
    };
#endif

// Compiled shader program storage
struct ShaderProgram {
    GLuint programId = 0;
    bool valid = false;
};

// Global state
struct State {
    bool initialized = false;
    int  width  = 0;
    int  height = 0;
    
    void* windowHandle = nullptr;
    GLContext glContext;
    GLuint fbo = 0;
    GLuint colorTexture = 0;
};

State g_state;
std::vector<ShaderProgram> g_shaders;

// Error logging helper
char lastError[1024] = {0};
void SetError(const char* format, ...) {
    va_list args;
    va_start(args, format);
    vsnprintf(lastError, sizeof(lastError), format, args);
    va_end(args);
    fprintf(stderr, "[GLSL ERROR] %s\n", lastError);
}

char lastCompileError[1024] = {0};
void SetCompileError(const char* format, ...) {
    va_list args;
    va_start(args, format);
    vsnprintf(lastCompileError, sizeof(lastCompileError), format, args);
    va_end(args);
    fprintf(stderr, "[GLSL COMPILE ERROR] %s\n", lastCompileError);
}

GLuint CompileShaderProgram(const char* vertexSrc, const char* fragmentSrc);
bool CreateGLContext(void* windowHandle);
void DestroyGLContext();
bool MakeContextCurrent();
bool InitializeGLEW();

// ============================================================================
// GLSL Compilation
// ============================================================================

GLuint CompileShaderProgram(const char* vertexSrc, const char* fragmentSrc) {
    if (!vertexSrc || !fragmentSrc) {
        SetError("Null shader source provided");
        return 0;
    }

    // Compile vertex shader
    GLuint vs = glCreateShader(GL_VERTEX_SHADER);
    glShaderSource(vs, 1, &vertexSrc, nullptr);
    glCompileShader(vs);

    // Check vertex shader
    GLint status;
    glGetShaderiv(vs, GL_COMPILE_STATUS, &status);
    if (!status) {
        char log[512];
        glGetShaderInfoLog(vs, 512, nullptr, log);
        SetCompileError("Vertex shader compilation failed: %s", log);
        glDeleteShader(vs);
        return 0;
    }

    // Compile fragment shader
    GLuint fs = glCreateShader(GL_FRAGMENT_SHADER);
    glShaderSource(fs, 1, &fragmentSrc, nullptr);
    glCompileShader(fs);

    // Check fragment shader
    glGetShaderiv(fs, GL_COMPILE_STATUS, &status);
    if (!status) {
        char log[512];
        glGetShaderInfoLog(fs, 512, nullptr, log);
        SetCompileError("Fragment shader compilation failed: %s", log);
        glDeleteShader(vs);
        glDeleteShader(fs);
        return 0;
    }

    // Link program
    GLuint program = glCreateProgram();
    glAttachShader(program, vs);
    glAttachShader(program, fs);
    glLinkProgram(program);

    // Check program
    glGetProgramiv(program, GL_LINK_STATUS, &status);
    if (!status) {
        char log[512];
        glGetProgramInfoLog(program, 512, nullptr, log);
        SetError("Program linking failed: %s", log);
        glDeleteProgram(program);
        glDeleteShader(vs);
        glDeleteShader(fs);
        return 0;
    }

    glDeleteShader(vs);
    glDeleteShader(fs);
    return program;
}

// ============================================================================
// Platform-specific OpenGL Context Creation
// ============================================================================

#ifdef _WIN32
bool CreateGLContext(void* windowHandle) {
    HWND hwnd = static_cast<HWND>(windowHandle);
    
    HDC hdc = GetDC(hwnd);
    if (!hdc) {
        fprintf(stderr, "Failed to get device context\n");
        return false;
    }

    PIXELFORMATDESCRIPTOR pfd;
    std::memset(&pfd, 0, sizeof(pfd));
    pfd.nSize = sizeof(pfd);
    pfd.nVersion = 1;
    pfd.dwFlags = PFD_DRAW_TO_WINDOW | PFD_SUPPORT_OPENGL | PFD_DOUBLEBUFFER;
    pfd.iPixelType = PFD_TYPE_RGBA;
    pfd.cColorBits = 32;
    pfd.cDepthBits = 24;
    pfd.iLayerType = PFD_MAIN_PLANE;

    int pixelFormat = ChoosePixelFormat(hdc, &pfd);
    if (!pixelFormat) {
        fprintf(stderr, "Failed to choose pixel format\n");
        ReleaseDC(hwnd, hdc);
        return false;
    }

    if (!SetPixelFormat(hdc, pixelFormat, &pfd)) {
        fprintf(stderr, "Failed to set pixel format\n");
        ReleaseDC(hwnd, hdc);
        return false;
    }

    HGLRC hglrc = wglCreateContext(hdc);
    if (!hglrc) {
        fprintf(stderr, "Failed to create OpenGL context\n");
        ReleaseDC(hwnd, hdc);
        return false;
    }

    g_state.glContext.hdc = hdc;
    g_state.glContext.hglrc = hglrc;
    return true;
}

void DestroyGLContext() {
    if (g_state.glContext.hglrc) {
        wglDeleteContext(g_state.glContext.hglrc);
        g_state.glContext.hglrc = nullptr;
    }
    if (g_state.glContext.hdc) {
        ReleaseDC((HWND)g_state.windowHandle, g_state.glContext.hdc);
        g_state.glContext.hdc = nullptr;
    }
}

bool MakeContextCurrent() {
    if (g_state.glContext.hdc && g_state.glContext.hglrc) {
        return wglMakeCurrent(g_state.glContext.hdc, g_state.glContext.hglrc) == TRUE;
    }
    return false;
}

#elif defined(__linux__)
bool CreateGLContext(void* windowHandle) {
    Window xwindow = (Window)(uintptr_t)windowHandle;
    
    Display* display = XOpenDisplay(nullptr);
    if (!display) {
        fprintf(stderr, "Failed to open X display\n");
        return false;
    }

    int screen = DefaultScreen(display);
    
    int attribs[] = {
        GLX_RGBA,
        GLX_DEPTH_SIZE, 24,
        GLX_DOUBLEBUFFER,
        None
    };

    XVisualInfo* vi = glXChooseVisual(display, screen, attribs);
    if (!vi) {
        fprintf(stderr, "Failed to choose visual\n");
        XCloseDisplay(display);
        return false;
    }

    GLXContext glxctx = glXCreateContext(display, vi, nullptr, GL_TRUE);
    if (!glxctx) {
        fprintf(stderr, "Failed to create GLX context\n");
        XFree(vi);
        XCloseDisplay(display);
        return false;
    }

    XFree(vi);
    
    g_state.glContext.display = display;
    g_state.glContext.glxctx = glxctx;
    g_state.glContext.window = xwindow;
    return true;
}

void DestroyGLContext() {
    if (g_state.glContext.glxctx && g_state.glContext.display) {
        glXDestroyContext(g_state.glContext.display, g_state.glContext.glxctx);
        g_state.glContext.glxctx = nullptr;
    }
    if (g_state.glContext.display) {
        XCloseDisplay(g_state.glContext.display);
        g_state.glContext.display = nullptr;
    }
}

bool MakeContextCurrent() {
    if (g_state.glContext.display && g_state.glContext.glxctx && g_state.glContext.window) {
        return glXMakeCurrent(g_state.glContext.display, g_state.glContext.window, g_state.glContext.glxctx) == True;
    }
    return false;
}

#elif defined(__APPLE__)
bool CreateGLContext(void* windowHandle) {
    NSWindow* nswindow = (__bridge NSWindow*)windowHandle;
    
    NSOpenGLPixelFormatAttribute attrs[] = {
        NSOpenGLPFAWindow,
        NSOpenGLPFAColorSize, 32,
        NSOpenGLPFADepthSize, 24,
        NSOpenGLPFADoubleBuffer,
        0
    };

    NSOpenGLPixelFormat* pixelFormat = [[NSOpenGLPixelFormat alloc] initWithAttributes:attrs];
    if (!pixelFormat) {
        fprintf(stderr, "Failed to create pixel format\n");
        return false;
    }

    NSOpenGLContext* glctx = [[NSOpenGLContext alloc] initWithFormat:pixelFormat shareContext:nil];
    if (!glctx) {
        fprintf(stderr, "Failed to create OpenGL context\n");
        return false;
    }

    [glctx setView:[nswindow contentView]];
    
    g_state.glContext.glctx = glctx;
    return true;
}

void DestroyGLContext() {
    if (g_state.glContext.glctx) {
        g_state.glContext.glctx = nil;
    }
}

bool MakeContextCurrent() {
    if (g_state.glContext.glctx) {
        [g_state.glContext.glctx makeCurrentContext];
        return [NSOpenGLContext currentContext] == g_state.glContext.glctx;
    }
    return false;
}
#endif

class ScopedGLContext {
public:
    ScopedGLContext() {
#ifdef __linux__
        previousDisplay = glXGetCurrentDisplay();
        previousContext = glXGetCurrentContext();
        previousDraw = glXGetCurrentDrawable();
        previousRead = glXGetCurrentReadDrawable();
#elif defined(__APPLE__)
        previousContext = [NSOpenGLContext currentContext];
#endif
        current = MakeContextCurrent();
        if (!current) SetError("Failed to make extension OpenGL context current");
    }

    ~ScopedGLContext() {
#ifdef __linux__
        if (!current) return;
        if (previousContext) {
            if (!glXMakeContextCurrent(previousDisplay, previousDraw, previousRead, previousContext))
                SetError("Failed to restore previous OpenGL context");
        } else if (!glXMakeCurrent(g_state.glContext.display, None, nullptr)) {
            SetError("Failed to release extension OpenGL context");
        }
#elif defined(__APPLE__)
        if (!current) return;
        if (previousContext) {
            [previousContext makeCurrentContext];
        } else {
            [NSOpenGLContext clearCurrentContext];
        }
        if ([NSOpenGLContext currentContext] != previousContext)
            SetError("Failed to restore previous OpenGL context");
#endif
    }

    bool isCurrent() const { return current; }

private:
    bool current = false;
#ifdef __linux__
    Display* previousDisplay = nullptr;
    GLXContext previousContext = nullptr;
    GLXDrawable previousDraw = None;
    GLXDrawable previousRead = None;
#elif defined(__APPLE__)
    NSOpenGLContext* previousContext = nil;
#endif
};

bool InitializeGLEW() {
    glewExperimental = GL_TRUE;
    GLenum err = glewInit();
    if (err != GLEW_OK) {
        fprintf(stderr, "GLEW initialization failed: %s\n", glewGetErrorString(err));
        return false;
    }
    return true;
}

// ============================================================================
// GameMaker Interface
// ============================================================================

GLSL_EXPORT double initGLSL(void* hwnd) {
    if (!hwnd) {
        SetError("Invalid window handle");
        return -1;
    }

    g_state.windowHandle = hwnd;

    if (!CreateGLContext(hwnd)) {
        SetError("Failed to create OpenGL context");
        return -1;
    }

    bool initialized = false;
    {
        ScopedGLContext context;
        if (context.isCurrent()) {
            initialized = InitializeGLEW();
            if (!initialized) SetError("Failed to initialize GLEW");
        }
    }
    if (!initialized) {
        DestroyGLContext();
        return -1;
    }

    g_state.initialized = true;
    return 1;
}

GLSL_EXPORT double setDimension(double w, double h) {
    g_state.width  = (int)w;
    g_state.height = (int)h;
    return 1;
}

GLSL_EXPORT double renderGLSL(double shaderId, void* target) {
    int shaderIndex = (int)shaderId;
    
    if (!g_state.initialized) {
        SetError("GLSL not initialized");
        return -1;
    }

    if (shaderIndex < 0 || shaderIndex >= (int)g_shaders.size()) {
        SetError("Invalid shader ID: %.0f", shaderId);
        return -1;
    }

    if (!g_shaders[shaderIndex].valid) {
        SetError("Shader ID %.0f is not valid", shaderId);
        return -1;
    }

    if (g_state.width <= 0 || g_state.height <= 0) {
        SetError("Dimensions not set: %d x %d", g_state.width, g_state.height);
        return -1;
    }

    uint32_t* targetSurface = static_cast<uint32_t*>(target);
    if (!targetSurface) {
        SetError("Target buffer is null");
        return -1;
    }

    
    ScopedGLContext context;
    if (!context.isCurrent()) return -1;
    
    if (g_state.fbo == 0) {
        glGenFramebuffers(1, &g_state.fbo);
        glGenTextures(1, &g_state.colorTexture);
    }

    GLint previousTexture = 0;
    glGetIntegerv(GL_TEXTURE_BINDING_2D, &previousTexture);

    glBindFramebuffer(GL_FRAMEBUFFER, g_state.fbo);

    glBindTexture(GL_TEXTURE_2D, g_state.colorTexture);
    
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, g_state.width, g_state.height, 0, GL_RGBA, GL_UNSIGNED_BYTE, nullptr);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);

    glBindTexture(GL_TEXTURE_2D, (GLuint)previousTexture);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, g_state.colorTexture, 0);

    GLenum status = glCheckFramebufferStatus(GL_FRAMEBUFFER);
    if (status != GL_FRAMEBUFFER_COMPLETE) {
        const char* statusMsg = "";
        switch(status) {
            case GL_FRAMEBUFFER_INCOMPLETE_ATTACHMENT: statusMsg = "INCOMPLETE_ATTACHMENT"; break;
            case GL_FRAMEBUFFER_INCOMPLETE_MISSING_ATTACHMENT: statusMsg = "INCOMPLETE_MISSING_ATTACHMENT"; break;
            case GL_FRAMEBUFFER_UNSUPPORTED: statusMsg = "UNSUPPORTED"; break;
            default: statusMsg = "UNKNOWN"; break;
        }
        SetError("Framebuffer not complete: %s (0x%x)", statusMsg, status);
        return -1;
    }

    GLuint program = g_shaders[shaderIndex].programId;
    
    glUseProgram(program);
    glViewport(0, 0, g_state.width, g_state.height);
    
    // Setup full-screen quad with proper vertex data
    GLuint vao, vbo;
    glGenVertexArrays(1, &vao);
    glGenBuffers(1, &vbo);
    
    glBindVertexArray(vao);
    glBindBuffer(GL_ARRAY_BUFFER, vbo);
    
    // Full-screen quad vertices (normalized device coordinates)
    float quad[] = {
        -1.0f,  1.0f,  0.0f, 1.0f,  // top-left
        -1.0f, -1.0f,  0.0f, 0.0f,  // bottom-left
         1.0f, -1.0f,  1.0f, 0.0f,  // bottom-right
         
        -1.0f,  1.0f,  0.0f, 1.0f,  // top-left
         1.0f, -1.0f,  1.0f, 0.0f,  // bottom-right
         1.0f,  1.0f,  1.0f, 1.0f   // top-right
    };
    
    glBufferData(GL_ARRAY_BUFFER, sizeof(quad), quad, GL_STATIC_DRAW);
    
    // Vertex position attribute
    GLint posAttr = glGetAttribLocation(program, "in_Position");
    if (posAttr != -1) {
        glEnableVertexAttribArray(posAttr);
        glVertexAttribPointer(posAttr, 2, GL_FLOAT, GL_FALSE, 4 * sizeof(float), (void*)0);

    } else
        fprintf(stderr, "Warning: in_Position attribute not found in shader\n");
    
    // Texture coordinate attribute
    GLint texAttr = glGetAttribLocation(program, "in_TextureCoord");
    if (texAttr != -1) {
        glEnableVertexAttribArray(texAttr);
        glVertexAttribPointer(texAttr, 2, GL_FLOAT, GL_FALSE, 4 * sizeof(float), (void*)(2 * sizeof(float)));

    } else
        fprintf(stderr, "Warning: in_TextureCoord attribute not found in shader\n");
    
    // Clear and draw
    glClearColor(0.0f, 0.0f, 0.0f, 1.0f);
    glClear(GL_COLOR_BUFFER_BIT);
    
    glDrawArrays(GL_TRIANGLES, 0, 6);
    
    GLenum drawErr = glGetError();
    if (drawErr != GL_NO_ERROR) {
        fprintf(stderr, "OpenGL error after glDrawArrays: 0x%x\n", drawErr);
    }

    // Read pixels back to buffer
    glReadPixels(0, 0, g_state.width, g_state.height, GL_RGBA, GL_UNSIGNED_BYTE, targetSurface);
    
    GLenum readErr = glGetError();
    if (readErr != GL_NO_ERROR) {
        fprintf(stderr, "OpenGL error after glReadPixels: 0x%x\n", readErr);
    }

    // Cleanup VAO/VBO only (keep the shader program for future renders)
    glDeleteBuffers(1, &vbo);
    glDeleteVertexArrays(1, &vao);

    return 1;
}

/* =========  Shader  =========== */

GLSL_EXPORT double compileGLSL(double index, void* vs, void* fs) {
    if (!g_state.initialized) {
        SetError("GLSL not initialized");
        return -1;
    }

    const char* vertexSrc   = static_cast<const char*>(vs);
    const char* fragmentSrc = static_cast<const char*>(fs);

    ScopedGLContext context;
    if (!context.isCurrent()) return -1;
    
    GLuint programId = CompileShaderProgram(vertexSrc, fragmentSrc);
    if (programId == 0) {
        SetError("Failed to compile shader program");
        return -1;
    }

    ShaderProgram shader;
    shader.programId = programId;
    shader.valid = true;
    
    if(index == -1) {
        g_shaders.push_back(shader);
        index = (double)(g_shaders.size() - 1);

    } else {
        g_shaders[(size_t)index] = shader;
    }
    
    fprintf(stderr, "Shader compiled and stored with ID: %u (slot: %.0f)\n", programId, index);
    return index;
}

GLSL_EXPORT double deleteShader(double shaderId) {
    int shaderIndex = (int)shaderId;
    
    if (shaderIndex < 0 || shaderIndex >= (int)g_shaders.size()) {
        SetError("Invalid shader ID: %.0f", shaderId);
        return -1;
    }

    if (g_shaders[shaderIndex].valid) {
        ScopedGLContext context;
        if (!context.isCurrent()) return -1;
        glDeleteProgram(g_shaders[shaderIndex].programId);
        g_shaders[shaderIndex].valid = false;
        g_shaders[shaderIndex].programId = 0;
    }

    return 1;
}

GLSL_EXPORT double cleanupGLSL() {
    if (g_state.initialized) {
        ScopedGLContext context;
        if (!context.isCurrent()) return -1;
        if (g_state.fbo != 0) {
            glDeleteFramebuffers(1, &g_state.fbo);
            g_state.fbo = 0;
        }
        if (g_state.colorTexture != 0) {
            glDeleteTextures(1, &g_state.colorTexture);
            g_state.colorTexture = 0;
        }
    }

    DestroyGLContext();
    g_state.initialized = false;
    return 1;
}

/* =========  Uniforms  =========== */

GLSL_EXPORT double setUniF(double index, void* uname, double value) {
    if (!g_state.initialized) { SetError("GLSL not initialized"); return -1; }
    if (index < 0 || index >= (double)g_shaders.size()) { SetError("Invalid shader ID: %.0f", index); return -1; }

    GLuint programId = g_shaders[(size_t)index].programId;
    if (programId == 0) return -1;

    ScopedGLContext context;
    if (!context.isCurrent()) return -1;
    
    // Clear any pending errors
    while (glGetError() != GL_NO_ERROR);
    
    glUseProgram(programId);
    GLenum useErr = glGetError();
    if (useErr != GL_NO_ERROR) return -1;

    const char* uniformName = static_cast<const char*>(uname);
    
    // Validate program before getting uniform location
    GLint linkStatus;
    glGetProgramiv(programId, GL_LINK_STATUS, &linkStatus);
    if (!linkStatus) return -1;
    
    GLint location = glGetUniformLocation(programId, uniformName);
    if (location == -1) return -1;

    glUniform1f(location, (float)value);
    
    GLenum err = glGetError();
    if (err != GL_NO_ERROR) return -1;
    
    return 1;
}

GLSL_EXPORT double setUniI(double index, void* uname, double value) {
    if (!g_state.initialized) { SetError("GLSL not initialized"); return -1; }
    if (index < 0 || index >= (double)g_shaders.size()) { SetError("Invalid shader ID: %.0f", index); return -1; }

    GLuint programId = g_shaders[(size_t)index].programId;
    if (programId == 0) {
        return -1;
    }

    ScopedGLContext context;
    if (!context.isCurrent()) return -1;
    
    // Clear any pending errors
    while (glGetError() != GL_NO_ERROR);
    
    glUseProgram(programId);
    GLenum useErr = glGetError();
    if (useErr != GL_NO_ERROR) {
        return -1;
    }

    const char* uniformName = static_cast<const char*>(uname);
    
    // Validate program before getting uniform location
    GLint linkStatus;
    glGetProgramiv(programId, GL_LINK_STATUS, &linkStatus);
    if (!linkStatus) {
        return -1;
    }

    GLint location = glGetUniformLocation(programId, uniformName);
    if (location == -1) {
        return -1;
    }

    glUniform1i(location, (int)value);
    
    GLenum err = glGetError();
    if (err != GL_NO_ERROR) {
        return -1;
    }
    
    return 1;
}

GLSL_EXPORT double setUniFArray(double index, void* uname, void* values, double length) {
    if (!g_state.initialized) { SetError("GLSL not initialized"); return -1; }
    if (index < 0 || index >= (double)g_shaders.size()) { SetError("Invalid shader ID: %.0f", index); return -1; }

    GLuint programId = g_shaders[(size_t)index].programId;
    if (programId == 0) return -1;

    int arrayLen = (int)length;
    float* floatArr = new float[arrayLen];

    // Convert from double array to float array
    const double* doubleValues = static_cast<const double*>(values);
    for (int i = 0; i < arrayLen; ++i)
        floatArr[i] = (float)doubleValues[i];

    ScopedGLContext context;
    if (!context.isCurrent()) { delete[] floatArr; return -1; }
    
    // Clear any pending errors
    while (glGetError() != GL_NO_ERROR);
    
    glUseProgram(programId);
    GLenum useErr = glGetError();
    if (useErr != GL_NO_ERROR) { delete[] floatArr; return -1; }

    const char* uniformName = static_cast<const char*>(uname);
    
    // Validate program before getting uniform location
    GLint linkStatus;
    glGetProgramiv(programId, GL_LINK_STATUS, &linkStatus);
    if (!linkStatus) { delete[] floatArr; return -1; }

    GLint location = glGetUniformLocation(programId, uniformName);
    if (location == -1) { delete[] floatArr; return -1; }

    switch(arrayLen) {
        case 1: glUniform1fv(location, 1, floatArr); break;
        case 2: glUniform2fv(location, 1, floatArr); break;
        case 3: glUniform3fv(location, 1, floatArr); break;
        case 4: glUniform4fv(location, 1, floatArr); break;
    }

    GLenum err = glGetError();
    if (err != GL_NO_ERROR) { delete[] floatArr; return -1; }
    
    delete[] floatArr;
    return 1;
}

GLSL_EXPORT double setUniMat(double index, void* uname, void* values, double size) {
    if (!g_state.initialized) { SetError("GLSL not initialized"); return -1; }
    if (index < 0 || index >= (double)g_shaders.size()) { SetError("Invalid shader ID: %.0f", index); return -1; }

    GLuint programId = g_shaders[(size_t)index].programId;
    if (programId == 0) return -1;

    int dataLen = (int)size * (int)size;
    float* floatArr = new float[dataLen];

    // Convert from double array to float array
    const double* doubleValues = static_cast<const double*>(values);
    for (int i = 0; i < dataLen; ++i)
        floatArr[i] = (float)doubleValues[i];

    ScopedGLContext context;
    if (!context.isCurrent()) { delete[] floatArr; return -1; }
    
    // Clear any pending errors
    while (glGetError() != GL_NO_ERROR);
    
    glUseProgram(programId);
    GLenum useErr = glGetError();
    if (useErr != GL_NO_ERROR) { delete[] floatArr; return -1; }

    const char* uniformName = static_cast<const char*>(uname);
    
    // Validate program before getting uniform location
    GLint linkStatus;
    glGetProgramiv(programId, GL_LINK_STATUS, &linkStatus);
    if (!linkStatus) { delete[] floatArr; return -1; }

    GLint location = glGetUniformLocation(programId, uniformName);
    if (location == -1) { delete[] floatArr; return -1; }

    switch((int)size) {
        case 2: glUniformMatrix2fv(location, 1, GL_FALSE, floatArr); break;
        case 3: glUniformMatrix3fv(location, 1, GL_FALSE, floatArr); break;
        case 4: glUniformMatrix4fv(location, 1, GL_FALSE, floatArr); break;
    }

    GLenum err = glGetError();
    if (err != GL_NO_ERROR) { delete[] floatArr; return -1; }
    
    delete[] floatArr;
    return 1;
}

std::vector<std::vector<GLuint>> textures;
size_t surfdata_sid = 0;
size_t surfdata_tid = 0;

GLSL_EXPORT double setUniSurfaceData(double shaderIndex, double textureIndex) {
    surfdata_sid = (size_t)shaderIndex;
    surfdata_tid = (size_t)textureIndex;
    return 1;
}

GLSL_EXPORT double setUniSurface(void* surfaceBuffer, double width, double height) {
    if (!g_state.initialized)
        return -1;

    ScopedGLContext context;
    if (!context.isCurrent()) return -1;

    // Preserve the texture previously bound on the active unit.
    GLint previousTexture = 0;
    glGetIntegerv(GL_TEXTURE_BINDING_2D, &previousTexture);

    if(textures.size() <= surfdata_sid)
        textures.resize(surfdata_sid + 1);
    std::vector<GLuint>& shaderTextures = textures[surfdata_sid];

    if(shaderTextures.size() <= surfdata_tid)
        shaderTextures.resize(surfdata_tid + 1);

    GLuint texture_id = shaderTextures[surfdata_tid];
    if (texture_id == 0) {
        glGenTextures(1, &texture_id);
        shaderTextures[surfdata_tid] = texture_id;
    }

    glBindTexture(GL_TEXTURE_2D, texture_id);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);

    glTexImage2D(
        GL_TEXTURE_2D, 0, GL_RGBA8,
        (int)width, (int)height, 0,
        GL_RGBA, GL_UNSIGNED_BYTE, surfaceBuffer
    );

    GLenum error = glGetError();
    glBindTexture(GL_TEXTURE_2D, (GLuint)previousTexture);

    if (error != GL_NO_ERROR) {
        SetError("Surface upload failed: 0x%x", error);
        return -1;
    }
    return 1;
}

GLSL_EXPORT double setUniTexture(void* uname) {
    if (!g_state.initialized) { SetError("GLSL not initialized"); return -1; }
    if (surfdata_sid >= g_shaders.size()) { SetError("Invalid shader ID: %zu", surfdata_sid); return -1; }

    GLuint programId = g_shaders[(size_t)surfdata_sid].programId;

    ScopedGLContext context;
    if (!context.isCurrent()) return -1;
    glUseProgram(programId);
    const char* uniformName = static_cast<const char*>(uname);

    GLint location = glGetUniformLocation(programId, uniformName);
    glUniform1i(location, (int)surfdata_tid);

    glActiveTexture(GL_TEXTURE0 + (int)surfdata_tid);

    GLuint texture_id = textures[surfdata_sid][surfdata_tid];
    glBindTexture(GL_TEXTURE_2D, texture_id);
    return 1;

}

GLSL_EXPORT double setUniTextureSetting(double wrap, double filter) {
    if (!g_state.initialized) { SetError("GLSL not initialized"); return -1; }
    if (surfdata_sid >= textures.size()) { SetError("Invalid shader ID: %zu", surfdata_sid); return -1; }
    if (surfdata_tid >= textures[surfdata_sid].size()) { SetError("Invalid texture ID: %zu", surfdata_tid); return -1; }

    ScopedGLContext context;
    if (!context.isCurrent()) return -1;

    GLint iWrap = (GLint)wrap;
    switch ((int)wrap) {
        case 0 : iWrap = GL_CLAMP_TO_BORDER; break;
        case 1 : iWrap = GL_REPEAT;          break;
        case 2 : iWrap = GL_CLAMP_TO_EDGE;   break;
        case 3 : iWrap = GL_MIRRORED_REPEAT; break;
    }

    GLint iFilter = (GLint)filter;
    switch ((int)filter) {
        case 0: iFilter = GL_NEAREST; break;
        case 1: iFilter = GL_LINEAR; break;
    }

    GLuint texture_id = textures[surfdata_sid][surfdata_tid];
    glBindTexture(GL_TEXTURE_2D, texture_id);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, iWrap);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, iWrap);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, iFilter);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, iFilter);

    const GLfloat borderColor[] = {0.0f, 0.0f, 0.0f, 0.0f};
    glTexParameterfv(GL_TEXTURE_2D, GL_TEXTURE_BORDER_COLOR, borderColor);

    return 1;
}

/* =========  LOG  =========== */

GLSL_EXPORT const char* getLastError() {
    if (lastError[0] == '\0') return "";
    return lastError;
}

GLSL_EXPORT double clearError() {
    lastError[0] = '\0';
    return 1;
}

GLSL_EXPORT const char* getLastCompileError() {
    if (lastCompileError[0] == '\0') return "";
    return lastCompileError;
}

GLSL_EXPORT double clearCompileError() {
    lastCompileError[0] = '\0';
    return 1;
}