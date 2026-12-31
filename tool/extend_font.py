#!/usr/bin/env python3
"""Adds the letters that Fredoka lacks for Serbian and Turkish.

Usage: extend_font.py <original Fredoka[wdth,wght].ttf> <output.ttf>
Needs: pip install fonttools

The new letters are built from shapes that the font already has:
  đ  = d + the macron as a bar       Đ = Ð (same shape, other code point)
  ş  = s + the cedilla               Ş = S + the cedilla
All other letters of our languages exist, or the text engine composes them.
The width axis is dropped, because the game only uses the weight.
"""
import sys

from fontTools.ttLib import TTFont
from fontTools.ttLib.tables._g_l_y_f import Glyph, GlyphComponent
from fontTools.ttLib.tables.TupleVariation import TupleVariation
from fontTools.varLib import instancer

source, output = sys.argv[1:3]
font = instancer.instantiateVariableFont(TTFont(source), {"wdth": 100})
bold = instancer.instantiateVariableFont(TTFont(source), {"wdth": 100, "wght": 700})
axis = font["fvar"].axes[0]
assert axis.defaultValue == axis.minValue, "expected the lightest weight as default"
cmap = font.getBestCmap()


def bounds(master, name):
    glyph = master["glyf"][name]
    glyph.recalcBounds(master["glyf"])
    return glyph.xMin, glyph.yMin, glyph.xMax, glyph.yMax


def middle(master, name):
    x_min, _, x_max, _ = bounds(master, name)
    return (x_min + x_max) / 2


def cedilla_offset(base):
    """Where the cedilla goes: as on ç, moved to the middle of [base]."""

    def offset(master):
        reference = "c" if base.islower() else "C"
        accented = master["glyf"][cmap[ord("ç" if base.islower() else "Ç")]]
        mark = accented.components[1]
        shift = middle(master, base) - middle(master, reference)
        return round(mark.x + shift), mark.y

    return offset


def bar_offset(master):
    """The bar of đ: across the stem, sticking out a little on the right."""
    _, _, right, top = bounds(master, "d")
    _, bar_bottom, bar_right, bar_top = bounds(master, "uni0304")
    height = bar_top - bar_bottom
    return round(right + 62 - bar_right), round(top - 98 - height - bar_bottom)


def add(char, name, base, mark, offset):
    glyph = Glyph()
    glyph.numberOfContours = -1
    glyph.components = []
    light_xy, bold_xy = offset(font), offset(bold)
    for part, (x, y) in ((base, (0, 0)), (mark, light_xy)):
        component = GlyphComponent()
        component.glyphName, component.x, component.y = part, x, y
        component.flags = 0x0004 | 0x0002  # Round to grid, offsets are x/y.
        glyph.components.append(component)
    font.setGlyphOrder(font.getGlyphOrder() + [name])
    font["glyf"].glyphs[name] = glyph
    font["glyf"].glyphOrder = font.getGlyphOrder()
    glyph.recalcBounds(font["glyf"])
    font["hmtx"][name] = (font["hmtx"][base][0], glyph.xMin)
    wider = bold["hmtx"][base][0] - font["hmtx"][base][0]
    move = (bold_xy[0] - light_xy[0], bold_xy[1] - light_xy[1])
    # Two components, then left, right, top and bottom of the glyph.
    deltas = [(0, 0), move, (0, 0), (wider, 0), (0, 0), (0, 0)]
    font["gvar"].variations[name] = [TupleVariation({"wght": (0, 1, 1)}, deltas)]
    for table in font["cmap"].tables:
        if table.isUnicode():
            table.cmap[ord(char)] = name


cedilla = font["glyf"][cmap[ord("ç")]].components[1].glyphName
add("đ", "dcroat", "d", "uni0304", bar_offset)
add("ş", "scedilla", "s", cedilla, cedilla_offset("s"))
add("Ş", "Scedilla", "S", cedilla, cedilla_offset("S"))
for table in font["cmap"].tables:
    if table.isUnicode():
        table.cmap[ord("Đ")] = cmap[ord("Ð")]
# Widths come from gvar then, which knows the new letters.
if "HVAR" in font:
    del font["HVAR"]
font.save(output)
print(output, len(font.getBestCmap()), "characters")
