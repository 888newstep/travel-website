"""路线详情页「跨城接驳」卡片巡检：定位到北京，打开一条北京路线，检查接驳卡片与 12306 深链。"""
import sys

from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:3001"
ROUTE_ID = sys.argv[2] if len(sys.argv) > 2 else "1"
OUT = rf"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\scripts\pagecheck\transfer-{ROUTE_ID}.png"

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=CHROME, headless=True)
    ctx = browser.new_context(
        viewport={"width": 1440, "height": 1200},
        permissions=["geolocation"],
        geolocation={"longitude": 118.796, "latitude": 32.060},  # 南京
    )
    # 直接注入用户城市（南京 id=10），避免依赖定位授权流程
    ctx.add_init_script(
        "localStorage.setItem('travel.userCity', JSON.stringify({cityId: 10, name: '南京', source: 'MANUAL'}));"
    )
    page = ctx.new_page()
    errors, failed = [], []
    page.on("console", lambda m: errors.append(m.text) if m.type == "error" else None)
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.on("response", lambda r: failed.append(f"{r.status} {r.url[:100]}") if r.status >= 400 else None)

    page.goto(f"{BASE}/routes/{ROUTE_ID}", wait_until="networkidle")
    page.wait_for_timeout(1200)
    page.wait_for_timeout(3500)

    print("URL:", page.url)
    text = page.inner_text("body")
    for keyword in ("跨城接驳", "自驾", "公共交通", "参考票价", "12306"):
        print(f"  含『{keyword}』:", keyword in text)

    links = page.eval_on_selector_all(
        "a[href*='12306']", "els => els.map(e => e.href)"
    )
    print("12306 链接:", links)
    page.screenshot(path=OUT, full_page=True)
    print("截图:", OUT)
    print("ERRORS:", errors[:5])
    print("HTTP>=400:", failed[:8])
    browser.close()
