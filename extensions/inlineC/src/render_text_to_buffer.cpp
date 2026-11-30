
#ifdef _WIN32
    #define cfunction extern "C" __declspec(dllexport)
#else
    #define cfunction extern "C"
#endif

#include <ft2build.h>
#include FT_FREETYPE_H

#include <stdlib.h>
#include <string.h>
#include <cstdint>

// Blits a single glyph bitmap into the destination buffer with basic bounds checking
static void blit_glyph(unsigned char* buffer, int buf_w, int buf_h, FT_Bitmap* bitmap, int dest_x, int dest_y) {
for (unsigned int row = 0; row < bitmap->rows; ++row) {
int target_y = dest_y + row;
if (target_y < 0 || target_y >= buf_h) continue;

for (unsigned int col = 0; col < bitmap->width; ++col) {
int target_x = dest_x + col;
if (target_x < 0 || target_x >= buf_w) continue;

// FreeType FT_RENDER_MODE_NORMAL produces 8-bit grayscale alpha values (0..255)
unsigned char src_pixel = bitmap->buffer[row * bitmap->pitch + col];
unsigned char* dst_pixel = &buffer[target_y * buf_w + target_x];

// Simple additive blend (saturating at 255)
int blended = *dst_pixel + src_pixel;
*dst_pixel = (blended > 255) ? 255 : (unsigned char)blended;
}
}
}

struct drawTextParam {
uint32_t* buffer;

char* font_path;
char* text;

uint16_t pixel_size;
uint16_t buf_w;
uint16_t buf_h;
uint16_t start_x;
uint16_t start_y;
};

cfunction double render_text_to_buffer(void* param) {
drawTextParam* p = (drawTextParam*)param;

uint32_t* buffer = p->buffer;

char* font_path  = p->font_path;
char* text       = p->text;

uint16_t pixel_size = p->pixel_size;
uint16_t buf_w      = p->buf_w;
uint16_t buf_h      = p->buf_h;
uint16_t start_x    = p->start_x;
uint16_t start_y    = p->start_y;

FT_Library ft;
FT_Face face;

if (FT_Init_FreeType(&ft)) return 1;
if (FT_New_Face(ft, font_path, 0, &face)) {
FT_Done_FreeType(ft);
return 2;
}

// Set height in pixels (width=0 autocalculate aspect ratio)
FT_Set_Pixel_Sizes(face, 0, pixel_size);

int pen_x = start_x;
int pen_y = start_y;
size_t len = strlen(text);

for (size_t i = 0; i < len; ++i) {
// Load glyph index and render bitmap
if (FT_Load_Char(face, text[i], FT_LOAD_RENDER)) continue;

FT_GlyphSlot slot = face->glyph;

// Calculate top-left rendering coordinate relative to the baseline
int draw_x = pen_x + slot->bitmap_left;
int draw_y = pen_y - slot->bitmap_top; // Subtraction due to Y-down coordinates

blit_glyph(buffer, buf_w, buf_h, &slot->bitmap, draw_x, draw_y);

// Advance pen position for next glyph (advance is in 1/64th of a pixel)
pen_x += slot->advance.x >> 6;
pen_y += slot->advance.y >> 6;
}

FT_Done_Face(face);
FT_Done_FreeType(ft);
return 0;
}
