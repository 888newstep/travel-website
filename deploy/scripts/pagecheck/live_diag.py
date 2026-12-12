"""线上登录页诊断：是否白屏、控制台报错、DOM 结构。"""
import sys
from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://100.80.77.105:8096"
OUT = r"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\scripts\pagecheck"

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=CHROME, headless=True)
    page = browser.new_context(viewport={"width": 1440, "height": 1000}).new_page()
    errors, failed = [], []
    page.on("console", lambda m: errors.append(m.text) if m.type == "error" else None)
    page.on("pageerror", lambda e: errors.append(f"PAGEERROR {e}"))
    page.on("response", lambda r: failed.append(f"{r.status} {r.url}") if r.status >= 400 else None)
    page.goto(f"{BASE}/login", wait_until="networkidle")
    page.wait_for_timeout(2500)
    print("URL:", page.url)
    print("body 文本长度:", len(page.inner_text("body")))
    print("input 数量:", page.locator("input").count())
    for i in range(page.locator("input").count()):
        el = page.locator("input").nth(i)
        print(f"  input[{i}] type={el.get_attribute('type')} placeholder={el.get_attribute('placeholder')}")
    print("控制台错误:", errors[:5] or "无")
    print("4xx/5xx 请求:")
    for item in failed[:8]:
        print("  ", item)
    page.screenshot(path=fr"{OUT}\live-diag-login.png")
    browser.close()
