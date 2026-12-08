"""点击「我的路线」卡片 -> 路线详情页截图巡检。"""
import sys
from playwright.sync_api import sync_playwright

BASE = "http://localhost:3000"
OUT = sys.argv[1] if len(sys.argv) > 1 else "route_detail.png"

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe")
    page = browser.new_page(viewport={"width": 1440, "height": 1000})
    errors = []
    page.on("console", lambda m: errors.append(m.text) if m.type == "error" else None)
    page.on("pageerror", lambda e: errors.append(str(e)))

    page.goto(f"{BASE}/login", wait_until="networkidle")
    page.fill('input[type="text"], input[name="username"]', "zhangsan")
    page.fill('input[type="password"]', "123456")
    page.click('button[type="submit"]')
    page.wait_for_timeout(2500)

    page.goto(f"{BASE}/profile", wait_until="networkidle")
    page.wait_for_timeout(2000)
    links = page.locator('a[href^="/routes/"]')
    print("我的路线可点击卡片数:", links.count())
    if links.count() == 0:
        page.screenshot(path=OUT, full_page=True)
        print("ERRORS:", errors[:5])
        browser.close()
        raise SystemExit(1)

    first = links.first
    print("第一条:", first.inner_text()[:40].replace("\n", " "))
    first.click()
    page.wait_for_timeout(3000)
    print("当前 URL:", page.url)
    text = page.inner_text("body")
    for keyword in ("总里程", "人均预算", "第 1 天", "到达", "门票"):
        print(f"  含『{keyword}』:", keyword in text)
    page.screenshot(path=OUT, full_page=True)
    print("ERRORS:", errors[:5])
    browser.close()
