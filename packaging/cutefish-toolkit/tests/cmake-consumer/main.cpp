#include <base/strings.h>
#include <ui/font_file.h>

#include <hb.h>
#include <hb-ot.h>

#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <filesystem>
#include <iostream>
#include <string>
#include <vector>

using namespace cutefish::ui;

int main()
{
    const std::string fontPath = "/usr/share/fonts/google-noto-color-emoji-fonts/Noto-COLRv1.ttf";
    const std::string text = "😀👩‍💻";
    if (!std::filesystem::is_regular_file(fontPath))
        return 1;

    const std::string input = "Fedora Cutefish";
    if (cutefish::base::strings::toAsciiLower(input) != "fedora cutefish")
        return 2;
    const auto darker = Color::rgb(0x808080).darker(0.5);
    if (darker.argb() == 0)
        return 3;

    hb_blob_t* blob = hb_blob_create_from_file(fontPath.c_str());
    if (!blob || hb_blob_get_length(blob) == 0)
        return 4;
    hb_face_t* face = hb_face_create(blob, 0);
    hb_font_t* font = hb_font_create(face);
    hb_ot_font_set_funcs(font);
    constexpr int pixelSize = 40;
    hb_font_set_scale(font, pixelSize * 64, pixelSize * 64);
    hb_buffer_t* buffer = hb_buffer_create();
    hb_buffer_add_utf8(buffer, text.data(), static_cast<int>(text.size()), 0,
                       static_cast<int>(text.size()));
    hb_buffer_guess_segment_properties(buffer);
    hb_shape(font, buffer, nullptr, 0);

    unsigned count = 0;
    const hb_glyph_info_t* infos = hb_buffer_get_glyph_infos(buffer, &count);
    const hb_glyph_position_t* positions = hb_buffer_get_glyph_positions(buffer, nullptr);
    if (count != 2 || !infos || !positions || infos[0].codepoint == 0 || infos[1].codepoint == 0)
        return 5;

    std::vector<PositionedGlyph> glyphs;
    glyphs.reserve(count);
    int penX = 0;
    int penY = 0;
    for (unsigned i = 0; i < count; ++i) {
        glyphs.push_back({static_cast<uint16_t>(infos[i].codepoint),
                          {double(penX + positions[i].x_offset) / 64.0,
                           -double(penY + positions[i].y_offset) / 64.0}});
        penX += positions[i].x_advance;
        penY += positions[i].y_advance;
    }

    const GlyphRunBitmap small = renderPositionedFontGlyphs(fontPath, 0, glyphs, pixelSize,
                                                             Color::rgb(0xFFFFFF));
    if (small.bitmap.isNull())
        return 6;
    bool colorful = false;
    for (int y = 0; y < small.bitmap.height(); ++y) {
        for (int x = 0; x < small.bitmap.width(); ++x) {
            const uint32_t pixel = small.bitmap.pixel(x, y);
            const unsigned a = pixel >> 24;
            const unsigned r = (pixel >> 16) & 0xff;
            const unsigned g = (pixel >> 8) & 0xff;
            const unsigned b = pixel & 0xff;
            if (r > a || g > a || b > a)
                return 7;
            if (a && (r != g || g != b))
                colorful = true;
        }
    }
    if (!colorful)
        return 8;

    std::vector<PositionedGlyph> largeGlyphs = glyphs;
    for (auto& glyph : largeGlyphs)
        glyph.position = glyph.position * 2;
    const GlyphRunBitmap large = renderPositionedFontGlyphs(fontPath, 0, largeGlyphs,
                                                             pixelSize * 2, Color::rgb(0xFFFFFF));
    if (large.bitmap.isNull() || std::abs(large.bitmap.width() - small.bitmap.width() * 2) > 3 ||
        std::abs(large.bitmap.height() - small.bitmap.height() * 2) > 3)
        return 9;

    hb_buffer_destroy(buffer);
    hb_font_destroy(font);
    hb_face_destroy(face);
    hb_blob_destroy(blob);
    std::cout << "COLRv1 positioned glyph rendering passed; glyphs=" << count
              << " small=" << small.bitmap.width() << 'x' << small.bitmap.height()
              << " large=" << large.bitmap.width() << 'x' << large.bitmap.height() << '\n';
    return 0;
}
