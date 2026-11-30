#ifdef _WIN32
    #define cfunction extern "C" __declspec(dllexport)
#else
    #define cfunction extern "C"
#endif

#include <lunasvg.h>
#include <cstring>
#include <cmath>
#include <cstdint>
#include <memory>

using namespace lunasvg;

struct pixel { uint8_t r, g, b, a; };

std::shared_ptr<Document> document;

    //// init

cfunction double svg_setup(char* path) {
    document = Document::loadFromFile(path);
    if(!document) return 1;
    return 0;
}

cfunction double svg_get_base_width() {
    if(!document) return 0;
    return document->width();
}

cfunction double svg_get_base_height() {
    if(!document) return 0;
    return document->height();
}

    //// set

cfunction double svg_read_pixel(void* output, double width, double height) {
    if(!document) return 1;

    pixel* poutput = (pixel*)output;
    int  pixels = width * height;
    auto bitmap = document->renderToBitmap(width, height);
    memcpy(poutput, bitmap.data(), pixels * 4);

    return 0;
}

    //// free

cfunction double svg_free() {
    document.reset();
    return 0;
}