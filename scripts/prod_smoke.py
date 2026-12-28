# -*- coding: utf-8 -*-
"""
生产化演练验证脚本（Nginx 静态站点 + /prod-api 反向代理 + 真实登录/导出）
前提：本机 Nginx（deploy/nginx/nginx.local.conf）已启动在 http://127.0.0.1:8088，后端 8080 已启动
用法：python prod_smoke.py [base_url]
输出：prod_smoke_result.json（同目录）
"""
import json
import os
import sys
import time
from playwright.sync_api import sync_playwright

BASE = sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:8088"
HERE = os.path.dirname(os.path.abspath(__file__))
result = {"baseUrl": BASE, "time": time.strftime("%Y-%m-%d %H:%M:%S"), "steps": [], "consoleErrors": []}


def add(name, ok, detail=""):
    result["steps"].append({"name": name, "ok": bool(ok), "detail": str(detail)})
    print(("PASS " if ok else "FAIL ") + name + (" | " + str(detail) if detail else ""))


def login(page, user, pwd="admin123"):
    page.goto(BASE + "/login", wait_until="networkidle")
    page.fill('input[placeholder="账号"]', user)
    page.fill('input[placeholder="密码"]', pwd)
    page.keyboard.press("Enter")
    page.wait_for_url("**/index**", timeout=20000)
    page.wait_for_timeout(1500)


def main():
    errors = []
    with sync_playwright() as p:
        browser = p.chromium.launch(channel="chrome", headless=True, args=["--window-size=1680,1000"])
        ctx = browser.new_context(viewport={"width": 1680, "height": 950}, locale="zh-CN", accept_downloads=True)
        page = ctx.new_page()
        page.on("pageerror", lambda e: errors.append("[pageerror] " + str(e)))
        page.on("console", lambda m: errors.append("[console.error] " + m.text) if m.type == "error" else None)

        # 1. 直接访问前端路由（SPA 回退）并完成登录
        page.goto(BASE + "/lab/dashboard", wait_until="networkidle")
        page.wait_for_timeout(800)
        add("SPA 路由直接访问回退到登录页", "/login" in page.url, page.url)

        login(page, "admin")
        add("管理员经 Nginx /prod-api 登录成功", "/index" in page.url, page.url)

        # 2. 看板（生产包）
        page.goto(BASE + "/lab/dashboard", wait_until="networkidle")
        page.wait_for_timeout(2500)
        body = page.inner_text("body")
        add("管理端看板核心指标渲染", ("45.49" in body) and ("设备资产总览" in body) and ("最新待审批预约" in body), "资产总值 45.49 万 / 待审批清单")
        add("看板 6 个 ECharts 图表渲染", page.locator(".chart canvas").count() == 6, "canvas=" + str(page.locator(".chart canvas").count()))

        # 3. 设备台账导出（POST /prod-api/lab/equipment/export 经 Nginx 代理下载）
        page.goto(BASE + "/lab/equipment", wait_until="networkidle")
        page.wait_for_timeout(1200)
        with page.expect_download(timeout=15000) as dl:
            page.locator("button", has_text="导出台账").click()
        d = dl.value
        out = os.path.join(HERE, "_download_check.xlsx")
        d.save_as(out)
        size = os.path.getsize(out)
        os.remove(out)
        add("设备台账导出经 Nginx 代理下载成功", size > 5000, d.suggested_filename + " " + str(size) + " 字节")

        # 4. 直接刷新前端子路由（SPA history 模式）
        page.goto(BASE + "/lab/audit", wait_until="networkidle")
        page.wait_for_timeout(1200)
        add("子路由 /lab/audit 刷新不 404 且数据加载", "待审批" in page.inner_text("body") and page.locator("tr.audit-row-pending").count() > 0,
            "待审批行=" + str(page.locator("tr.audit-row-pending").count()))

        # 5. 学生账号登录视角
        ctx2 = browser.new_context(viewport={"width": 1680, "height": 950}, locale="zh-CN")
        page2 = ctx2.new_page()
        page2.on("pageerror", lambda e: errors.append("[stu pageerror] " + str(e)))
        page2.on("console", lambda m: errors.append("[stu console.error] " + m.text) if m.type == "error" else None)
        login(page2, "student03")
        page2.goto(BASE + "/lab/dashboard", wait_until="networkidle")
        page2.wait_for_timeout(2200)
        b2 = page2.inner_text("body")
        add("学生端看板个人面板渲染", ("我的进度" in b2) and ("我的最近预约" in b2) and ("陈思远" in b2), "student03 陈思远")
        add("学生端看板图表渲染", page2.locator(".chart canvas").count() == 6, "canvas=" + str(page2.locator(".chart canvas").count()))

        browser.close()

    result["consoleErrors"] = errors
    passed = sum(1 for s in result["steps"] if s["ok"])
    result["passed"] = passed
    result["total"] = len(result["steps"])
    add("浏览器控制台无报错", len(errors) == 0, str(errors[:3]) if errors else "0 error")
    result["passed"] = sum(1 for s in result["steps"] if s["ok"])
    result["total"] = len(result["steps"])
    with open(os.path.join(HERE, "prod_smoke_result.json"), "w", encoding="utf-8") as f:
        json.dump(result, f, ensure_ascii=False, indent=2)
    print("\n合计：%d/%d 通过" % (result["passed"], result["total"]))
    sys.exit(0 if result["passed"] == result["total"] else 1)


if __name__ == "__main__":
    main()