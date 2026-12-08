"""验证 AI 助手页：
1) 能力切换条已压缩（5 个能力，不再有「功能导航」大标题）
2) 识图改成上传本地图片并能拿到识别结果
"""
import sys

from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:3002"
IMAGE = r"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\assets\food\rest-13.png"
OUT = r"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\scripts\pagecheck"

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=CHROME, headless=True)
    ctx = browser.new_context(viewport={"width": 1440, "height": 1200})
    page = ctx.new_page()
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))

    page.goto(f"{BASE}/login", wait_until="networkidle")
    page.fill('input[type="text"], input[name="username"]', "zhangsan")
    page.fill('input[type="password"]', "123456")
    page.click('button[type="submit"]')
    page.wait_for_timeout(2500)

    page.goto(f"{BASE}/ai-chat", wait_until="networkidle")
    page.wait_for_timeout(2000)

    body = page.inner_text("body")
    print("有『功能导航』标题:", "功能导航" in body)
    print("有『推荐使用方式』:", "推荐使用方式" in body)
    pills = page.locator("button[class*='tab-pill']")
    print("能力切换按钮数:", pills.count(), "->", [pills.nth(i).inner_text() for i in range(pills.count())])
    page.screenshot(path=fr"{OUT}\ai-chat-layout.png", full_page=False)

    print()
    print("=== 识图：上传本地图片 ===")
    page.get_by_role("button", name="识图", exact=True).first.click()
    page.wait_for_timeout(800)
    file_input = page.locator("input[type='file']")
    print("文件输入存在:", file_input.count())
    file_input.set_input_files(IMAGE)
    page.wait_for_timeout(1200)
    print("预览图出现:", page.locator("img[alt='待识别图片预览']").count())
    print("按钮文案:", page.get_by_role("button", name="开始识别").first.inner_text())
    page.get_by_role("button", name="开始识别").first.click()
    page.wait_for_timeout(20000)
    body_after = page.inner_text("body")
    hit = [line for line in body_after.split("\n") if ("湘菜" in line or "炊烟" in line or "识别结果" in line)]
    print("识别结果片段:", hit[:5] or "（未看到结果，检查是否超时）")
    page.screenshot(path=fr"{OUT}\ai-image-upload.png", full_page=True)
    print("页面错误:", errors[:3] or "无")
    browser.close()
