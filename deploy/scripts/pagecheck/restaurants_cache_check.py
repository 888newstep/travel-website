"""二次访问（图片已进服务端缓存）时的耗时。"""
import sys, time
from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://100.80.77.105:8096"

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=CHROME, headless=True)
    ctx = browser.new_context(viewport={"width": 1440, "height": 1000})
    page = ctx.new_page()
    page.goto(f"{BASE}/login", wait_until="networkidle")
    page.fill('input[type="text"]', "zhangsan")
    page.fill('input[type="password"]', "123456")
    page.click('button[type="submit"]')
    page.wait_for_timeout(2000)
    page.evaluate("localStorage.setItem('travel.userCity', JSON.stringify({cityId:10,name:'南京',source:'MANUAL'}))")
    for label in ("第一次", "第二次"):
        started = time.time()
        page.goto(f"{BASE}/restaurants", wait_until="networkidle")
        page.wait_for_timeout(1200)
        print(label, round(time.time() - started, 1), "s | 卡片", page.locator("article").count())
    browser.close()
