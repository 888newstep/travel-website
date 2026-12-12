"""回车应等价于点「查询」。"""
import sys
from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:3000"

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=CHROME, headless=True)
    ctx = browser.new_context(viewport={"width": 1440, "height": 1000})
    page = ctx.new_page()
    hits = []
    page.on("request", lambda r: hits.append(r.url.split("/api")[-1]) if "/api/restaurants" in r.url else None)

    page.goto(f"{BASE}/login", wait_until="networkidle")
    page.fill('input[type="text"]', "zhangsan")
    page.fill('input[type="password"]', "123456")
    page.click('button[type="submit"]')
    page.wait_for_timeout(2200)
    page.evaluate("localStorage.setItem('travel.userCity', JSON.stringify({cityId:10,name:'南京',source:'MANUAL'}))")
    page.goto(f"{BASE}/restaurants", wait_until="networkidle")
    page.wait_for_timeout(1800)
    print("初始卡片:", page.locator("article").count())

    before = len(hits)
    box = page.locator("input[placeholder*='搜索餐厅']")
    box.fill("鸭血")
    box.press("Enter")
    page.wait_for_timeout(2200)
    print("回车后新增请求:", len(hits) - before, "| 结果卡片:", page.locator("article").count())
    browser.close()
