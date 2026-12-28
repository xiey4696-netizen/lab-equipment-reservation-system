<template>
  <div class="app-container">
    <el-alert
      title="预约规则：仅“在库”设备可预约；同一设备同一日期时段不可重复预约；提交后需设备管理员审批，通过后设备锁定为“已预约”，凭预约单办理借出；已办理借出且设备未归还的预约不可取消。"
      type="info"
      :closable="false"
      show-icon
      style="margin-bottom: 12px"
    />
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch">
      <el-form-item label="预约单号" prop="reservationNo">
        <el-input
          v-model="queryParams.reservationNo"
          placeholder="请输入预约单号"
          clearable
          style="width: 200px"
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="设备名称" prop="equipmentName">
        <el-input
          v-model="queryParams.equipmentName"
          placeholder="请输入设备名称"
          clearable
          style="width: 180px"
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="使用日期" prop="useDate">
        <el-date-picker
          v-model="queryParams.useDate"
          type="date"
          value-format="YYYY-MM-DD"
          placeholder="选择使用日期"
          clearable
          style="width: 150px"
        />
      </el-form-item>
      <el-form-item label="预约状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="请选择状态" clearable style="width: 140px">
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
        <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['lab:reservation:add']">新增预约</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete" v-hasPermi="['lab:reservation:remove']">删除</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['lab:reservation:list']">导出</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="reservationList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="预约单号" align="center" prop="reservationNo" width="160" />
      <el-table-column label="设备名称" align="center" prop="equipmentName" :show-overflow-tooltip="true" />
      <el-table-column label="资产编号" align="center" prop="assetNo" width="130" />
      <el-table-column label="所属实验室" align="center" prop="labName" width="140" />
      <el-table-column label="使用日期" align="center" prop="useDate" width="110" />
      <el-table-column label="使用时段" align="center" width="130">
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
      <el-table-column label="驳回原因" align="center" prop="rejectReason" :show-overflow-tooltip="true" />
      <el-table-column label="操作" align="center" width="220" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-button
            v-if="scope.row.status === '0'"
            link
            type="primary"
            icon="Edit"
            @click="handleUpdate(scope.row)"
            v-hasPermi="['lab:reservation:edit']"
          >修改</el-button>
          <el-button
            v-if="scope.row.status === '0' || scope.row.status === '1'"
            link
            type="warning"
            icon="CircleClose"
            @click="handleCancel(scope.row)"
            v-hasPermi="['lab:reservation:cancel']"
          >取消</el-button>
          <el-button
            v-if="scope.row.status !== '1'"
            link
            type="primary"
            icon="Delete"
            @click="handleDelete(scope.row)"
            v-hasPermi="['lab:reservation:remove']"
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

    <!-- 添加或修改预约对话框 -->
    <el-dialog :title="title" v-model="open" width="620px" append-to-body>
      <el-form ref="reservationRef" :model="form" :rules="rules" label-width="95px">
        <el-form-item label="预约设备" prop="equipmentId">
          <el-select v-model="form.equipmentId" placeholder="请选择可预约的在库设备" filterable style="width: 100%">
            <el-option
              v-for="item in equipmentOptions"
              :key="item.equipmentId"
              :label="item.equipmentName + '（' + item.assetNo + ' · ' + (item.labName || '') + '）'"
              :value="item.equipmentId"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="使用日期" prop="useDate">
          <el-date-picker
            v-model="form.useDate"
            type="date"
            value-format="YYYY-MM-DD"
            placeholder="请选择使用日期"
            :disabled-date="disabledDate"
            style="width: 100%"
          />
        </el-form-item>
        <el-row>
          <el-col :span="12">
            <el-form-item label="开始时段" prop="startTime">
              <el-select v-model="form.startTime" placeholder="开始时间" style="width: 100%" @change="onStartChange">
                <el-option v-for="t in timeOptions" :key="t" :label="t" :value="t" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="结束时段" prop="endTime">
              <el-select v-model="form.endTime" placeholder="结束时间" style="width: 100%">
                <el-option v-for="t in endTimeOptions" :key="t" :label="t" :value="t" />
              </el-select>
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item v-if="durationText" label="预约时长">
          <span class="duration-tip"><el-icon><Timer /></el-icon> 共 {{ durationText }}（{{ form.startTime }} - {{ form.endTime }}）</span>
        </el-form-item>
        <el-form-item label="使用事由" prop="purpose">
          <el-input v-model="form.purpose" type="textarea" :rows="3" placeholder="请填写实验内容或使用事由" maxlength="255" show-word-limit />
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitForm">提交预约</el-button>
          <el-button @click="cancel">取 消</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="LabReservation">
import { listReservation, getReservation, addReservation, updateReservation, cancelReservation, delReservation } from "@/api/lab/reservation"
import { listEquipment } from "@/api/lab/equipment"

const { proxy } = getCurrentInstance()
const route = useRoute()
const { lab_reservation_status } = useDict("lab_reservation_status")

const reservationList = ref([])
const equipmentOptions = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const multiple = ref(true)
const total = ref(0)
const title = ref("")

/** 可选时段：08:00 ~ 22:00，每 30 分钟一档 */
const timeOptions = computed(() => {
  const arr = []
  for (let h = 8; h <= 22; h++) {
    const hh = String(h).padStart(2, "0")
    arr.push(hh + ":00")
    if (h < 22) {
      arr.push(hh + ":30")
    }
  }
  return arr
})

/** 结束时段可选项：必须晚于开始时段 */
const endTimeOptions = computed(() => {
  if (!form.value.startTime) {
    return timeOptions.value
  }
  return timeOptions.value.filter(t => t > form.value.startTime)
})

/** 预约时长提示 */
const durationText = computed(() => {
  const s = form.value.startTime
  const e = form.value.endTime
  if (!s || !e || s >= e) return ""
  const [sh, sm] = s.split(":").map(Number)
  const [eh, em] = e.split(":").map(Number)
  const minutes = (eh * 60 + em) - (sh * 60 + sm)
  if (minutes <= 0) return ""
  const hours = minutes / 60
  return (Number.isInteger(hours) ? hours : hours.toFixed(1)) + " 小时"
})

/** 开始时段变化后，自动修正不合法的结束时段 */
function onStartChange(val) {
  if (form.value.endTime && val && form.value.endTime <= val) {
    form.value.endTime = undefined
  }
}

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    reservationNo: undefined,
    equipmentName: undefined,
    useDate: undefined,
    status: route.query.status ? String(route.query.status) : undefined
  },
  rules: {
    equipmentId: [{ required: true, message: "请选择预约设备", trigger: "change" }],
    useDate: [{ required: true, message: "请选择使用日期", trigger: "change" }],
    startTime: [{ required: true, message: "请选择开始时段", trigger: "change" }],
    endTime: [{ required: true, message: "请选择结束时段", trigger: "change" }],
    purpose: [{ required: true, message: "请填写使用事由", trigger: "blur" }]
  }
})

const { queryParams, form, rules } = toRefs(data)

/** 日期不可早于今天 */
function disabledDate(time) {
  const today = new Date()
  today.setHours(0, 0, 0, 0)
  return time.getTime() < today.getTime()
}

/** 查询预约列表 */
function getList() {
  loading.value = true
  listReservation(queryParams.value).then(response => {
    reservationList.value = response.rows
    total.value = response.total
    loading.value = false
  })
}

/** 加载在库设备下拉 */
function loadEquipmentOptions() {
  listEquipment({ pageNum: 1, pageSize: 999, status: "0" }).then(response => {
    equipmentOptions.value = response.rows
  })
}

/** 取消按钮 */
function cancel() {
  open.value = false
  reset()
}

/** 表单重置 */
function reset() {
  form.value = {
    reservationId: undefined,
    equipmentId: undefined,
    useDate: undefined,
    startTime: undefined,
    endTime: undefined,
    purpose: undefined
  }
  proxy.resetForm("reservationRef")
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
  ids.value = selection.map(item => item.reservationId)
  multiple.value = !selection.length
}

/** 新增预约 */
function handleAdd() {
  reset()
  loadEquipmentOptions()
  open.value = true
  title.value = "新增设备预约"
}

/** 修改预约 */
function handleUpdate(row) {
  reset()
  const reservationId = row.reservationId || ids.value[0]
  loadEquipmentOptions()
  getReservation(reservationId).then(response => {
    form.value = response.data
    open.value = true
    title.value = "修改设备预约"
  })
}

/** 提交预约 */
function submitForm() {
  proxy.$refs["reservationRef"].validate(valid => {
    if (valid) {
      if (form.value.startTime && form.value.endTime && form.value.startTime >= form.value.endTime) {
        proxy.$modal.msgWarning("结束时段必须晚于开始时段")
        return
      }
      if (form.value.reservationId != undefined) {
        updateReservation(form.value).then(response => {
          proxy.$modal.msgSuccess("预约修改成功")
          open.value = false
          getList()
        })
      } else {
        addReservation(form.value).then(response => {
          proxy.$modal.msgSuccess("预约申请已提交，请等待设备管理员审批")
          open.value = false
          getList()
        })
      }
    }
  })
}

/** 取消预约 */
function handleCancel(row) {
  proxy.$modal.confirm('是否确认取消预约单"' + row.reservationNo + '"？').then(function () {
    return cancelReservation(row.reservationId)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("已取消预约")
  }).catch(() => {})
}

/** 删除预约 */
function handleDelete(row) {
  const delIds = row.reservationId || ids.value
  proxy.$modal.confirm('是否确认删除预约编号为"' + delIds + '"的数据项？').then(function () {
    return delReservation(delIds)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("删除成功")
  }).catch(() => {})
}

/** 导出预约记录 */
function handleExport() {
  proxy.download("lab/reservation/export", { ...queryParams.value }, "预约记录_" + new Date().getTime() + ".xlsx")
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
.duration-tip {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 2px 10px;
  border-radius: 10px;
  background: #ecfdf5;
  color: #0e8f84;
  font-size: 13px;
  line-height: 22px;
}
</style>