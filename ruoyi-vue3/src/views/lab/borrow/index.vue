<template>
  <div class="app-container">
    <el-alert
      title="借还流程：仅“已通过”的预约单可办理借出；归还验收后设备自动回到“在库”，关联预约自动变为“已完成”；超过应归还时间未归还由系统定时任务自动标记为“逾期”，逾期记录请及时催还并办理归还验收。"
      type="info"
      :closable="false"
      show-icon
      style="margin-bottom: 12px"
    />
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch">
      <el-form-item label="借用单号" prop="borrowNo">
        <el-input
          v-model="queryParams.borrowNo"
          placeholder="请输入借用单号"
          clearable
          style="width: 190px"
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="借用人" prop="borrowerName">
        <el-input
          v-model="queryParams.borrowerName"
          placeholder="请输入借用人"
          clearable
          style="width: 140px"
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="设备名称" prop="equipmentName">
        <el-input
          v-model="queryParams.equipmentName"
          placeholder="请输入设备名称"
          clearable
          style="width: 160px"
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="借用状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="请选择状态" clearable style="width: 140px">
          <el-option
            v-for="dict in lab_borrow_status"
            :key="dict.value"
            :label="dict.label"
            :value="dict.value"
          />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Plus" @click="handleBorrow" v-hasPermi="['lab:borrow:add']">借出登记</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete" v-hasPermi="['lab:borrow:remove']">删除</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['lab:borrow:list']">导出</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="borrowList" :row-class-name="borrowRowClass" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="借用单号" align="center" prop="borrowNo" width="160" />
      <el-table-column label="预约单号" align="center" prop="reservationNo" width="160" />
      <el-table-column label="设备名称" align="center" prop="equipmentName" :show-overflow-tooltip="true" />
      <el-table-column label="资产编号" align="center" prop="assetNo" width="130" />
      <el-table-column label="借用人" align="center" prop="borrowerName" width="90" />
      <el-table-column label="借出时间" align="center" prop="borrowTime" width="160" />
      <el-table-column label="应归还时间" align="center" prop="dueTime" width="160" />
      <el-table-column label="实际归还时间" align="center" prop="returnTime" width="160" />
      <el-table-column label="归还验收" align="center" prop="returnCheck" :show-overflow-tooltip="true" />
      <el-table-column label="状态" align="center" prop="status" width="140">
        <template #default="scope">
          <div class="status-cell">
            <dict-tag :options="lab_borrow_status" :value="scope.row.status" />
            <span v-if="scope.row.status === '2'" class="overdue-days">已逾期 {{ overdueDays(scope.row.dueTime) }} 天</span>
          </div>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" width="170" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-button
            v-if="scope.row.status === '0' || scope.row.status === '2'"
            link
            type="success"
            icon="Finished"
            @click="openReturn(scope.row)"
            v-hasPermi="['lab:borrow:return']"
          >归还验收</el-button>
          <el-button
            v-if="scope.row.status === '1'"
            link
            type="primary"
            icon="Delete"
            @click="handleDelete(scope.row)"
            v-hasPermi="['lab:borrow:remove']"
          >删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination
      v-show="total > 0"
      :total="total"
      v-model:page="queryParams.pageNum"
      v-model:limit="queryParams.pageSize"
      @pagination="getList"
    />

    <!-- 借出登记对话框 -->
    <el-dialog title="借出登记" v-model="borrowOpen" width="600px" append-to-body>
      <el-form ref="borrowRef" :model="borrowForm" :rules="borrowRules" label-width="100px">
        <el-form-item label="预约单" prop="reservationId">
          <el-select v-model="borrowForm.reservationId" placeholder="请选择已通过的预约单" filterable style="width: 100%" @change="onReservationChange">
            <el-option
              v-for="item in approvedOptions"
              :key="item.reservationId"
              :label="item.reservationNo + ' | ' + item.applicantName + ' | ' + item.equipmentName + ' | ' + item.useDate + ' ' + item.startTime + '-' + item.endTime"
              :value="item.reservationId"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="借用人">
          <el-input v-model="borrowForm.borrowerName" disabled />
        </el-form-item>
        <el-form-item label="借出设备">
          <el-input v-model="borrowForm.equipmentName" disabled />
        </el-form-item>
        <el-form-item label="应归还时间" prop="dueTime">
          <el-date-picker
            v-model="borrowForm.dueTime"
            type="datetime"
            value-format="YYYY-MM-DD HH:mm:ss"
            placeholder="请选择应归还时间"
            style="width: 100%"
          />
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input v-model="borrowForm.remark" type="textarea" placeholder="选填" maxlength="200" />
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitBorrow">确认借出</el-button>
          <el-button @click="borrowOpen = false">取 消</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- 归还验收对话框 -->
    <el-dialog title="归还验收" v-model="returnOpen" width="520px" append-to-body>
      <el-form ref="returnRef" :model="returnForm" :rules="returnRules" label-width="100px">
        <el-form-item label="借用单号">
          <el-input v-model="returnForm.borrowNo" disabled />
        </el-form-item>
        <el-form-item label="归还设备">
          <el-input v-model="returnForm.equipmentName" disabled />
        </el-form-item>
        <el-form-item label="借用人">
          <el-input v-model="returnForm.borrowerName" disabled />
        </el-form-item>
        <el-form-item label="归还验收情况" prop="returnCheck">
          <el-input
            v-model="returnForm.returnCheck"
            type="textarea"
            :rows="3"
            placeholder="请填写设备外观、配件等验收情况"
            maxlength="255"
            show-word-limit
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="success" @click="submitReturn">确认归还</el-button>
          <el-button @click="returnOpen = false">取 消</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="LabBorrow">
import { listBorrow, addBorrow, returnBorrow, delBorrow } from "@/api/lab/borrow"
import { listReservation } from "@/api/lab/reservation"

const { proxy } = getCurrentInstance()
const route = useRoute()
const { lab_borrow_status } = useDict("lab_borrow_status")

const borrowList = ref([])
const approvedOptions = ref([])
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const multiple = ref(true)
const total = ref(0)
const borrowOpen = ref(false)
const returnOpen = ref(false)

const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    borrowNo: undefined,
    borrowerName: undefined,
    equipmentName: undefined,
    status: route.query.status ? String(route.query.status) : undefined
  },
  borrowForm: {
    reservationId: undefined,
    borrowerName: undefined,
    equipmentName: undefined,
    dueTime: undefined,
    remark: undefined
  },
  borrowRules: {
    reservationId: [{ required: true, message: "请选择已通过的预约单", trigger: "change" }],
    dueTime: [{ required: true, message: "请选择应归还时间", trigger: "change" }]
  },
  returnForm: {
    borrowId: undefined,
    borrowNo: undefined,
    equipmentName: undefined,
    borrowerName: undefined,
    returnCheck: "外观完好，配件齐全"
  },
  returnRules: {
    returnCheck: [{ required: true, message: "请填写归还验收情况", trigger: "blur" }]
  }
})

const { queryParams, borrowForm, borrowRules, returnForm, returnRules } = toRefs(data)

/** 查询借用记录列表 */
function getList() {
  loading.value = true
  listBorrow(queryParams.value).then(response => {
    borrowList.value = response.rows
    total.value = response.total
    loading.value = false
  })
}

/** 搜索按钮操作 */
function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

/** 重置按钮操作 */
function resetQuery() {
  proxy.resetForm("queryRef")
  handleQuery()
}

/** 多选框选中数据 */
function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.borrowId)
  multiple.value = !selection.length
}

/** 打开借出登记对话框 */
function handleBorrow() {
  borrowForm.value = {
    reservationId: undefined,
    borrowerName: undefined,
    equipmentName: undefined,
    dueTime: undefined,
    remark: undefined
  }
  // 仅加载“已通过”状态的预约单
  listReservation({ pageNum: 1, pageSize: 999, status: "1" }).then(response => {
    approvedOptions.value = response.rows
  })
  borrowOpen.value = true
}

/** 计算默认应归还时间：使用当日 18:00；若该时间已过则顺延为当前时间后 4 小时 */
function buildDefaultDueTime(useDate) {
  const pad = v => String(v).padStart(2, "0")
  const target = new Date(String(useDate).replace(/-/g, "/") + " 18:00:00")
  const fallback = new Date(Date.now() + 4 * 3600 * 1000)
  const d = (!isNaN(target.getTime()) && target.getTime() > Date.now()) ? target : fallback
  return d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate()) + " " + pad(d.getHours()) + ":" + pad(d.getMinutes()) + ":00"
}

/** 选择预约单后自动带出借用人与默认应归还时间 */
function onReservationChange(reservationId) {
  const item = approvedOptions.value.find(r => r.reservationId === reservationId)
  if (item) {
    borrowForm.value.borrowerName = item.applicantName
    borrowForm.value.equipmentName = item.equipmentName + "（" + item.assetNo + "）"
    borrowForm.value.dueTime = buildDefaultDueTime(item.useDate)
  }
}

/** 提交借出登记 */
function submitBorrow() {
  proxy.$refs["borrowRef"].validate(valid => {
    if (valid) {
      addBorrow(borrowForm.value).then(() => {
        proxy.$modal.msgSuccess("借出登记成功，设备状态已更新为“借出”")
        borrowOpen.value = false
        getList()
      })
    }
  })
}

/** 打开归还验收对话框 */
function openReturn(row) {
  returnForm.value = {
    borrowId: row.borrowId,
    borrowNo: row.borrowNo,
    equipmentName: row.equipmentName,
    borrowerName: row.borrowerName,
    returnCheck: "外观完好，配件齐全"
  }
  returnOpen.value = true
}

/** 提交归还验收 */
function submitReturn() {
  proxy.$refs["returnRef"].validate(valid => {
    if (valid) {
      returnBorrow({ borrowId: returnForm.value.borrowId, returnCheck: returnForm.value.returnCheck }).then(() => {
        proxy.$modal.msgSuccess("归还成功，设备已回到“在库”")
        returnOpen.value = false
        getList()
      })
    }
  })
}

/** 删除借用记录 */
function handleDelete(row) {
  const delIds = row.borrowId || ids.value
  proxy.$modal.confirm('是否确认删除借用记录编号为"' + delIds + '"的数据项？').then(function () {
    return delBorrow(delIds)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("删除成功")
  }).catch(() => {})
}

/** 计算逾期天数（至少 1 天） */
function overdueDays(dueTime) {
  if (!dueTime) return 0
  const t = new Date(String(dueTime).replace(/-/g, "/")).getTime()
  if (isNaN(t)) return 0
  return Math.max(1, Math.ceil((Date.now() - t) / 86400000))
}

/** 逾期借用行高亮 */
function borrowRowClass({ row }) {
  return row.status === "2" ? "overdue-row" : ""
}

/** 导出借用记录 */
function handleExport() {
  proxy.download("lab/borrow/export", { ...queryParams.value }, "借用记录_" + new Date().getTime() + ".xlsx")
}

/** 响应看板跳转时携带的状态筛选变化 */
watch(() => route.query.status, (val) => {
  queryParams.value.status = val ? String(val) : undefined
  queryParams.value.pageNum = 1
  getList()
})

getList()
</script>

<style scoped>
.status-cell {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 4px;
}
.overdue-days {
  display: inline-block;
  padding: 0 6px;
  border-radius: 8px;
  background: #fee2e2;
  color: #dc2626;
  font-size: 11px;
  line-height: 18px;
  white-space: nowrap;
}
:deep(.overdue-row) {
  --el-table-tr-bg-color: #fff6f6;
}
:deep(.overdue-row:hover > td.el-table__cell) {
  background-color: #feecec !important;
}
</style>