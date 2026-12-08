import sys
from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:3001"
CITY = sys.argv[2] if len(sys.argv) > 2 else "长沙"

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=CHROME, headless=True)
    ctx = browser.new_context(viewport={"width": 1440, "height": 1400})
    page = ctx.new_page()
    failed = []
    page.on("response", lambda r: failed.append(f"{r.status} {r.url[:110]}") if r.status >= 400 else None)
    page.goto(f"{BASE}/restaurants", wait_until="networkidle")
    page.wait_for_timeout(2000)

    # 切城市
    try:
        page.select_option("select", label=CITY)
        page.wait_for_timeout(2800)
    except Exception as exc:
        print("切换城市失败:", exc)

    print("URL:", page.url)
    page.screenshot(path=rf"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\scripts\pagecheck\rest-{CITY}.png", full_page=True)

    imgs = page.eval_on_selector_all("img", "els => els.map(e => [e.currentSrc || e.src, e.naturalWidth])")
    print(f"图片数: {len(imgs)}")
    for src, width in imgs:
        print(f"  {width:>4}px  {src[:130]}")
    print("---- 4xx/5xx ----")
    print("\n".join(failed[:15]) or "无")
    browser.close()
