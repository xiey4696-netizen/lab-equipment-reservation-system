<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch">
      <el-form-item label="预约单号" prop="reservationNo">
        <el-input
          v-model="queryParams.reservationNo"
          placeholder="请输入预约单号"
          clearable
          style="width: 190px"
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="申请人" prop="applicantName">
        <el-input
          v-model="queryParams.applicantName"
          placeholder="请输入申请人姓名"
          clearable
          style="width: 150px"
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
      <el-form-item label="预约状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="全部状态" clearable style="width: 140px">
          <el-option
            v-for="dict in lab_reservation_status"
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
        <el-tag type="warning" effect="plain" style="margin-top: 6px">待审批 {{ pendingCount }} 条</el-tag>
      </el-col>
      <el-col :span="1.5">
        <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['lab:reservation:list', 'lab:reservation:audit']">导出</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="reservationList" :row-class-name="tableRowClassName">
      <el-table-column label="预约单号" align="center" prop="reservationNo" width="160" />
      <el-table-column label="申请人" align="center" prop="applicantName" width="90" />
      <el-table-column label="设备名称" align="center" prop="equipmentName" :show-overflow-tooltip="true" />
      <el-table-column label="资产编号" align="center" prop="assetNo" width="130" />
      <el-table-column label="所属实验室" align="center" prop="labName" width="140" />
      <el-table-column label="使用日期" align="center" prop="useDate" width="110" />
      <el-table-column label="使用时段" align="center" width="125">
        <template #default="scope">
          {{ scope.row.startTime }} - {{ scope.row.endTime }}
        </template>
      </el-table-column>
      <el-table-column label="使用事由" align="center" prop="purpose" :show-overflow-tooltip="true" />
      <el-table-column label="状态" align="center" prop="status" width="90">
        <template #default="scope">
          <dict-tag :options="lab_reservation_status" :value="scope.row.status" />
        </template>
      </el-table-column>
      <el-table-column label="审批人" align="center" prop="approverName" width="90" />
      <el-table-column label="审批时间" align="center" prop="approveTime" width="160" />
      <el-table-column label="驳回原因" align="center" prop="rejectReason" :show-overflow-tooltip="true" />
      <el-table-column label="操作" align="center" width="220" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-button
            v-if="scope.row.status === '0'"
            link
            type="success"
            icon="Select"
            @click="handleApprove(scope.row)"
            v-hasPermi="['lab:reservation:approve']"
          >通过</el-button>
          <el-button
            v-if="scope.row.status === '0'"
            link
            type="danger"
            icon="CloseBold"
            @click="openReject(scope.row)"
            v-hasPermi="['lab:reservation:approve']"
          >驳回</el-button>
          <el-button
            v-if="scope.row.status === '0' || scope.row.status === '1'"
            link
            type="warning"
            icon="CircleClose"
            @click="handleCancel(scope.row)"
            v-hasPermi="['lab:reservation:approve']"
          >撤销</el-button>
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

    <!-- 驳回原因对话框 -->
    <el-dialog title="驳回预约申请" v-model="rejectOpen" width="480px" append-to-body>
      <el-form ref="rejectRef" :model="rejectForm" :rules="rejectRules" label-width="90px">
        <el-form-item label="预约单号">
          <el-input v-model="rejectForm.reservationNo" disabled />
        </el-form-item>
        <el-form-item label="驳回原因" prop="rejectReason">
          <el-input
            v-model="rejectForm.rejectReason"
            type="textarea"
            :rows="3"
            placeholder="请填写驳回原因，将展示给申请人"
            maxlength="255"
            show-word-limit
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="danger" @click="submitReject">确认驳回</el-button>
          <el-button @click="rejectOpen = false">取 消</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="LabReservationAudit">
import { listReservation, approveReservation, cancelReservation } from "@/api/lab/reservation"

const { proxy } = getCurrentInstance()
const route = useRoute()
const { lab_reservation_status } = useDict("lab_reservation_status")

const reservationList = ref([])
const loading = ref(true)
const showSearch = ref(true)
const total = ref(0)
const pendingCount = ref(0)
const rejectOpen = ref(false)

const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    reservationNo: undefined,
    applicantName: undefined,
    equipmentName: undefined,
    status: route.query.status ? String(route.query.status) : "0"
  },
  rejectForm: {
    reservationId: undefined,
    reservationNo: undefined,
    rejectReason: undefined
  },
  rejectRules: {
    rejectReason: [{ required: true, message: "请填写驳回原因", trigger: "blur" }]
  }
})

const { queryParams, rejectForm, rejectRules } = toRefs(data)

/** 查询待审批预约列表 */
function getList() {
  loading.value = true
  listReservation(queryParams.value).then(response => {
    reservationList.value = response.rows
    total.value = response.total
    loading.value = false
  })
  // 统计待审批总数
  listReservation({ pageNum: 1, pageSize: 1, status: "0" }).then(response => {
    pendingCount.value = response.total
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
  queryParams.value.status = "0"
  handleQuery()
}

/** 审批通过 */
function handleApprove(row) {
  proxy.$modal.confirm('确认通过预约单"' + row.reservationNo + '"吗？通过后设备【' + row.equipmentName + '】将锁定为“已预约”。').then(function () {
    return approveReservation({ reservationId: row.reservationId, status: "1" })
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("已通过该预约")
  }).catch(() => {})
}

/** 打开驳回对话框 */
function openReject(row) {
  rejectForm.value = {
    reservationId: row.reservationId,
    reservationNo: row.reservationNo,
    rejectReason: undefined
  }
  rejectOpen.value = true
}

/** 提交驳回 */
function submitReject() {
  proxy.$refs["rejectRef"].validate(valid => {
    if (valid) {
      approveReservation({
        reservationId: rejectForm.value.reservationId,
        status: "2",
        rejectReason: rejectForm.value.rejectReason
      }).then(() => {
        rejectOpen.value = false
        getList()
        proxy.$modal.msgSuccess("已驳回该预约")
      })
    }
  })
}

/** 撤销预约 */
function handleCancel(row) {
  proxy.$modal.confirm('是否确认撤销预约单"' + row.reservationNo + '"？撤销后设备将释放为“在库”。').then(function () {
    return cancelReservation(row.reservationId)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("已撤销该预约")
  }).catch(() => {})
}

/** 待审批行高亮 */
function tableRowClassName({ row }) {
  return row.status === "0" ? "audit-row-pending" : ""
}

/** 导出预约记录 */
function handleExport() {
  proxy.download("lab/reservation/export", { ...queryParams.value }, "预约审批_" + new Date().getTime() + ".xlsx")
}

/** 响应看板跳转时携带的状态筛选变化 */
watch(() => route.query.status, (val) => {
  queryParams.value.status = val ? String(val) : "0"
  queryParams.value.pageNum = 1
  getList()
})

getList()
</script>

<style scoped>
:deep(.audit-row-pending) {
  --el-table-tr-bg-color: #fffbf0;
}
:deep(.audit-row-pending:hover > td.el-table__cell) {
  background-color: #fff4d6 !important;
}
</style>