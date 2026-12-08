"""验证两处交互（第二版）：
1) 周边推荐卡片点击后抽屉标题换成周边景点、返回按钮带上原名、点返回能回到原景点
2) 美食快捷筛选：口味能筛掉、评分能筛掉并排序、营业中在凌晨时段能筛掉大半
"""
import sys

from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:3001"
OUT = r"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\scripts\pagecheck"

DRAWER_TITLE = "div[role='dialog'] h2, div[role='dialog'] h3, [class*='drawer'] h2"


def drawer_title(page):
    for selector in (DRAWER_TITLE, "h2", "h3"):
        nodes = page.locator(selector)
        if nodes.count():
            return [nodes.nth(i).inner_text() for i in range(min(nodes.count(), 3))]
    return []


with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=CHROME, headless=True)

    print("=== 1. 周边推荐可点击 ===")
    ctx = browser.new_context(viewport={"width": 1440, "height": 1200})
    ctx.add_init_script(
        "localStorage.setItem('travel.userCity', JSON.stringify({cityId: 10, name: '南京', source: 'MANUAL'}));"
    )
    page = ctx.new_page()
    page.goto(f"{BASE}/attractions", wait_until="networkidle")
    page.wait_for_timeout(2500)
    page.get_by_role("button", name="查看详情").first.click()
    page.wait_for_timeout(3000)

    title_before = page.locator("h2").first.inner_text()
    nearby = page.locator("button[title='查看景点详情']")
    print("抽屉标题:", title_before, "| 可点击周边卡片:", nearby.count())
    nearby.first.click()
    page.wait_for_timeout(3000)
    title_after = page.locator("h2").first.inner_text()
    back = page.get_by_role("button", name="← 返回 ")
    print("点击周边后标题:", title_after, "| 有变化:", title_before != title_after)
    print("返回按钮:", back.first.inner_text() if back.count() else "未出现")
    page.screenshot(path=fr"{OUT}\nearby-clicked.png", full_page=False)
    if back.count():
        back.first.click()
        page.wait_for_timeout(2500)
        print("点返回后标题:", page.locator("h2").first.inner_text(), "（应回到", title_before, "）")
    ctx.close()

    print()
    print("=== 2a. 美食：口味 + 评分 ===")
    ctx2 = browser.new_context(viewport={"width": 1440, "height": 1200})
    ctx2.add_init_script(
        "localStorage.setItem('travel.userCity', JSON.stringify({cityId: 10, name: '南京', source: 'MANUAL'}));"
    )
    page2 = ctx2.new_page()
    page2.goto(f"{BASE}/restaurants", wait_until="networkidle")
    page2.wait_for_timeout(2500)

    def cards(pg=page2):
        return pg.locator("article").count()

    def first_rating(pg=page2):
        text = pg.locator("article").first.inner_text()
        for token in text.split():
            if token.replace(".", "").isdigit() and 3 < float(token) <= 5:
                return token
        return "?"

    print("初始:", cards(), "家 | 第一家评分:", first_rating())

    page2.get_by_role("button", name="再看评分").first.click()
    page2.wait_for_timeout(900)
    print("点『再看评分』:", cards(), "家 | 第一家评分:", first_rating(), "| 摘要:", "已筛选：" in page2.inner_text("body"))

    page2.get_by_role("button", name="先看口味").first.click()
    page2.wait_for_timeout(900)
    print("再点『先看口味』:", cards(), "家")

    page2.get_by_role("button", name="清除筛选").first.click()
    page2.wait_for_timeout(900)
    print("清除筛选:", cards(), "家")
    ctx2.close()

    print()
    print("=== 2b. 美食：凌晨 4:30 测『确认营业』 ===")
    ctx3 = browser.new_context(viewport={"width": 1440, "height": 1200})
    ctx3.add_init_script(
        """
        localStorage.setItem('travel.userCity', JSON.stringify({cityId: 10, name: '南京', source: 'MANUAL'}));
        // 固定到凌晨 4:30，此时绝大多数餐厅未开门，用来验证「确认营业」是真的在算时间
        (() => {
          const RealDate = Date;
          const fixed = new RealDate();
          fixed.setHours(4, 30, 0, 0);
          class FakeDate extends RealDate {
            constructor(...args) { if (args.length === 0) { super(fixed.getTime()); } else { super(...args); } }
            static now() { return fixed.getTime(); }
          }
          window.Date = FakeDate;
        })();
        """
    )
    page3 = ctx3.new_page()
    page3.goto(f"{BASE}/restaurants", wait_until="networkidle")
    page3.wait_for_timeout(2500)
    before = page3.locator("article").count()
    page3.get_by_role("button", name="确认营业").first.click()
    page3.wait_for_timeout(900)
    after = page3.locator("article").count()
    print(f"凌晨时段：筛选前 {before} 家 → 筛选后 {after} 家（应显著减少）")
    page3.screenshot(path=fr"{OUT}\food-open-filter.png", full_page=True)
    ctx3.close()

    browser.close()
