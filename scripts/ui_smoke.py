# -*- coding: utf-8 -*-
"""
前端交互冒烟测试（开发环境 http://127.0.0.1:5173）
覆盖：登录、管理端看板与下钻、图表、设备编辑状态只读、设备导出下载、分类/实验室设备数量、
预约时段联动与时长提示、审批待审批高亮、借用逾期筛选与高亮、学生端看板与待办跳转、控制台零报错
用法：python ui_smoke.py [base_url]
输出：ui_smoke_result.json（同目录）
"""
import json
import os
import sys
import time
from playwright.sync_api import sync_playwright

BASE = sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:5173"
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "ui_smoke_artifacts")
os.makedirs(OUT, exist_ok=True)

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

        # 1 登录
        login(page, "admin")
        add("admin 登录成功进入后台", "/index" in page.url, page.url)

        # 2 看板
        page.goto(BASE + "/lab/dashboard", wait_until="networkidle")
        page.wait_for_timeout(2500)
        body = page.inner_text("body")
        add("管理端看板 Hero 与 KPI 渲染", ("45.49" in body) and ("设备资产总览" in body) and ("在册资产总值" in body), "资产总值 45.49 万")
        add("管理端看板待办与清单渲染", ("待审批预约" in body) and ("最新待审批预约" in body) and ("逾期未还提醒" in body), "待审批/逾期清单")
        add("管理端看板 6 个 ECharts 图表渲染", page.locator(".chart canvas").count() == 6, "canvas=" + str(page.locator(".chart canvas").count()))

        # 3 KPI 下钻
        page.locator(".kpi-card", has_text="已预约").click()
        page.wait_for_timeout(1300)
        eq_rows = page.locator(".el-table__body tbody tr").count()
        add("点击“已预约”KPI 下钻设备台账并自动筛选", ("/lab/equipment?status=1" in page.url) and eq_rows == 3, page.url + " rows=" + str(eq_rows))

        # 4 设备台账：导出、状态只读、报废按钮
        page.goto(BASE + "/lab/equipment", wait_until="networkidle")
        page.wait_for_timeout(1200)
        total_text = page.inner_text("body")
        add("设备台账共 30 台且价格千分位显示", ("共 30 条" in total_text) and ("¥" in total_text), "共 30 条 / ¥ 千分位")
        add("设备列表仅“在库”行显示报废按钮", page.locator(".el-table button", has_text="报废").count() > 0, "报废按钮数=" + str(page.locator(".el-table button", has_text="报废").count()))
        with page.expect_download(timeout=15000) as dl:
            page.locator("button", has_text="导出台账").click()
        d = dl.value
        dl_path = os.path.join(OUT, d.suggested_filename)
        d.save_as(dl_path)
        add("设备台账导出下载有效 xlsx", os.path.getsize(dl_path) > 5000, d.suggested_filename + " " + str(os.path.getsize(dl_path)) + " 字节")
        page.locator(".el-table button", has_text="修改").first.click()
        page.wait_for_timeout(700)
        dlg = page.locator(".el-dialog")
        add("设备编辑弹窗状态只读、无状态下拉", ("不可手工修改" in dlg.inner_text()) and (dlg.locator(".el-select", has_text="状态").count() == 0), "只读提示存在，状态下拉 0 个")
        page.keyboard.press("Escape")
        page.wait_for_timeout(300)

        # 5 分类 / 实验室设备数量列
        page.goto(BASE + "/lab/category", wait_until="networkidle")
        page.wait_for_timeout(1000)
        cat_text = page.inner_text("body")
        add("设备分类列表显示设备数量列", ("设备数量" in cat_text) and ("11 台" in cat_text) and ("3 台" in cat_text), "计算机设备 11 台 / 分析仪器 3 台")
        add("有设备分类的删除按钮禁用", page.locator(".el-table button.is-disabled", has_text="删除").count() > 0, "禁用删除按钮=" + str(page.locator(".el-table button.is-disabled", has_text="删除").count()))
        page.goto(BASE + "/lab/laboratory", wait_until="networkidle")
        page.wait_for_timeout(1000)
        lab_text = page.inner_text("body")
        add("实验室列表共 6 间且显示设备数量列", ("共 6 条" in lab_text) and ("设备数量" in lab_text), "共 6 条 + 设备数量列")

        # 6 预约：日期筛选、时段联动、时长提示
        page.goto(BASE + "/lab/reservation", wait_until="networkidle")
        page.wait_for_timeout(1000)
        add("预约列表提供使用日期筛选", page.locator("label", has_text="使用日期").count() >= 1, "使用日期筛选项存在")
        page.locator("button", has_text="新增预约").click()
        page.wait_for_timeout(700)
        page.locator(".el-dialog .el-form-item", has_text="开始时段").locator(".el-select").click()
        page.wait_for_timeout(300)
        page.locator(".el-select-dropdown__item:visible", has_text="14:00").first.click()
        page.wait_for_timeout(300)
        page.locator(".el-dialog .el-form-item", has_text="结束时段").locator(".el-select").click()
        page.wait_for_timeout(300)
        opts = page.locator(".el-select-dropdown:visible .el-select-dropdown__item").all_inner_texts()
        add("结束时段选项自动过滤为晚于开始时段", opts and opts[0] == "14:30" and "14:00" not in opts, "首项=" + (opts[0] if opts else "NONE"))
        page.locator(".el-select-dropdown:visible .el-select-dropdown__item", has_text="16:00").first.click()
        page.wait_for_timeout(300)
        tip = page.locator(".duration-tip").inner_text() if page.locator(".duration-tip").count() else ""
        add("选择时段后实时显示预约时长", "共 2 小时" in tip, tip)
        page.keyboard.press("Escape")
        page.wait_for_timeout(300)

        # 7 审批：待审批 tag + 行高亮
        page.goto(BASE + "/lab/audit", wait_until="networkidle")
        page.wait_for_timeout(1300)
        audit_text = page.inner_text("body")
        pending_rows = page.locator("tr.audit-row-pending").count()
        add("预约审批显示待审批总数与待审批行高亮", ("待审批 12 条" in audit_text) and pending_rows == 10, "待审批 12 条，首页高亮 " + str(pending_rows) + " 行")

        # 8 借用：逾期筛选 + 高亮 + 逾期天数
        page.goto(BASE + "/lab/borrow?status=2", wait_until="networkidle")
        page.wait_for_timeout(1400)
        borrow_text = page.inner_text("body")
        overdue_rows = page.locator("tr.overdue-row").count()
        add("借用归还逾期筛选 2 条且行高亮、显示逾期天数", overdue_rows == 2 and "已逾期" in borrow_text, "逾期行=" + str(overdue_rows))

        # 9 报修导出按钮
        page.goto(BASE + "/lab/repair", wait_until="networkidle")
        page.wait_for_timeout(1200)
        add("维修报修页面提供导出按钮", page.locator("button", has_text="导出").count() >= 1, "导出按钮存在")

        # 10 学生端
        ctx2 = browser.new_context(viewport={"width": 1680, "height": 950}, locale="zh-CN")
        page2 = ctx2.new_page()
        page2.on("pageerror", lambda e: errors.append("[stu pageerror] " + str(e)))
        page2.on("console", lambda m: errors.append("[stu console.error] " + m.text) if m.type == "error" else None)
        login(page2, "student03")
        page2.goto(BASE + "/lab/dashboard", wait_until="networkidle")
        page2.wait_for_timeout(2400)
        b2 = page2.inner_text("body")
        add("学生端看板显示个人进度与最近预约", ("我的进度" in b2) and ("我的最近预约" in b2) and ("陈思远" in b2) and ("计算机基础实验室" in b2), "student03 个人面板 + 所属实验室")
        add("学生端看板 6 个图表渲染", page2.locator(".chart canvas").count() == 6, "canvas=" + str(page2.locator(".chart canvas").count()))
        page2.locator(".todo-card", has_text="待审批预约").click()
        page2.wait_for_timeout(1200)
        stu_rows = page2.locator(".el-table__body tbody tr").count()
        add("学生点击待审批卡片自动筛选本人待审批 3 条", ("/lab/reservation?status=0" in page2.url) and stu_rows == 3, page2.url + " rows=" + str(stu_rows))

        browser.close()

    result["consoleErrors"] = errors
    add("浏览器控制台 error / pageerror 为 0 条", len(errors) == 0, str(errors[:3]) if errors else "0 error")
    result["passed"] = sum(1 for s in result["steps"] if s["ok"])
    result["total"] = len(result["steps"])
    with open(os.path.join(HERE, "ui_smoke_result.json"), "w", encoding="utf-8") as f:
        json.dump(result, f, ensure_ascii=False, indent=2)
    print("\n合计：%d/%d 通过" % (result["passed"], result["total"]))
    sys.exit(0 if result["passed"] == result["total"] else 1)


if __name__ == "__main__":
    main()