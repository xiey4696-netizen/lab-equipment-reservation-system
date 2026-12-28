# -*- coding: utf-8 -*-
"""
实验室设备预约与借用管理系统 —— 后端接口自动化测试脚本
覆盖：登录鉴权、数据权限、设备分类/实验室/设备台账 CRUD、预约与审批、
借出与归还、维修报修、统计看板、定时任务等 50+ 条测试用例。
运行前请确保后端 8080 端口已启动、数据库为演示数据初始状态。
"""
import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

BASE = "http://127.0.0.1:8080"
OUT_FILE = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "api_test_results.json")

results = []


def api(method, path, token=None, data=None, params=None):
    url = BASE + path
    if params:
        url += "?" + urllib.parse.urlencode(params)
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = "Bearer " + token
    body = json.dumps(data, ensure_ascii=False).encode("utf-8") if data is not None else None
    req = urllib.request.Request(url, data=body, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=30) as resp:
            raw = resp.read().decode("utf-8")
            try:
                return resp.status, json.loads(raw)
            except Exception:
                return resp.status, {"raw": raw}
    except urllib.error.HTTPError as e:
        raw = e.read().decode("utf-8")
        try:
            return e.code, json.loads(raw)
        except Exception:
            return e.code, {"raw": raw}


def download(method, path, token=None, params=None):
    """下载类接口（导出 Excel），返回 (http_status, content_type, bytes, content_disposition)"""
    url = BASE + path
    if params:
        url += "?" + urllib.parse.urlencode(params)
    headers = {}
    if token:
        headers["Authorization"] = "Bearer " + token
    req = urllib.request.Request(url, data=(b"" if method == "POST" else None), headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            return resp.status, resp.headers.get("Content-Type", ""), resp.read(), resp.headers.get("Content-Disposition", "")
    except urllib.error.HTTPError as e:
        return e.code, e.headers.get("Content-Type", ""), e.read(), e.headers.get("Content-Disposition", "")


def record(tc_id, module, title, precondition, steps, expected, actual, passed):
    results.append({
        "id": tc_id, "module": module, "title": title, "precondition": precondition,
        "steps": steps, "expected": expected, "actual": actual,
        "result": "通过" if passed else "不通过"
    })
    print(("PASS " if passed else "FAIL ") + tc_id + " " + title + " | " + str(actual)[:120])


def login(username, password):
    _, body = api("POST", "/login", data={"username": username, "password": password, "code": "", "uuid": ""})
    return body


def msg(body):
    return str(body.get("msg", "") or body.get("raw", ""))


def main():
    tc = [0]

    def next_id():
        tc[0] += 1
        return "TC-%02d" % tc[0]

    # ------------------------------------------------------------------
    # 一、登录与权限控制
    # ------------------------------------------------------------------
    admin_body = login("admin", "admin123")
    admin_ok = admin_body.get("code") == 200 and bool(admin_body.get("token"))
    record(next_id(), "登录鉴权", "超级管理员账号登录成功",
           "系统已启动，账号 admin 存在", "POST /login 提交 admin/admin123",
           "返回 code=200 且携带 token", "code=%s，token=%s" % (admin_body.get("code"), "有" if admin_body.get("token") else "无"), admin_ok)
    admin = admin_body.get("token")

    bad_body = login("admin", "wrong_pass_123")
    record(next_id(), "登录鉴权", "错误密码登录失败",
           "账号 admin 存在", "POST /login 提交 admin/wrong_pass_123",
           "登录失败，code=500，提示密码错误", "code=%s，msg=%s" % (bad_body.get("code"), msg(bad_body)),
           bad_body.get("code") == 500)

    status, body = api("GET", "/lab/equipment/list")
    record(next_id(), "登录鉴权", "未携带 token 访问业务接口被拦截",
           "不携带 Authorization", "GET /lab/equipment/list",
           "返回 code=401，提示认证失败，无法访问系统资源", "HTTP %s，code=%s，msg=%s" % (status, body.get("code"), msg(body)),
           body.get("code") == 401 and "认证失败" in msg(body))

    stu_body = login("student01", "admin123")
    stu = stu_body.get("token")
    stu2_body = login("student02", "admin123")
    stu2 = stu2_body.get("token")
    mgr_body = login("labadmin", "admin123")
    mgr = mgr_body.get("token")
    record(next_id(), "登录鉴权", "学生与设备管理员演示账号均可正常登录",
           "student01、student02、labadmin 账号存在", "分别 POST /login 登录",
           "三个账号均返回 code=200 且携带 token",
           "student01=%s，student02=%s，labadmin=%s" % (stu_body.get("code"), stu2_body.get("code"), mgr_body.get("code")),
           bool(stu and stu2 and mgr))

    _, body = api("POST", "/lab/category", stu, {"categoryName": "学生越权分类", "orderNum": 99})
    record(next_id(), "权限控制", "学生角色无权限新增设备分类",
           "使用 student01 的 token", "POST /lab/category 新增分类",
           "拒绝访问，code=403", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 403)

    _, body = api("PUT", "/lab/reservation/approve", stu, {"reservationId": 7, "status": "1"})
    record(next_id(), "权限控制", "学生角色无权限审批预约",
           "使用 student01 的 token", "PUT /lab/reservation/approve 审批预约 7",
           "拒绝访问，code=403", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 403)

    _, body = api("GET", "/lab/reservation/list", stu, params={"pageNum": 1, "pageSize": 100})
    rows = body.get("rows", [])
    record(next_id(), "数据权限", "学生预约列表仅返回本人数据",
           "student01（用户ID=100）登录", "GET /lab/reservation/list?pageSize=100",
           "所有记录 applicantId 均为 100，共 11 条",
           "total=%s，applicantIds=%s" % (body.get("total"), sorted(set(r.get("applicantId") for r in rows))),
           body.get("total") == 11 and all(r.get("applicantId") == 100 for r in rows))

    _, body = api("GET", "/lab/reservation/list", stu2, params={"pageNum": 1, "pageSize": 100})
    rows = body.get("rows", [])
    record(next_id(), "数据权限", "另一学生账号仅能查看自己的预约",
           "student02（用户ID=102）登录", "GET /lab/reservation/list?pageSize=100",
           "total=2，applicantId 均为 102",
           "total=%s，applicantIds=%s" % (body.get("total"), sorted(set(r.get("applicantId") for r in rows))),
           body.get("total") == 2 and all(r.get("applicantId") == 102 for r in rows))

    _, body = api("GET", "/lab/reservation/12", stu)
    record(next_id(), "数据权限", "学生查看他人预约详情被拒绝",
           "预约 12 属于 student02", "student01 调用 GET /lab/reservation/12",
           "拒绝访问，提示“无权查看他人的预约信息”", "code=%s，msg=%s" % (body.get("code"), msg(body)),
           body.get("code") == 500 and "无权查看" in msg(body))

    _, body = api("GET", "/lab/reservation/list", admin, params={"pageNum": 1, "pageSize": 100})
    record(next_id(), "数据权限", "超级管理员可查看全部预约",
           "admin 登录", "GET /lab/reservation/list?pageSize=100",
           "total=44", "total=%s" % body.get("total"), body.get("total") == 44)

    _, body = api("GET", "/lab/borrow/list", stu2)
    b_total_2 = body.get("total")
    _, body = api("GET", "/lab/borrow/list", stu)
    b_total_1 = body.get("total")
    record(next_id(), "数据权限", "学生借用记录仅返回本人数据",
           "student01 有 5 条借用记录，student02 无借用记录", "分别查询 /lab/borrow/list",
           "student01 total=5，student02 total=0", "student01 total=%s，student02 total=%s" % (b_total_1, b_total_2),
           b_total_1 == 5 and b_total_2 == 0)

    _, body = api("GET", "/lab/repair/list", stu2)
    r_total_2 = body.get("total")
    _, body = api("GET", "/lab/repair/list", admin)
    r_total_all = body.get("total")
    record(next_id(), "数据权限", "学生报修记录仅返回本人数据",
           "student01 有 1 条报修记录，全库共 9 条", "student02 与 admin 分别查询 /lab/repair/list",
           "student02 total=0，admin total=9", "student02 total=%s，admin total=%s" % (r_total_2, r_total_all),
           r_total_2 == 0 and r_total_all == 9)

    # ------------------------------------------------------------------
    # 二、设备分类 / 实验室 / 设备台账 CRUD
    # ------------------------------------------------------------------
    _, body = api("POST", "/lab/category", admin, {"categoryName": "测试分类-信号源", "orderNum": 9, "status": "0", "remark": "接口测试"})
    record(next_id(), "设备分类", "新增设备分类成功", "admin 登录", "POST /lab/category", "code=200", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 200)
    _, body = api("GET", "/lab/category/list", admin, params={"categoryName": "测试分类-信号源"})
    cat_id = body["rows"][0]["categoryId"] if body.get("rows") else None

    _, body = api("POST", "/lab/category", admin, {"categoryName": "测试分类-信号源", "orderNum": 9})
    record(next_id(), "设备分类", "新增同名分类被拒绝", "已存在“测试分类-信号源”", "POST /lab/category 提交重复名称",
           "code=500，提示分类名称已存在", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "已存在" in msg(body))

    _, body = api("PUT", "/lab/category", admin, {"categoryId": cat_id, "categoryName": "测试分类-信号源改", "orderNum": 8, "status": "0"})
    _, detail = api("GET", "/lab/category/%s" % cat_id, admin)
    record(next_id(), "设备分类", "修改设备分类成功", "分类 ID=%s" % cat_id, "PUT /lab/category 修改名称后查询详情",
           "code=200，名称变为“测试分类-信号源改”", "code=%s，name=%s" % (body.get("code"), detail.get("data", {}).get("categoryName")),
           body.get("code") == 200 and detail.get("data", {}).get("categoryName") == "测试分类-信号源改")

    _, body = api("DELETE", "/lab/category/1", admin)
    record(next_id(), "设备分类", "删除仍有设备的分类被拒绝", "分类 1 下存在 3 台设备", "DELETE /lab/category/1",
           "code=500，提示仍有设备", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "设备" in msg(body))

    _, body = api("DELETE", "/lab/category/%s" % cat_id, admin)
    record(next_id(), "设备分类", "删除空分类成功", "测试分类下无设备", "DELETE /lab/category/%s" % cat_id,
           "code=200", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 200)

    _, body = api("POST", "/lab/laboratory", admin, {"labName": "测试实验室-接口", "building": "实训楼C座", "roomNo": "C-101", "manager": "测试员", "phone": "0373-3699999", "status": "0"})
    record(next_id(), "实验室信息", "新增实验室成功", "admin 登录", "POST /lab/laboratory", "code=200", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 200)
    _, body = api("GET", "/lab/laboratory/list", admin, params={"labName": "测试实验室-接口"})
    lab_id = body["rows"][0]["labId"] if body.get("rows") else None

    _, body = api("DELETE", "/lab/laboratory/1", admin)
    record(next_id(), "实验室信息", "删除仍有设备的实验室被拒绝", "实验室 1 下存在 5 台设备", "DELETE /lab/laboratory/1",
           "code=500，提示仍有设备", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "设备" in msg(body))

    _, body = api("PUT", "/lab/laboratory", admin, {"labId": lab_id, "labName": "测试实验室-接口", "building": "实训楼C座", "roomNo": "C-102", "manager": "测试员", "status": "0"})
    _, detail = api("GET", "/lab/laboratory/%s" % lab_id, admin)
    record(next_id(), "实验室信息", "修改实验室房间号成功", "实验室 ID=%s" % lab_id, "PUT /lab/laboratory 后查询详情",
           "code=200，roomNo 变为 C-102", "code=%s，roomNo=%s" % (body.get("code"), detail.get("data", {}).get("roomNo")),
           body.get("code") == 200 and detail.get("data", {}).get("roomNo") == "C-102")

    _, body = api("DELETE", "/lab/laboratory/%s" % lab_id, admin)
    record(next_id(), "实验室信息", "删除空实验室成功", "测试实验室下无设备", "DELETE /lab/laboratory/%s" % lab_id,
           "code=200", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 200)

    _, body = api("POST", "/lab/equipment", admin, {
        "assetNo": "EQ-TEST-0001", "equipmentName": "测试设备-函数信号发生器", "categoryId": 3, "model": "UTG932",
        "labId": 2, "status": "0", "price": 3500, "purchaseDate": "2026-01-10", "keeper": "测试员", "remark": "接口测试设备"})
    record(next_id(), "设备台账", "新增设备成功", "资产编号 EQ-TEST-0001 未被占用", "POST /lab/equipment", "code=200", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 200)
    _, body = api("GET", "/lab/equipment/list", admin, params={"assetNo": "EQ-TEST-0001"})
    equip = body["rows"][0] if body.get("rows") else {}
    equip_id = equip.get("equipmentId")

    _, body = api("POST", "/lab/equipment", admin, {"assetNo": "EQ-TEST-0001", "equipmentName": "重复编号设备", "categoryId": 3, "labId": 2})
    record(next_id(), "设备台账", "新增重复资产编号设备被拒绝", "已存在 EQ-TEST-0001", "POST /lab/equipment 重复资产编号",
           "code=500，提示资产编号已存在", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "已存在" in msg(body))

    _, body = api("PUT", "/lab/equipment", admin, {"equipmentId": equip_id, "assetNo": "EQ-TEST-0001", "equipmentName": "测试设备-函数信号发生器", "categoryId": 3, "model": "UTG962", "labId": 2, "status": "0", "price": 3600, "purchaseDate": "2026-01-10", "keeper": "测试员"})
    _, detail = api("GET", "/lab/equipment/%s" % equip_id, admin)
    record(next_id(), "设备台账", "修改设备规格型号成功", "设备 ID=%s" % equip_id, "PUT /lab/equipment 修改 model 为 UTG962",
           "code=200，model=UTG962", "code=%s，model=%s" % (body.get("code"), detail.get("data", {}).get("model")),
           body.get("code") == 200 and detail.get("data", {}).get("model") == "UTG962")

    # ------------------------------------------------------------------
    # 三、预约申请与审批（跨模块流程）
    # ------------------------------------------------------------------
    _, body = api("POST", "/lab/reservation", stu, {"equipmentId": equip_id, "useDate": "2026-12-31", "startTime": "09:00", "endTime": "12:00", "purpose": "接口测试-正常预约"})
    record(next_id(), "预约申请", "学生提交预约申请成功", "设备 EQ-TEST-0001 在库，日期 2026-12-31 09:00-12:00", "student01 POST /lab/reservation",
           "code=200，生成待审批预约单", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 200)
    _, body = api("GET", "/lab/reservation/list", admin, params={"equipmentName": "测试设备-函数信号发生器", "pageSize": 50})
    rlist = body.get("rows", [])
    ra = next((r for r in rlist if r["applicantId"] == 100), None)
    rb = None
    record(next_id(), "预约申请", "预约单号自动生成且初始状态为待审批", "预约已提交", "查询该设备预约列表",
           "存在 student01 的预约，status=0，预约单号以 RS 开头",
           "reservationNo=%s，status=%s" % (ra and ra.get("reservationNo"), ra and ra.get("status")),
           ra is not None and ra.get("status") == "0" and str(ra.get("reservationNo")).startswith("RS"))

    _, body = api("POST", "/lab/reservation", stu, {"equipmentId": equip_id, "useDate": "2026-12-27", "startTime": "09:00", "endTime": "10:00", "purpose": "过去日期预约"})
    record(next_id(), "预约申请", "预约日期早于今天被拒绝", "当前日期 2026-12-28", "POST /lab/reservation useDate=2026-12-27",
           "code=500，提示不能早于今天", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "早于今天" in msg(body))

    _, body = api("POST", "/lab/reservation", stu, {"equipmentId": equip_id, "useDate": "2026-12-31", "startTime": "15:00", "endTime": "14:00", "purpose": "非法时段"})
    record(next_id(), "预约申请", "结束时间早于开始时间被拒绝", "开始 15:00，结束 14:00", "POST /lab/reservation",
           "code=500，提示结束时间必须晚于开始时间", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "晚于" in msg(body))

    _, body = api("POST", "/lab/reservation", stu, {"equipmentId": 3, "useDate": "2026-12-31", "startTime": "09:00", "endTime": "10:00", "purpose": "预约借出中设备"})
    record(next_id(), "预约申请", "非“在库”设备不可预约", "设备 3（24口千兆交换机）状态为借出", "POST /lab/reservation equipmentId=3",
           "code=500，提示暂不可预约", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "暂不可预约" in msg(body))

    _, body = api("POST", "/lab/reservation", stu2, {"equipmentId": equip_id, "useDate": "2026-12-31", "startTime": "10:00", "endTime": "14:00", "purpose": "冲突时段预约"})
    record(next_id(), "预约申请", "同一设备同一日期时段重叠的预约被拒绝", "已存在 2026-12-31 09:00-12:00 的待审批预约", "student02 预约 10:00-14:00",
           "code=500，提示该设备在所选日期和时段已被预约", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "已被预约" in msg(body))

    _, body = api("POST", "/lab/reservation", stu2, {"equipmentId": equip_id, "useDate": "2026-12-31", "startTime": "12:00", "endTime": "14:00", "purpose": "接口测试-相邻时段预约"})
    record(next_id(), "预约申请", "首尾相接不重叠的相邻时段可以预约成功", "已有预约 09:00-12:00", "student02 预约 12:00-14:00",
           "code=200", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 200)
    _, body = api("GET", "/lab/reservation/list", admin, params={"equipmentName": "测试设备-函数信号发生器", "pageSize": 50})
    rlist = body.get("rows", [])
    rb = next((r for r in rlist if r["applicantId"] == 102 and r["startTime"] == "12:00"), None)

    _, body = api("PUT", "/lab/reservation/cancel/%s" % ra["reservationId"], stu)
    _, detail = api("GET", "/lab/reservation/%s" % ra["reservationId"], admin)
    record(next_id(), "预约申请", "申请人取消待审批预约成功", "预约 %s 状态为待审批" % ra["reservationNo"], "student01 PUT /lab/reservation/cancel/{id}",
           "code=200，预约状态变为 3（已取消）", "code=%s，status=%s" % (body.get("code"), detail.get("data", {}).get("status")),
           body.get("code") == 200 and detail.get("data", {}).get("status") == "3")

    _, body = api("PUT", "/lab/reservation/cancel/%s" % ra["reservationId"], stu)
    record(next_id(), "预约申请", "已取消的预约不能再次取消", "预约状态为已取消", "再次调用取消接口",
           "code=500，提示只有待审批或已通过可取消", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "可以取消" in msg(body))

    _, body = api("PUT", "/lab/reservation/approve", mgr, {"reservationId": rb["reservationId"], "status": "1"})
    _, detail = api("GET", "/lab/reservation/%s" % rb["reservationId"], admin)
    _, eq = api("GET", "/lab/equipment/%s" % equip_id, admin)
    record(next_id(), "预约审批", "设备管理员审批通过预约，设备锁定为已预约", "预约 %s 待审批，设备在库" % rb["reservationNo"],
           "labadmin PUT /lab/reservation/approve status=1",
           "预约状态=1（已通过），审批人为王老师，设备状态=1（已预约）",
           "预约状态=%s，审批人=%s，设备状态=%s" % (detail.get("data", {}).get("status"), detail.get("data", {}).get("approverName"), eq.get("data", {}).get("status")),
           body.get("code") == 200 and detail.get("data", {}).get("status") == "1" and eq.get("data", {}).get("status") == "1")

    _, body = api("PUT", "/lab/reservation/approve", mgr, {"reservationId": rb["reservationId"], "status": "1"})
    record(next_id(), "预约审批", "已处理的预约不能重复审批", "预约已通过", "再次调用审批接口",
           "code=500，提示请勿重复审批", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "重复审批" in msg(body))

    # 准备驳回用例：student02 预约设备 7
    _, body = api("POST", "/lab/reservation", stu2, {"equipmentId": 7, "useDate": "2026-12-31", "startTime": "08:00", "endTime": "10:00", "purpose": "接口测试-待驳回预约"})
    _, body = api("GET", "/lab/reservation/list", admin, params={"applicantId": 102, "status": "0", "pageSize": 50})
    rc = None
    for r in body.get("rows", []):
        if r["equipmentId"] == 7 and r["useDate"] == "2026-12-31":
            rc = r
            break
    record(next_id(), "预约申请", "学生为另一台在库设备提交预约成功", "设备 7（STM32 开发板）在库", "student02 POST /lab/reservation",
           "code=200，生成待审批预约", "code=%s，reservationNo=%s" % (body.get("code"), rc and rc.get("reservationNo")), rc is not None and rc.get("status") == "0")

    _, body = api("PUT", "/lab/reservation/approve", mgr, {"reservationId": rc["reservationId"], "status": "2", "rejectReason": ""})
    record(next_id(), "预约审批", "驳回预约未填写原因被拒绝", "预约待审批", "审批接口 status=2，rejectReason 为空",
           "code=500，提示请填写驳回原因", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "驳回原因" in msg(body))

    _, body = api("PUT", "/lab/reservation/approve", mgr, {"reservationId": rc["reservationId"], "status": "2", "rejectReason": "接口测试：设备维护安排调整"})
    _, detail = api("GET", "/lab/reservation/%s" % rc["reservationId"], admin)
    _, eq7 = api("GET", "/lab/equipment/7", admin)
    record(next_id(), "预约审批", "填写原因后驳回预约成功且设备保持在库", "预约待审批", "审批接口 status=2 并填写原因",
           "预约状态=2（已驳回），驳回原因记录，设备 7 状态仍为 0（在库）",
           "预约状态=%s，驳回原因=%s，设备状态=%s" % (detail.get("data", {}).get("status"), detail.get("data", {}).get("rejectReason"), eq7.get("data", {}).get("status")),
           body.get("code") == 200 and detail.get("data", {}).get("status") == "2" and eq7.get("data", {}).get("status") == "0")

    # ------------------------------------------------------------------
    # 四、借出与归还
    # ------------------------------------------------------------------
    _, body = api("POST", "/lab/borrow", mgr, {"reservationId": rc["reservationId"]})
    record(next_id(), "借用归还", "未审批通过的预约不能办理借出", "预约 %s 状态为已驳回" % rc["reservationNo"], "POST /lab/borrow 提交该预约",
           "code=500，提示只有“已通过”状态的预约单才能办理借出", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "已通过" in msg(body))

    _, body = api("POST", "/lab/borrow", mgr, {"reservationId": rb["reservationId"]})
    _, blist = api("GET", "/lab/borrow/list", admin, params={"borrowerName": "张同学", "pageSize": 50})
    borrow_rec = None
    for r in blist.get("rows", []):
        if r.get("reservationId") == rb["reservationId"]:
            borrow_rec = r
            break
    _, eq = api("GET", "/lab/equipment/%s" % equip_id, admin)
    record(next_id(), "借用归还", "已通过的预约办理借出登记成功", "预约 %s 已通过，设备状态为已预约" % rb["reservationNo"], "labadmin POST /lab/borrow",
           "code=200，生成借用单（借用中），设备状态变为 2（借出）",
           "code=%s，borrowNo=%s，借用状态=%s，设备状态=%s" % (body.get("code"), borrow_rec and borrow_rec.get("borrowNo"), borrow_rec and borrow_rec.get("status"), eq.get("data", {}).get("status")),
           body.get("code") == 200 and borrow_rec is not None and borrow_rec.get("status") == "0" and eq.get("data", {}).get("status") == "2")

    _, body = api("POST", "/lab/borrow", mgr, {"reservationId": rb["reservationId"]})
    record(next_id(), "借用归还", "同一预约单不能重复办理借出", "该预约已借出且未归还，设备状态为借出", "再次 POST /lab/borrow",
           "code=500，提示设备当前状态为“借出”无法办理借出", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "借出" in msg(body))

    _, body = api("PUT", "/lab/borrow/return", mgr, {"borrowId": borrow_rec["borrowId"], "returnCheck": "接口测试归还：外观完好，配件齐全"})
    _, bdetail = api("GET", "/lab/borrow/%s" % borrow_rec["borrowId"], admin)
    _, eq = api("GET", "/lab/equipment/%s" % equip_id, admin)
    _, rdetail = api("GET", "/lab/reservation/%s" % rb["reservationId"], admin)
    record(next_id(), "借用归还", "归还验收成功，设备回库且预约自动完成", "借用单 %s 借用中" % borrow_rec["borrowNo"], "PUT /lab/borrow/return",
           "借用状态=1（已归还），设备状态=0（在库），预约状态=4（已完成）",
           "借用状态=%s，设备状态=%s，预约状态=%s，验收=%s" % (bdetail.get("data", {}).get("status"), eq.get("data", {}).get("status"), rdetail.get("data", {}).get("status"), bdetail.get("data", {}).get("returnCheck")),
           body.get("code") == 200 and bdetail.get("data", {}).get("status") == "1" and eq.get("data", {}).get("status") == "0" and rdetail.get("data", {}).get("status") == "4")

    _, body = api("PUT", "/lab/borrow/return", mgr, {"borrowId": borrow_rec["borrowId"], "returnCheck": "重复归还"})
    record(next_id(), "借用归还", "已归还的借用记录不能重复归还", "借用单状态为已归还", "再次 PUT /lab/borrow/return",
           "code=500，提示请勿重复操作", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "重复" in msg(body))

    _, body = api("DELETE", "/lab/borrow/1", admin)
    record(next_id(), "借用归还", "未归还的借用记录不能删除", "借用单 1 状态为借用中", "DELETE /lab/borrow/1",
           "code=500，提示尚未归还，不能删除", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "不能删除" in msg(body))

    _, body = api("GET", "/lab/borrow/list", admin, params={"status": "2", "pageSize": 50})
    overdue_rows = body.get("rows", [])
    record(next_id(), "借用归还", "到期未归还的借用记录被标记为逾期", "借用单 2 应归还时间为 2026-12-27 18:00，已过期", "GET /lab/borrow/list?status=2",
           "存在逾期记录且包含借用单 BR202612200001", "total=%s，borrowNos=%s" % (body.get("total"), [r.get("borrowNo") for r in overdue_rows]),
           any(r.get("borrowNo") == "BR202612200001" for r in overdue_rows))

    # ------------------------------------------------------------------
    # 五、维修报修
    # ------------------------------------------------------------------
    _, body = api("POST", "/lab/repair", stu, {"equipmentId": equip_id, "faultDesc": "接口测试：开机无响应，电源指示灯不亮"})
    _, rlist = api("GET", "/lab/repair/list", admin, params={"equipmentName": "测试设备-函数信号发生器", "pageSize": 50})
    repair = rlist["rows"][0] if rlist.get("rows") else None
    _, eq = api("GET", "/lab/equipment/%s" % equip_id, admin)
    record(next_id(), "维修报修", "在库设备提交报修成功，设备变为维修中", "设备 EQ-TEST-0001 在库", "student01 POST /lab/repair",
           "code=200，生成待处理报修单，设备状态=3（维修中）",
           "code=%s，repairNo=%s，状态=%s，设备状态=%s" % (body.get("code"), repair and repair.get("repairNo"), repair and repair.get("status"), eq.get("data", {}).get("status")),
           body.get("code") == 200 and repair is not None and repair.get("status") == "0" and eq.get("data", {}).get("status") == "3")

    _, body = api("POST", "/lab/repair", stu, {"equipmentId": equip_id, "faultDesc": "重复报修"})
    record(next_id(), "维修报修", "维修中设备不能重复报修", "设备状态为维修中", "再次 POST /lab/repair",
           "code=500，提示仅“在库”设备可提交报修", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "在库" in msg(body))

    _, body = api("POST", "/lab/reservation", stu, {"equipmentId": equip_id, "useDate": "2027-01-05", "startTime": "09:00", "endTime": "10:00", "purpose": "预约维修中设备"})
    record(next_id(), "维修报修", "维修中设备不能被预约", "设备状态为维修中", "POST /lab/reservation 预约该设备",
           "code=500，提示暂不可预约", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "暂不可预约" in msg(body))

    _, body = api("PUT", "/lab/repair/handle", mgr, {"repairId": repair["repairId"], "status": "1", "repairUser": "校内维修-测试员"})
    _, detail = api("GET", "/lab/repair/%s" % repair["repairId"], admin)
    record(next_id(), "维修报修", "开始维修：报修单状态变为维修中", "报修单待处理", "PUT /lab/repair/handle status=1",
           "code=200，status=1，记录维修人", "code=%s，status=%s，repairUser=%s" % (body.get("code"), detail.get("data", {}).get("status"), detail.get("data", {}).get("repairUser")),
           body.get("code") == 200 and detail.get("data", {}).get("status") == "1" and detail.get("data", {}).get("repairUser") == "校内维修-测试员")

    _, body = api("PUT", "/lab/repair/handle", mgr, {"repairId": repair["repairId"], "status": "2", "repairResult": ""})
    record(next_id(), "维修报修", "完成维修未填写维修结果被拒绝", "报修单维修中", "PUT /lab/repair/handle status=2，repairResult 为空",
           "code=500，提示请填写维修结果", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "维修结果" in msg(body))

    _, body = api("PUT", "/lab/repair/handle", mgr, {"repairId": repair["repairId"], "status": "2", "repairUser": "校内维修-测试员", "repairResult": "更换电源模块并测试，恢复正常"})
    _, detail = api("GET", "/lab/repair/%s" % repair["repairId"], admin)
    _, eq = api("GET", "/lab/equipment/%s" % equip_id, admin)
    record(next_id(), "维修报修", "完成维修：报修单完成且设备恢复在库", "报修单维修中", "PUT /lab/repair/handle status=2 并填写维修结果",
           "code=200，报修状态=2（已完成），finishTime 非空，设备状态=0（在库）",
           "code=%s，报修状态=%s，finishTime=%s，设备状态=%s" % (body.get("code"), detail.get("data", {}).get("status"), detail.get("data", {}).get("finishTime"), eq.get("data", {}).get("status")),
           body.get("code") == 200 and detail.get("data", {}).get("status") == "2" and detail.get("data", {}).get("finishTime") and eq.get("data", {}).get("status") == "0")

    _, body = api("DELETE", "/lab/repair/1", admin)
    record(next_id(), "维修报修", "未完成的报修单不能删除", "报修单 1 状态为维修中", "DELETE /lab/repair/1",
           "code=500，提示尚未完成维修，不能删除", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 500 and "不能删除" in msg(body))

    _, body = api("DELETE", "/lab/repair/%s" % repair["repairId"], admin)
    record(next_id(), "维修报修", "已完成的报修单可以删除", "测试报修单已完成", "DELETE /lab/repair/%s" % repair["repairId"],
           "code=200", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 200)

    _, body = api("DELETE", "/lab/equipment/%s" % equip_id, admin)
    _, eq_list = api("GET", "/lab/equipment/list", admin, params={"pageSize": 1})
    record(next_id(), "设备台账", "删除测试设备后台账恢复 30 台", "测试设备状态为在库", "DELETE /lab/equipment/%s" % equip_id,
           "code=200，设备总数回到 30", "code=%s，total=%s" % (body.get("code"), eq_list.get("total")), body.get("code") == 200 and eq_list.get("total") == 30)

    # ------------------------------------------------------------------
    # 六、统计看板 / 字典 / 定时任务
    # ------------------------------------------------------------------
    _, body = api("GET", "/lab/dashboard/data", admin)
    d = body.get("data", {})
    total = d.get("totalEquipment", -1)
    parts = sum(d.get(k, 0) for k in ("inStockCount", "reservedCount", "borrowedCount", "repairingCount", "scrappedCount"))
    record(next_id(), "统计看板", "看板接口返回完整统计指标", "admin 登录", "GET /lab/dashboard/data",
           "包含设备总览、待办、图表数据，且各状态设备数之和等于设备总数",
           "total=%s，各状态合计=%s，图表键=%s" % (total, parts, [k for k in ("categoryStat", "labStat", "reservationTrend", "borrowStatusStat", "repairStatusStat") if k in d]),
           body.get("code") == 200 and total == 30 and parts == total and "categoryStat" in d and "reservationTrend" in d)

    _, body = api("GET", "/lab/dashboard/data", stu)
    record(next_id(), "统计看板", "学生角色可以查看统计看板", "student01 登录", "GET /lab/dashboard/data",
           "code=200", "code=%s" % body.get("code"), body.get("code") == 200)

    _, body = api("GET", "/system/dict/data/type/lab_equipment_status", admin)
    dict_rows = body.get("data", [])
    record(next_id(), "数据字典", "设备状态字典包含 5 个状态项", "字典 lab_equipment_status 已配置", "GET /system/dict/data/type/lab_equipment_status",
           "返回 5 项：在库、已预约、借出、维修中、报废", "共 %s 项：%s" % (len(dict_rows), [x.get("dictLabel") for x in dict_rows]),
           len(dict_rows) == 5 and {x.get("dictValue") for x in dict_rows} == {"0", "1", "2", "3", "4"})

    _, body = api("GET", "/monitor/job/list", admin, params={"jobName": "实验室设备借用逾期扫描", "pageSize": 10})
    job_rows = body.get("rows", [])
    job = job_rows[0] if job_rows else None
    record(next_id(), "定时任务", "借用逾期扫描定时任务已注册", "sys_job 已初始化任务 100", "GET /monitor/job/list?jobName=实验室设备借用逾期扫描",
           "存在任务，调用目标为 labOverdueTask.markOverdue()，cron 为 0 */5 * * * ?",
           "jobId=%s，invokeTarget=%s，cron=%s" % (job and job.get("jobId"), job and job.get("invokeTarget"), job and job.get("cronExpression")),
           job is not None and job.get("invokeTarget") == "labOverdueTask.markOverdue()" and job.get("cronExpression") == "0 */5 * * * ?")

    _, body = api("PUT", "/monitor/job/run", admin, {"jobId": 100, "jobGroup": "DEFAULT"})
    time.sleep(3)
    _, log_body = api("GET", "/monitor/jobLog/list", admin, params={"jobName": "实验室设备借用逾期扫描", "pageSize": 5})
    logs = log_body.get("rows", [])
    last = logs[0] if logs else None
    record(next_id(), "定时任务", "手动执行一次逾期扫描任务成功并生成调度日志", "任务已注册", "PUT /monitor/job/run 后查询 /monitor/jobLog/list",
           "code=200，生成调度日志且 status=0（成功）",
           "run code=%s，日志条数=%s，最新日志状态=%s，异常=%s" % (body.get("code"), log_body.get("total"), last and last.get("status"), last and last.get("exceptionInfo")),
           body.get("code") == 200 and last is not None and last.get("status") == "0")

    # ------------------------------------------------------------------
    # 七、优化增强与安全加固（数据隔离、状态机条件更新、报废、导出、看板扩展）
    # ------------------------------------------------------------------
    _, body = api("GET", "/lab/borrow/6", stu)
    record(next_id(), "数据隔离加固", "学生查看他人借用详情被拒绝",
           "借用单 6 属于 student03（陈思远），student01 与其无关", "student01 调用 GET /lab/borrow/6",
           "code=500，提示“无权查看他人的借用信息”", "code=%s，msg=%s" % (body.get("code"), msg(body)),
           body.get("code") == 500 and "无权查看他人的借用信息" in msg(body))

    _, body = api("GET", "/lab/repair/6", stu)
    record(next_id(), "数据隔离加固", "学生查看他人报修详情被拒绝",
           "报修单 6 属于 student04（赵雨桐）", "student01 调用 GET /lab/repair/6",
           "code=500，提示“无权查看他人的报修信息”", "code=%s，msg=%s" % (body.get("code"), msg(body)),
           body.get("code") == 500 and "无权查看他人的报修信息" in msg(body))

    stu3 = login("student03", "admin123").get("token")
    stu4 = login("student04", "admin123").get("token")
    _, b6 = api("GET", "/lab/borrow/6", stu3)
    _, r6 = api("GET", "/lab/repair/6", stu4)
    record(next_id(), "数据隔离加固", "本人可正常查看自己的借用与报修详情",
           "student03 拥有借用单 6；student04 拥有报修单 6", "分别用本人 token 查询详情",
           "两个请求均 code=200 且返回对应单号",
           "borrow code=%s（%s），repair code=%s（%s）" % (b6.get("code"), b6.get("data", {}).get("borrowNo"), r6.get("code"), r6.get("data", {}).get("repairNo")),
           b6.get("code") == 200 and b6.get("data", {}).get("borrowNo") == "BR202612270001"
           and r6.get("code") == 200 and r6.get("data", {}).get("repairNo") == "RP202612120001")

    _, body = api("PUT", "/lab/reservation/cancel/1", stu)
    record(next_id(), "状态机加固", "已办理借出且未归还的预约不能取消",
           "预约 1 状态为已通过，且关联借用单 1 处于借用中", "student01 PUT /lab/reservation/cancel/1",
           "code=500，提示该预约已办理借出，请先归还设备", "code=%s，msg=%s" % (body.get("code"), msg(body)),
           body.get("code") == 500 and "已办理借出" in msg(body))

    _, body = api("PUT", "/lab/equipment", admin, {
        "equipmentId": 4, "assetNo": "EQ-2026-0004", "equipmentName": "数字示波器", "categoryId": 3,
        "model": "Tektronix TBS1102C", "labId": 4, "status": "4", "price": 6800, "keeper": "陈老师"})
    _, eq4 = api("GET", "/lab/equipment/4", admin)
    record(next_id(), "状态机加固", "编辑设备台账不能直接篡改设备状态",
           "设备 4（数字示波器）状态为在库(0)", "admin PUT /lab/equipment 携带 status=4 修改设备 4",
           "接口返回 200，但设备状态仍保持 0（在库），状态只能由业务流程驱动",
           "code=%s，设备状态=%s" % (body.get("code"), eq4.get("data", {}).get("status")),
           body.get("code") == 200 and eq4.get("data", {}).get("status") == "0")

    _, body = api("POST", "/lab/equipment", admin, {
        "assetNo": "EQ-TEST-SCRAP", "equipmentName": "测试设备-待报废信号源", "categoryId": 3,
        "model": "UTG932", "labId": 2, "status": "4", "price": 1200, "keeper": "测试员"})
    _, elist = api("GET", "/lab/equipment/list", admin, params={"assetNo": "EQ-TEST-SCRAP"})
    scrap_eq = elist["rows"][0] if elist.get("rows") else {}
    record(next_id(), "状态机加固", "新增设备强制以“在库”状态入库",
           "提交新增设备时故意携带 status=4", "POST /lab/equipment 后查询该设备",
           "新增成功且设备状态为 0（在库）", "code=%s，assetNo=%s，status=%s" % (body.get("code"), scrap_eq.get("assetNo"), scrap_eq.get("status")),
           body.get("code") == 200 and scrap_eq.get("status") == "0")

    _, body = api("PUT", "/lab/equipment/scrap/%s" % scrap_eq.get("equipmentId"), admin)
    _, d1 = api("GET", "/lab/equipment/%s" % scrap_eq.get("equipmentId"), admin)
    record(next_id(), "设备报废", "在库设备办理报废登记成功",
           "测试设备 EQ-TEST-SCRAP 状态为在库", "PUT /lab/equipment/scrap/{id}",
           "code=200，设备状态变为 4（报废）", "code=%s，status=%s" % (body.get("code"), d1.get("data", {}).get("status")),
           body.get("code") == 200 and d1.get("data", {}).get("status") == "4")

    _, body = api("PUT", "/lab/equipment/scrap/%s" % scrap_eq.get("equipmentId"), admin)
    record(next_id(), "设备报废", "已报废设备不能重复报废",
           "设备状态已为报废(4)", "再次调用报废接口",
           "code=500，提示已处于报废状态", "code=%s，msg=%s" % (body.get("code"), msg(body)),
           body.get("code") == 500 and "已处于报废状态" in msg(body))

    _, body = api("PUT", "/lab/equipment/scrap/2", admin)
    record(next_id(), "设备报废", "借出中的设备不能办理报废",
           "设备 2 状态为借出(2)", "PUT /lab/equipment/scrap/2",
           "code=500，提示仅“在库”设备可办理报废", "code=%s，msg=%s" % (body.get("code"), msg(body)),
           body.get("code") == 500 and "仅“在库”设备可办理报废" in msg(body))

    _, body = api("DELETE", "/lab/equipment/%s" % scrap_eq.get("equipmentId"), admin)
    record(next_id(), "设备报废", "已报废的测试设备可以归档删除",
           "测试设备状态为报废(4)", "DELETE /lab/equipment/{id}",
           "code=200", "code=%s，msg=%s" % (body.get("code"), msg(body)), body.get("code") == 200)

    _, body = api("POST", "/lab/laboratory", admin, {"labName": "计算机基础实验室", "building": "实训楼A座", "roomNo": "A-301", "status": "0"})
    record(next_id(), "实验室信息", "新增同名实验室被拒绝",
           "已存在实验室“计算机基础实验室”", "POST /lab/laboratory 提交重复名称",
           "code=500，提示实验室名称已存在", "code=%s，msg=%s" % (body.get("code"), msg(body)),
           body.get("code") == 500 and "已存在" in msg(body))

    _, body = api("GET", "/lab/category/list", admin)
    cat_rows = body.get("rows", [])
    cat1 = next((c for c in cat_rows if c.get("categoryId") == 1), {})
    record(next_id(), "设备分类", "分类列表返回关联设备数量统计",
           "分类 1（分析仪器）下有 3 台设备", "GET /lab/category/list",
           "categoryId=1 的 equipmentCount=3", "equipmentCount=%s" % cat1.get("equipmentCount"),
           cat1.get("equipmentCount") == 3)

    _, body = api("GET", "/lab/laboratory/list", admin)
    lab_rows = body.get("rows", [])
    lab5 = next((l for l in lab_rows if l.get("labId") == 5), {})
    record(next_id(), "实验室信息", "实验室列表返回设备数量且共 6 间实验室",
           "扩展后共 6 间实验室，人工智能实验室有 4 台设备", "GET /lab/laboratory/list",
           "total=6，labId=5 的 equipmentCount=4", "total=%s，lab5 equipmentCount=%s" % (body.get("total"), lab5.get("equipmentCount")),
           body.get("total") == 6 and lab5.get("equipmentCount") == 4)

    _, body = api("PUT", "/lab/repair/handle", mgr, {"repairId": 6, "status": "2", "repairResult": "重复完成"})
    record(next_id(), "状态机加固", "已完成的报修单不能被再次处理",
           "报修单 6 状态为已完成(2)", "PUT /lab/repair/handle status=2",
           "code=500，提示报修单已维修完成，请勿重复处理", "code=%s，msg=%s" % (body.get("code"), msg(body)),
           body.get("code") == 500 and "请勿重复处理" in msg(body))

    _, body = api("GET", "/lab/dashboard/data", admin)
    d = body.get("data", {})
    my = d.get("mySummary", {}) or {}
    ok = (d.get("isManager") is True and d.get("totalEquipment") == 30 and d.get("categoryCount") == 5
          and d.get("labCount") == 6 and float(d.get("activeAssetValue", 0)) == 454865.0
          and len(d.get("pendingReservationList", [])) == 5 and len(d.get("overdueBorrowList", [])) == 2
          and "pendingReservationCount" in my)
    record(next_id(), "统计看板", "管理端看板返回扩展指标与待办清单",
           "admin 登录，基线数据为 30 台设备 / 5 个分类 / 6 间实验室", "GET /lab/dashboard/data",
           "isManager=true，activeAssetValue=454865，待审批清单 5 条，逾期清单 2 条，含 mySummary",
           "isManager=%s，asset=%s，cats=%s，labs=%s，pendingList=%s，overdueList=%s" % (
               d.get("isManager"), d.get("activeAssetValue"), d.get("categoryCount"), d.get("labCount"),
               len(d.get("pendingReservationList", [])), len(d.get("overdueBorrowList", []))),
           ok)

    _, body = api("GET", "/lab/dashboard/data", stu3)
    d3 = body.get("data", {})
    my3 = d3.get("mySummary", {}) or {}
    record(next_id(), "统计看板", "学生端看板返回“我的预约/借用”个人视角数据",
           "student03（陈思远）有 3 条待审批、2 条已通过、1 条借用中", "student03 GET /lab/dashboard/data",
           "isManager=false，mySummary.pendingReservationCount=3，approvedReservationCount=2，borrowingCount=1，最近预约 5 条，管理端待办清单为空",
           "isManager=%s，myPending=%s，myApproved=%s，myBorrowing=%s，recent=%s，pendingList=%s" % (
               d3.get("isManager"), my3.get("pendingReservationCount"), my3.get("approvedReservationCount"),
               my3.get("borrowingCount"), len(d3.get("myRecentReservations", [])), len(d3.get("pendingReservationList", []))),
           d3.get("isManager") is False and my3.get("pendingReservationCount") == 3 and my3.get("approvedReservationCount") == 2
           and my3.get("borrowingCount") == 1 and len(d3.get("myRecentReservations", [])) == 5 and len(d3.get("pendingReservationList", [])) == 0)

    exp_results = []
    for exp_path in ("/lab/equipment/export", "/lab/reservation/export", "/lab/borrow/export", "/lab/repair/export"):
        st, ct, content, cd = download("POST", exp_path, admin)
        exp_results.append((exp_path.split("/")[-2], st, len(content), content[:2]))
    all_ok = all(st == 200 and prefix == b"PK" and len_ > 2500 for _, st, len_, prefix in exp_results)
    record(next_id(), "数据导出", "设备台账/预约/借用/报修四个模块导出接口均返回有效 xlsx",
           "admin 登录，使用导出接口 POST /**/export", "依次 POST /lab/equipment|reservation|borrow|repair/export",
           "四个接口均返回 HTTP 200、xlsx 文件流（以 PK 开头）且文件大小 > 2.5KB",
           "；".join("%s: HTTP %s, %s 字节" % (a, b, c) for a, b, c, _ in exp_results),
           all_ok)

    st, ct, content, cd = download("POST", "/lab/reservation/export", stu)
    record(next_id(), "数据导出", "学生导出预约数据仅包含本人记录（文件显著小于管理端全量导出）",
           "student01 仅 11 条预约，管理端全量 44 条", "student01 POST /lab/reservation/export 与管理端导出对比",
           "导出成功（PK 文件头）且体积小于管理端全量导出",
           "学生导出 HTTP %s，%s 字节；管理端导出 %s 字节" % (st, len(content), exp_results[1][2]),
           st == 200 and content[:2] == b"PK" and len(content) < exp_results[1][2])

    # ------------------------------------------------------------------
    # ------------------------------------------------------------------
    passed = sum(1 for r in results if r["result"] == "通过")
    failed = len(results) - passed
    with open(OUT_FILE, "w", encoding="utf-8") as f:
        json.dump({"total": len(results), "passed": passed, "failed": failed, "cases": results}, f, ensure_ascii=False, indent=2)
    print("\n共 %d 条用例，通过 %d 条，不通过 %d 条，结果已写入 %s" % (len(results), passed, failed, OUT_FILE))
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    sys.exit(main())