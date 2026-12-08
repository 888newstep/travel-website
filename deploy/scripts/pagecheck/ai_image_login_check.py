"""识图端到端：登录态确认 + 上传头/状态码抓包 + 识别结果。
用法: python ai_image_login_check.py [baseUrl]
"""
import json
import sys

from playwright.sync_api import sync_playwright

CHROME = r"C:\Users\xiaohongfu\AppData\Local\ms-playwright\chromium-1234\chrome-win64\chrome.exe"
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:3002"
IMAGE = r"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\assets\food\rest-13.png"
OUT = r"C:\Users\xiaohongfu\IdeaProjects\travel\deploy\scripts\pagecheck"

logs = []

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=CHROME, headless=True)
    ctx = browser.new_context(viewport={"width": 1440, "height": 1200})
    page = ctx.new_page()
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))

    def on_request(req):
        if "image-analysis" in req.url or ("/users/login" in req.url):
            logs.append(("REQ", req.method, req.url.split("3002")[-1],
                         (req.headers.get("content-type") or "-"),
                         (req.headers.get("authorization") or "-")[:20]))

    def on_response(res):
        if "image-analysis" in res.url or ("/users/login" in res.url):
            body = ""
            try:
                body = res.text()[:160].replace("\n", " ")
            except Exception:
                pass
            logs.append(("RES", res.status, res.url.split("3002")[-1], body))

    page.on("request", on_request)
    page.on("response", on_response)

    # 1) 登录
    page.goto(f"{BASE}/login", wait_until="networkidle")
    page.fill('input[type="text"], input[name="username"]', "zhangsan")
    page.fill('input[type="password"]', "123456")
    page.click('button[type="submit"]')
    page.wait_for_timeout(3000)
    token = page.evaluate("localStorage.getItem('token')")
    print("登录后 URL:", page.url)
    print("token 是否存在:", bool(token), "长度:", len(token) if token else 0)
    if not token:
        body_now = page.inner_text("body")
        errs = page.locator("div.border-red-200").all_inner_texts()
        print("登录错误提示:", errs or "无")
        print("提交按钮文案:", page.locator("button[type=submit]").inner_text())
        for entry in logs:
            print(entry)
        page.screenshot(path=fr"{OUT}\ai-login-failed.png", full_page=True)
        browser.close()
        sys.exit(1)

    # 2) 进 AI 页
    page.goto(f"{BASE}/ai-chat", wait_until="networkidle")
    page.wait_for_timeout(2000)
    body = page.inner_text("body")
    print("有『功能导航』标题:", "功能导航" in body)
    print("有『推荐使用方式』:", "推荐使用方式" in body)
    print("识图提示:", [l for l in body.split("\n") if "多模态" in l or "百度" in l])

    # 3) 上传识别
    page.get_by_role("button", name="识图", exact=True).first.click()
    page.wait_for_timeout(600)
    page.locator("input[type='file']").set_input_files(IMAGE)
    page.wait_for_timeout(1000)
    print("预览图出现:", page.locator("img[alt='待识别图片预览']").count())
    page.get_by_role("button", name="开始识别").first.click()
    # 模型首次思考可达 40-60s：轮询到按钮回到「开始识别」为止，最多 120s
    for _ in range(60):
        if "识别中" not in page.get_by_role("button", name="开始识别").first.inner_text():
            break
        page.wait_for_timeout(2000)
    page.wait_for_timeout(1500)

    print()
    print("=== 抓包 ===")
    for entry in logs:
        print(entry)
    print()
    body_after = page.inner_text("body")
    hit = [l for l in body_after.split("\n") if ("湘菜" in l or "炊烟" in l or "识别结果" in l or "失败" in l)]
    print("结果片段:", hit[:6] or "（未看到结果）")
    page.screenshot(path=fr"{OUT}\ai-image-upload.png", full_page=True)
    print("页面错误:", errors[:3] or "无")
    browser.close()
