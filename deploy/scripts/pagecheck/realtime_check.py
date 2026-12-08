import sys
from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:3001"

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=CHROME, headless=True)
    ctx = browser.new_context(
        viewport={"width": 1440, "height": 1100},
        permissions=["geolocation"],
        geolocation={"longitude": 118.796, "latitude": 32.060},
    )
    page = ctx.new_page()
    errors = []
    page.on("console", lambda m: errors.append(m.text) if m.type == "error" else None)
    page.goto(f"{BASE}/realtime", wait_until="networkidle")
    page.wait_for_timeout(2500)
    print("URL:", page.url)
    print("TITLE:", page.title())
    page.screenshot(path=r"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\scripts\pagecheck\realtime.png", full_page=True)
    body = page.inner_text("body")
    print("---- TEXT ----")
    print(body[:3000])
    print("---- ERRORS ----")
    print("\n".join(errors[:10]))
    browser.close()
