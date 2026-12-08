"""识图结果渲染检查（拦截接口返回固定响应，不依赖模型延迟）。

用来验证「结果里是正文，不是嵌套 JSON」：mock 的 details 结构与后端真实返回一致。
"""
import json
import sys

from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:3000"
IMAGE = r"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\assets\food\rest-13.png"
OUT = r"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\scripts\pagecheck"

BODY = "根据图片内容识别如下：\n\n### 地点与城市\n* 名称：炊烟时代（步行街店）\n* 所在城市：长沙\n\n### 显著特征\n- 巨大的白色粗体字「湘菜」\n- 底部标注「长沙 · 湘菜」"

payload = {
    "code": 200,
    "message": "图像分析成功",
    "data": {
        "success": True,
        "analysisType": "scene",
        "details": {"分析类型": "scene", "识别结果": BODY},
    },
}

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=CHROME, headless=True)
    ctx = browser.new_context(viewport={"width": 1440, "height": 1100})
    page = ctx.new_page()

    page.route(
        "**/api/ai/image-analysis/upload",
        lambda route: route.fulfill(status=200, content_type="application/json",
                                    body=json.dumps(payload, ensure_ascii=False)),
    )

    page.goto(f"{BASE}/login", wait_until="networkidle")
    page.fill('input[type="text"]', "zhangsan")
    page.fill('input[type="password"]', "123456")
    page.click('button[type="submit"]')
    page.wait_for_timeout(2500)

    page.goto(f"{BASE}/ai-chat", wait_until="networkidle")
    page.get_by_role("button", name="识图", exact=True).first.click()
    page.wait_for_timeout(600)
    page.locator("input[type='file']").set_input_files(IMAGE)
    page.wait_for_timeout(800)
    page.get_by_role("button", name="开始识别").first.click()
    page.wait_for_timeout(2500)

    text = page.inner_text("body")
    print("找到标题「地点与城市」:", "地点与城市" in text)
    print("正文可读（含炊烟时代）:", "炊烟时代" in text)
    print("无转义换行字面量 \\n:", "\\n" not in text)
    print("无嵌套 JSON 花括号:", '{"分析类型"' not in text)
    chip = page.locator("text=分析类型 · 场景识别").count()
    print("分析类型标签:", chip)
    page.screenshot(path=fr"{OUT}\ai-image-render.png", full_page=True)
    browser.close()
