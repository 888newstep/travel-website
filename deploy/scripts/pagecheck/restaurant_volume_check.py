"""扩充数据后的美食页检查：卡片数量、图片成功率、菜系标签、筛选是否还能用。"""
import sys, time

from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://100.80.77.105:8096"
OUT = r"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\scripts\pagecheck"

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=CHROME, headless=True)
    ctx = browser.new_context(viewport={"width": 1440, "height": 1000})
    page = ctx.new_page()

    page.goto(f"{BASE}/login", wait_until="networkidle")
    page.fill('input[type="text"]', "zhangsan")
    page.fill('input[type="password"]', "123456")
    page.click('button[type="submit"]')
    page.wait_for_timeout(2500)
    page.evaluate("localStorage.setItem('travel.userCity', JSON.stringify({cityId:10,name:'南京',source:'MANUAL'}))")

    started = time.time()
    page.goto(f"{BASE}/restaurants", wait_until="networkidle")
    page.wait_for_timeout(2500)
    elapsed = round(time.time() - started, 1)

    cards = page.locator("article")
    body = page.inner_text("body")
    stats = [line for line in body.split("\n") if line.strip() == "餐厅数"]
    print("加载耗时(含 networkidle):", elapsed, "s")
    print("餐厅卡片数:", cards.count())
    imgs = page.locator("article img")
    loaded = imgs.evaluate_all("els => els.filter(e => e.complete && e.naturalWidth > 0).length")
    print("卡片图片(首屏后):", imgs.count(), "张，成功加载", loaded)
    # 图片是 loading=lazy：滚动到底触发剩余加载，再看真实成功率
    for _ in range(8):
        page.mouse.wheel(0, 1200)
        page.wait_for_timeout(700)
    page.wait_for_timeout(2500)
    loaded_all = page.locator("article img").evaluate_all("els => els.filter(e => e.complete && e.naturalWidth > 0).length")
    print("滚动后图片:", page.locator("article img").count(), "张，成功加载", loaded_all)
    chips = page.locator("button", has_text="热门") if False else None
    hot = [t for t in page.locator("button").all_inner_texts() if t.startswith("热门") or t.startswith("口味")]
    print("热门菜系 chips:", hot[:8])
    page.screenshot(path=fr"{OUT}\restaurants-volume.png", full_page=False)

    # 口味筛选：点第一张筛选卡
    page.get_by_role("button", name="先看口味").first.click()
    page.wait_for_timeout(1500)
    body2 = page.inner_text("body")
    filtered = [line for line in body2.split("\n") if "已筛选" in line]
    print("口味筛选后:", filtered[:2], "| 卡片数:", page.locator("article").count())

    # 清除后确认回到全量
    page.get_by_role("button", name="清除筛选").first.click()
    page.wait_for_timeout(1200)
    print("清除筛选后卡片数:", page.locator("article").count())
    page.screenshot(path=fr"{OUT}\restaurants-volume-filtered.png", full_page=False)
    browser.close()
