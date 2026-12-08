"""线上站点冒烟：主要页面能打开、无「请求失败/暂无权限」、关键内容渲染出来。"""
import sys

from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://100.80.77.105:8096"
OUT = r"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\scripts\pagecheck"

PAGES = [
    ("/", "首页"),
    ("/attractions", "景点"),
    ("/restaurants", "美食"),
    ("/realtime", "实时"),
    ("/routes", "路线"),
    ("/ai-chat", "AI 助手"),
]

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=CHROME, headless=True)
    ctx = browser.new_context(viewport={"width": 1440, "height": 1000})
    page = ctx.new_page()
    page.goto(f"{BASE}/login", wait_until="networkidle")
    page.fill('input[type="text"]', "zhangsan")
    page.fill('input[type="password"]', "123456")
    page.click('button[type="submit"]')
    page.wait_for_timeout(2500)

    for path, name in PAGES:
        page.goto(f"{BASE}{path}", wait_until="networkidle")
        page.wait_for_timeout(1800)
        body = page.inner_text("body")
        bad = [t for t in ("请求失败", "暂无权限访问", "加载失败", "Cannot read") if t in body]
        print(f"{name:6s} {path:14s} 长度={len(body):6d} 异常内容={bad or '无'}")
        page.screenshot(path=fr"{OUT}\live-{path.strip('/').replace('/','-') or 'home'}.png")
    browser.close()
