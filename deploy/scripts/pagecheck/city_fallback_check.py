"""验证城市/餐厅请求失败时的降级：不出现「城市 N」，能提示并重试恢复。"""
import sys

from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:3000"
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
    # 模拟截图里的场景：用户城市是南京（id=10）
    page.evaluate("localStorage.setItem('travel.userCity', JSON.stringify({cityId:10,name:'南京',source:'MANUAL'}))")

    blocked = {"on": True}

    def handler(route):
        if blocked["on"] and ("/api/cities" in route.request.url or "/api/restaurants" in route.request.url):
            route.fulfill(status=502, content_type="application/json", body='{"code":502,"message":"Bad Gateway"}')
        else:
            route.continue_()

    page.route("**/api/**", handler)

    page.goto(f"{BASE}/restaurants", wait_until="domcontentloaded")
    page.wait_for_timeout(3000)
    body = page.inner_text("body")
    sel = page.locator("select").first
    print("[故障中] 下拉显示:", sel.evaluate("el => el.options[el.selectedIndex]?.textContent"),
          "| 选项数:", sel.evaluate("el => el.options.length"))
    print("[故障中] 出现「城市 10」占位:", "城市 10" in body)
    print("[故障中] 城市列表错误提示:", "城市列表没加载出来" in body)
    print("[故障中] 餐厅加载失败提示:", "餐厅列表加载失败" in body)
    page.screenshot(path=fr"{OUT}\city-fallback-broken.png", full_page=False)

    # 恢复后分别点两个重试（城市列表 / 餐厅列表）
    blocked["on"] = False
    for _ in range(3):
        retry = page.get_by_role("button", name="重试")
        if not retry.count():
            break
        retry.first.click()
        page.wait_for_timeout(2000)
    page.wait_for_timeout(2500)
    body2 = page.inner_text("body")
    sel2 = page.locator("select").first
    print("[恢复后] 下拉显示:", sel2.evaluate("el => el.options[el.selectedIndex]?.textContent"),
          "| 选项数:", sel2.evaluate("el => el.options.length"))
    print("[恢复后] 餐厅卡片数:", page.locator("article").count())
    print("[恢复后] 仍有错误提示:", ("加载失败" in body2) or ("没加载出来" in body2))
    page.screenshot(path=fr"{OUT}\city-fallback-ok.png", full_page=False)
    browser.close()
