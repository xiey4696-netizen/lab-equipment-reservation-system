# -*- coding: utf-8 -*-
"""
实验室设备预约与借用管理系统 —— 前端页面截图与冒烟校验脚本
使用 Playwright + 本机 Chrome（headless）登录系统并逐页截图（优化后共 13 张）
用法：python ui_screenshots.py [输出目录]
默认输出到：项目根目录/交付材料/运行截图
"""
import os
import sys
from playwright.sync_api import sync_playwright

BASE = "http://127.0.0.1:5173"
OUT_DIR = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "交付材料", "运行截图")
os.makedirs(OUT_DIR, exist_ok=True)


def login(page, user, pwd="admin123"):
    page.goto(BASE + "/login", wait_until="networkidle")
    page.fill('input[placeholder="账号"]', user)
    page.fill('input[placeholder="密码"]', pwd)
    page.keyboard.press("Enter")
    page.wait_for_url("**/index**", timeout=20000)
    page.wait_for_timeout(1500)


def shot(page, name, full=False):
    page.screenshot(path=os.path.join(OUT_DIR, name + ".png"), full_page=full)
    print("已截图", name + ".png")


def scroll_main(page, top=None):
    page.evaluate(
        """(top) => {
            const main = document.querySelector('.app-main');
            if (main) { main.scrollTop = (top === null ? main.scrollHeight : top); }
            window.scrollTo(0, top === null ? document.body.scrollHeight : top);
        }""", top)


def main():
    errors = []
    with sync_playwright() as p:
        browser = p.chromium.launch(channel="chrome", headless=True, args=["--window-size=1680,1050"])
        context = browser.new_context(viewport={"width": 1680, "height": 1000}, locale="zh-CN")
        page = context.new_page()
        page.on("pageerror", lambda e: errors.append("[pageerror] " + str(e)))
        page.on("console", lambda m: errors.append("[console." + m.type + "] " + m.text) if m.type == "error" else None)

        # 01 登录页
        page.goto(BASE + "/login", wait_until="networkidle")
        page.wait_for_timeout(800)
        shot(page, "01_登录页")

        # 登录管理员
        login(page, "admin")
        print("登录成功，当前地址：", page.url)

        # 02 管理端统计看板（上半部分）
        page.goto(BASE + "/lab/dashboard", wait_until="networkidle")
        page.wait_for_timeout(2600)
        scroll_main(page, 0)
        shot(page, "02_管理端统计看板")

        # 03 看板数据可视化图表（滚动到底部）
        scroll_main(page)
        page.wait_for_timeout(700)
        shot(page, "03_看板数据可视化图表")

        # 05 设备分类
        page.goto(BASE + "/lab/category", wait_until="networkidle")
        page.wait_for_timeout(1300)
        shot(page, "05_设备分类", full=True)

        # 06 实验室信息
        page.goto(BASE + "/lab/laboratory", wait_until="networkidle")
        page.wait_for_timeout(1300)
        shot(page, "06_实验室信息", full=True)

        # 07 设备台账
        page.goto(BASE + "/lab/equipment", wait_until="networkidle")
        page.wait_for_timeout(1300)
        shot(page, "07_设备台账", full=True)

        # 08 设备编辑弹窗（状态只读）
        page.locator(".el-table button", has_text="修改").first.click()
        page.wait_for_timeout(900)
        shot(page, "08_设备编辑状态只读")
        page.keyboard.press("Escape")
        page.wait_for_timeout(400)

        # 09 预约申请：新增弹窗时段联动与时长提示
        page.goto(BASE + "/lab/reservation", wait_until="networkidle")
        page.wait_for_timeout(1200)
        page.locator("button", has_text="新增预约").click()
        page.wait_for_timeout(800)
        page.locator(".el-dialog .el-form-item", has_text="使用日期").locator(".el-date-editor input").click()
        page.wait_for_timeout(500)
        page.locator(".el-picker-panel:visible td.available").first.click()
        page.wait_for_timeout(400)
        page.locator(".el-dialog .el-form-item", has_text="开始时段").locator(".el-select").click()
        page.wait_for_timeout(300)
        page.locator(".el-select-dropdown__item:visible", has_text="09:00").first.click()
        page.wait_for_timeout(300)
        page.locator(".el-dialog .el-form-item", has_text="结束时段").locator(".el-select").click()
        page.wait_for_timeout(300)
        page.locator(".el-select-dropdown__item:visible", has_text="12:00").first.click()
        page.wait_for_timeout(400)
        shot(page, "09_预约申请")
        page.keyboard.press("Escape")
        page.wait_for_timeout(300)
        # 关闭弹窗（避免遮罩残留）
        if page.locator(".el-dialog").count() > 0:
            page.keyboard.press("Escape")

        # 10 预约审批
        page.goto(BASE + "/lab/audit", wait_until="networkidle")
        page.wait_for_timeout(1300)
        shot(page, "10_预约审批", full=True)

        # 11 借用归还（逾期筛选）
        page.goto(BASE + "/lab/borrow?status=2", wait_until="networkidle")
        page.wait_for_timeout(1400)
        shot(page, "11_借用归还_逾期筛选", full=True)

        # 12 维修报修
        page.goto(BASE + "/lab/repair", wait_until="networkidle")
        page.wait_for_timeout(1300)
        shot(page, "12_维修报修", full=True)

        # 13 系统首页
        page.goto(BASE + "/index", wait_until="networkidle")
        page.wait_for_timeout(1500)
        shot(page, "13_系统首页")

        # 04 学生端统计看板
        ctx2 = browser.new_context(viewport={"width": 1680, "height": 1000}, locale="zh-CN")
        page2 = ctx2.new_page()
        page2.on("pageerror", lambda e: errors.append("[stu pageerror] " + str(e)))
        page2.on("console", lambda m: errors.append("[stu console." + m.type + "] " + m.text) if m.type == "error" else None)
        login(page2, "student03")
        page2.goto(BASE + "/lab/dashboard", wait_until="networkidle")
        page2.wait_for_timeout(2500)
        scroll_main(page2, 0)
        shot(page2, "04_学生端统计看板")

        browser.close()

    if errors:
        print("\n=== 浏览器控制台错误 ===")
        for e in errors[:30]:
            print(e)
    else:
        print("\n浏览器控制台无报错")


if __name__ == "__main__":
    main()