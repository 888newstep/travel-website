#!/usr/bin/env python3
"""为「未能匹配到真实门店照片」的餐厅生成定制示意卡片。

为什么不继续共用菜系图：93 家餐厅只有 8 张菜系示意图时，同一城市页面会出现
3-5 家店同一张图（长沙三家火锅店全是 hotpot.jpg）。真实照片已经覆盖 77 家，
剩下这些要么高德无照片、要么同名 POI 不可靠，与其张冠李戴，不如生成一张
带门店名的示意卡片 —— 既不重复，也不冒充实拍。

产物：1280x720 PNG，文件名 rest-<id>.png（符合 /attractions/media/local 的白名单）
"""
from __future__ import annotations

import os

from PIL import Image, ImageDraw, ImageFont

W, H = 1280, 720
OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "food")
FONT_BOLD = r"C:\Windows\Fonts\msyhbd.ttc"
FONT_REG = r"C:\Windows\Fonts\msyh.ttc"

# 菜系主题色：left → right 渐变
PALETTE = {
    "川菜": ((148, 40, 26), (232, 120, 60)),
    "火锅": ((140, 32, 24), (230, 96, 52)),
    "湘菜": ((150, 34, 34), (235, 110, 62)),
    "潮汕菜": ((126, 88, 22), (232, 190, 96)),
    "鲁菜": ((20, 88, 104), (86, 176, 200)),
    "海鲜": ((18, 92, 112), (92, 186, 206)),
    "滇菜": ((28, 110, 88), (124, 202, 158)),
    "浙菜": ((26, 106, 84), (122, 198, 156)),
    "淮扬菜": ((34, 100, 92), (128, 196, 176)),
    "西北菜": ((122, 92, 48), (214, 172, 108)),
    "陕菜": ((128, 96, 52), (218, 176, 112)),
    "咖啡": ((62, 44, 30), (166, 124, 82)),
}
DEFAULT_PALETTE = ((52, 64, 84), (108, 132, 160))


def gradient(left: tuple[int, int, int], right: tuple[int, int, int]) -> Image.Image:
    image = Image.new("RGB", (W, H))
    draw = ImageDraw.Draw(image)
    for x in range(W):
        ratio = x / (W - 1)
        color = tuple(int(left[i] + (right[i] - left[i]) * ratio) for i in range(3))
        draw.line([(x, 0), (x, H)], fill=color)
    # 右下角柔光，避免整屏纯渐变太平
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse([W * 0.52, H * 0.42, W * 1.15, H * 1.25], fill=(255, 255, 255, 26))
    return Image.alpha_composite(image.convert("RGBA"), glow)


def draw_centered(draw: ImageDraw.ImageDraw, text: str, font, y: int, fill, max_width: int = W - 160) -> None:
    """水平居中绘制，超宽自动缩字号。"""
    size = font.size
    while size > 18:
        width = draw.textbbox((0, 0), text, font=font)[2]
        if width <= max_width:
            break
        size -= 2
        font = ImageFont.truetype(FONT_BOLD, size)
    width = draw.textbbox((0, 0), text, font=font)[2]
    draw.text(((W - width) / 2, y), text, font=font, fill=fill)


def render(rid: int, name: str, cuisine: str, city: str) -> str:
    left, right = PALETTE.get(cuisine, DEFAULT_PALETTE)
    image = gradient(left, right)
    draw = ImageDraw.Draw(image)

    # 上半部分：菜系大字 + 装饰线
    cuisine_font = ImageFont.truetype(FONT_BOLD, 96)
    draw_centered(draw, cuisine, cuisine_font, 168, (255, 255, 255, 236))

    line_y = 320
    draw.line([(W / 2 - 90, line_y), (W / 2 + 90, line_y)], fill=(255, 255, 255, 150), width=3)

    # 门店名
    name_font = ImageFont.truetype(FONT_BOLD, 46)
    draw_centered(draw, name, name_font, 356, (255, 255, 255, 250))

    # 城市
    meta_font = ImageFont.truetype(FONT_REG, 30)
    draw_centered(draw, f"{city} · {cuisine}", meta_font, 444, (255, 255, 255, 196))

    # 「示意图」字样由前端统一的右下角标签补充，卡片本身不再绘制，避免两个角标叠在一起

    os.makedirs(OUT_DIR, exist_ok=True)
    path = os.path.normpath(os.path.join(OUT_DIR, f"rest-{rid}.png"))
    image.convert("RGB").save(path, optimize=True)
    return path


TARGETS = [
    (7, "小龙坎火锅(春熙路店)", "川菜", "成都"),
    (9, "德发长饺子馆", "西北菜", "西安"),
    (13, "炊烟时代(步行街店)", "湘菜", "长沙"),
    (15, "船歌鱼水饺(麦岛路店)", "鲁菜", "青岛"),
    (16, "翠湖宾馆中餐厅", "滇菜", "昆明"),
    (18, "桂满陇(西湖银泰店)", "浙菜", "杭州"),
    (33, "潮汕牛肉火锅(岗顶店)", "潮汕菜", "广州"),
    (34, "潮乐园(福田店)", "潮汕菜", "深圳"),
    (36, "八合里海记牛肉店(南山店)", "潮汕菜", "深圳"),
    (48, "醉长安(大唐不夜城店)", "陕菜", "西安"),
    (68, "金陵饭店梅苑", "淮扬菜", "南京"),
    (76, "炊烟时代(坡子街店)", "湘菜", "长沙"),
    (78, "大龙燚火锅(解放西路店)", "火锅", "长沙"),
    (86, "船歌鱼水饺(云霄路店)", "海鲜", "青岛"),
    (87, "开海红岛海鲜(崂山店)", "海鲜", "青岛"),
    (93, "咖啡厂牌·光宗三号", "咖啡", "昆明"),
]


def main() -> int:
    sql = ["-- 未匹配到真实门店照片的餐厅：改用定制示意卡片（每家唯一，带门店名）", "SET NAMES utf8mb4;", ""]
    for rid, name, cuisine, city in TARGETS:
        render(rid, name, cuisine, city)
        sql.append(
            f"UPDATE restaurant SET image_url = '/api/attractions/media/local/rest-{rid}.png' WHERE id = {rid};  -- {city} {name}"
        )
        print(f"rendered rest-{rid}.png  {city} {name}")
    sql.append("")
    sql.append(f"-- 共 {len(TARGETS)} 张")
    out = os.path.normpath(os.path.join(OUT_DIR, "..", "..", "sql", "update_restaurant_placeholders.sql"))
    with open(out, "w", encoding="utf-8", newline="\n") as handle:
        handle.write("\n".join(sql) + "\n")
    print("SQL:", out)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
