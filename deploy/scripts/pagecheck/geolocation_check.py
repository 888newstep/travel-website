"""定位能力在 HTTP / localhost 两种来源下的表现。"""
import sys
from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
OUT = r"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\scripts\pagecheck"

CASES = [
    ("http://100.80.77.105:8096", "HTTP 公网 IP"),
    ("http://localhost:3000", "localhost"),
]

with sync_playwright() as p:
    for base, label in CASES:
        browser = p.chromium.launch(executable_path=CHROME, headless=True)
        ctx = browser.new_context(viewport={"width": 1400, "height": 900},
                                  permissions=["geolocation"],
                                  geolocation={"latitude": 32.0603, "longitude": 118.7969})
        page = ctx.new_page()
        page.goto(f"{base}/login", wait_until="networkidle")
        page.fill('input[type="text"]', "zhangsan")
        page.fill('input[type="password"]', "123456")
        page.click('button[type="submit"]')
        page.wait_for_timeout(2200)
        page.goto(f"{base}/", wait_until="networkidle")
        page.wait_for_timeout(1500)

        btn = page.get_by_role("button", name="使用当前位置")
        print(f"--- {label} ({base})")
        print("  按钮存在:", btn.count(), "| disabled:", btn.first.is_disabled())
        body = page.inner_text("body")
        hints = [line for line in body.split("\n") if "HTTP" in line or "定位" in line or "手动选择城市" in line]
        print("  页面提示:", hints[:3] or "无")
        if not btn.first.is_disabled():
            btn.first.click()
            page.wait_for_timeout(3500)
            body2 = page.inner_text("body")
            msg = [line for line in body2.split("\n") if "已定位" in line or "定位" in line]
            print("  点击后:", msg[:2])
            chip = [line for line in body2.split("\n") if line.startswith("当前城市")]
            print("  城市 chip:", chip[:1])
        page.screenshot(path=fr"{OUT}\geo-{'live' if '8096' in base else 'local'}.png")
        browser.close()
