"""未提交重构的行为验证：搜索需点查询才发请求、重置回全量、抽屉 ESC 关闭。"""
import sys
from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:3000"
OUT = r"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\scripts\pagecheck"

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
    base_cards = page.locator("article").count()
    print("初始卡片:", base_cards, "| 初始请求:", len(hits))

    before = len(hits)
    search = page.locator("input[placeholder*='搜索餐厅']")
    search.fill("鸭血")
    page.wait_for_timeout(1500)
    print("只输入不点查询，新增请求:", len(hits) - before, "（应为 0）")

    page.get_by_role("button", name="查询").first.click()
    page.wait_for_timeout(2000)
    print("点查询后新增请求:", len(hits) - before, "| 结果卡片:", page.locator("article").count())
    body = page.inner_text("body")
    print("搜索状态:", [l for l in body.split("\n") if "关键词" in l][:1])

    page.get_by_role("button", name="重置").first.click()
    page.wait_for_timeout(1800)
    print("重置后卡片:", page.locator("article").count(), "| 输入框:", search.input_value() == "")

    # 抽屉：ESC 关闭
    page.goto(f"{BASE}/attractions", wait_until="networkidle")
    page.wait_for_timeout(2000)
    page.get_by_role("button", name="查看详情").first.click()
    page.wait_for_timeout(1200)
    print("抽屉打开:", page.locator("section[role='dialog']").count())
    page.keyboard.press("Escape")
    page.wait_for_timeout(600)
    print("ESC 后抽屉:", page.locator("section[role='dialog']").count(), "（应为 0）")
    page.screenshot(path=fr"{OUT}\refactor-check.png")
    browser.close()
