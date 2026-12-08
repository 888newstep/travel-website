"""景点列表 + 详情抽屉图片巡检：确认画廊有图、走代理、加载耗时。"""
import sys, time
from playwright.sync_api import sync_playwright

BASE = "http://localhost:3000"
OUT = sys.argv[1] if len(sys.argv) > 1 else "attraction.png"
CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=CHROME)
    page = browser.new_page(viewport={"width": 1440, "height": 1000})
    errors, media = [], []
    page.on("console", lambda m: errors.append(m.text) if m.type == "error" else None)
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.on("response", lambda r: media.append((r.url, r.status, r.headers.get("x-cache", ""))) if "/media/image" in r.url else None)

    start = time.time()
    page.goto(f"{BASE}/attractions", wait_until="networkidle")
    page.wait_for_timeout(1500)
    first_batch = len(media)
    imgs = page.locator("img")
    print("首屏加载耗时 %.2fs，img 标签 %d 个，媒体请求 %d 个" % (time.time() - start, imgs.count(), first_batch))

    page.locator("button:has-text('查看详情'), a:has-text('查看详情')").first.click()
    page.wait_for_timeout(2500)
    drawer_imgs = page.locator("div[role='dialog'] img, aside img, .fixed img")
    print("抽屉内 img 数量:", drawer_imgs.count())
    text = page.inner_text("body")
    print("简介长度:", len(text))
    page.screenshot(path=OUT, full_page=False)
    print("媒体请求样例:", media[:5])
    print("ERRORS:", errors[:5])
    browser.close()
