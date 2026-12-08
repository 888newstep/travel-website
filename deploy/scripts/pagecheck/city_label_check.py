"""检查各页城市显示是否正常（是否出现「城市 N」占位）。"""
import sys

from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:3000"
OUT = r"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\scripts\pagecheck"

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=CHROME, headless=True)
    ctx = browser.new_context(viewport={"width": 1440, "height": 1000})
    page = ctx.new_page()
    logs = []
    page.on("response", lambda r: logs.append((r.status, r.url.split("/api")[-1])) if "/api/cities" in r.url or "/api/restaurants" in r.url else None)

    page.goto(f"{BASE}/login", wait_until="networkidle")
    page.fill('input[type="text"]', "zhangsan")
    page.fill('input[type="password"]', "123456")
    page.click('button[type="submit"]')
    page.wait_for_timeout(2500)

    for path in ("/restaurants", "/attractions", "/realtime"):
        page.goto(f"{BASE}{path}", wait_until="networkidle")
        page.wait_for_timeout(2500)
        body = page.inner_text("body")
        placeholders = [line for line in body.split("\n") if "城市 " in line and any(ch.isdigit() for ch in line)]
        print(f"--- {path}")
        print("  城市占位行:", placeholders[:4] or "无")
        sel = page.locator("select").first
        if sel.count():
            print("  下拉当前显示:", sel.evaluate("el => el.options[el.selectedIndex]?.textContent"),
                  "| value:", sel.input_value(),
                  "| 选项数:", sel.evaluate("el => el.options.length"))
        page.screenshot(path=fr"{OUT}\city-{path.strip('/')}.png", full_page=False)
    print()
    print("接口:", logs[-8:])
    browser.close()
