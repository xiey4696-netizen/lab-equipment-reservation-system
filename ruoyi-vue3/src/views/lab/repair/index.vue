<template>
  <div class="app-container">
    <el-alert
      title="报修规则：仅“在库”设备可提交报修；提交后设备状态变为“维修中”，不可被预约；维修完成后设备自动恢复为“在库”。"
      type="info"
      :closable="false"
      show-icon
      style="margin-bottom: 12px"
    />
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch">
      <el-form-item label="报修单号" prop="repairNo">
        <el-input
          v-model="queryParams.repairNo"
          placeholder="请输入报修单号"
          clearable
          style="width: 190px"
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="报修人" prop="reporterName">
        <el-input
          v-model="queryParams.reporterName"
          placeholder="请输入报修人"
          clearable
          style="width: 130px"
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
      <el-form-item label="报修状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="请选择状态" clearable style="width: 140px">
          <el-option
            v-for="dict in lab_repair_status"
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
        <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['lab:repair:add']">新增报修</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete" v-hasPermi="['lab:repair:remove']">删除</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['lab:repair:list']">导出</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="repairList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="报修单号" align="center" prop="repairNo" width="160" />
      <el-table-column label="设备名称" align="center" prop="equipmentName" :show-overflow-tooltip="true" />
      <el-table-column label="资产编号" align="center" prop="assetNo" width="130" />
      <el-table-column label="报修人" align="center" prop="reporterName" width="90" />
      <el-table-column label="故障描述" align="center" prop="faultDesc" :show-overflow-tooltip="true" />
      <el-table-column label="报修时间" align="center" prop="reportTime" width="160" />
      <el-table-column label="状态" align="center" prop="status" width="90">
        <template #default="scope">
          <dict-tag :options="lab_repair_status" :value="scope.row.status" />
        </template>
      </el-table-column>
      <el-table-column label="维修人" align="center" prop="repairUser" width="110" />
      <el-table-column label="维修结果" align="center" prop="repairResult" :show-overflow-tooltip="true" />
      <el-table-column label="完成时间" align="center" prop="finishTime" width="160" />
      <el-table-column label="操作" align="center" width="220" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-button
            v-if="scope.row.status === '0'"
            link
            type="primary"
            icon="Tools"
            @click="openHandle(scope.row, '1')"
            v-hasPermi="['lab:repair:handle']"
          >开始维修</el-button>
          <el-button
            v-if="scope.row.status === '0' || scope.row.status === '1'"
            link
            type="success"
            icon="CircleCheck"
            @click="openHandle(scope.row, '2')"
            v-hasPermi="['lab:repair:handle']"
          >完成维修</el-button>
          <el-button
            v-if="scope.row.status === '2'"
            link
            type="primary"
            icon="Delete"
            @click="handleDelete(scope.row)"
            v-hasPermi="['lab:repair:remove']"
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

    <!-- 新增报修对话框 -->
    <el-dialog title="新增设备报修" v-model="addOpen" width="560px" append-to-body>
      <el-form ref="repairRef" :model="addForm" :rules="addRules" label-width="95px">
        <el-form-item label="报修设备" prop="equipmentId">
          <el-select v-model="addForm.equipmentId" placeholder="请选择在库设备" filterable style="width: 100%">
            <el-option
              v-for="item in equipmentOptions"
              :key="item.equipmentId"
              :label="item.equipmentName + '（' + item.assetNo + ' · ' + (item.labName || '') + '）'"
              :value="item.equipmentId"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="故障描述" prop="faultDesc">
          <el-input
            v-model="addForm.faultDesc"
            type="textarea"
            :rows="4"
            placeholder="请详细描述故障现象，例如：开机无显示、接口松动、无法充电等"
            maxlength="500"
            show-word-limit
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitAdd">提交报修</el-button>
          <el-button @click="addOpen = false">取 消</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- 处理报修对话框 -->
    <el-dialog :title="handleTitle" v-model="handleOpen" width="540px" append-to-body>
      <el-form ref="handleRef" :model="handleForm" :rules="handleRules" label-width="95px">
        <el-form-item label="报修单号">
          <el-input v-model="handleForm.repairNo" disabled />
        </el-form-item>
        <el-form-item label="设备名称">
          <el-input v-model="handleForm.equipmentName" disabled />
        </el-form-item>
        <el-form-item label="维修人" prop="repairUser">
          <el-input v-model="handleForm.repairUser" placeholder="如：校内维修-李工（不填默认当前登录人）" maxlength="30" />
        </el-form-item>
        <el-form-item v-if="handleForm.status === '2'" label="维修结果" prop="repairResult">
          <el-input
            v-model="handleForm.repairResult"
            type="textarea"
            :rows="3"
            placeholder="请填写维修过程与结果"
            maxlength="500"
            show-word-limit
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitHandle">确 定</el-button>
          <el-button @click="handleOpen = false">取 消</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="LabRepair">
import { listRepair, addRepair, handleRepair, delRepair } from "@/api/lab/repair"
import { listEquipment } from "@/api/lab/equipment"

const { proxy } = getCurrentInstance()
const route = useRoute()
const { lab_repair_status } = useDict("lab_repair_status")

const repairList = ref([])
const equipmentOptions = ref([])
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const multiple = ref(true)
const total = ref(0)
const addOpen = ref(false)
const handleOpen = ref(false)
const handleTitle = ref("")

const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    repairNo: undefined,
    reporterName: undefined,
    equipmentName: undefined,
    status: route.query.status ? String(route.query.status) : undefined
  },
  addForm: {
    equipmentId: undefined,
    faultDesc: undefined
  },
  addRules: {
    equipmentId: [{ required: true, message: "请选择报修设备", trigger: "change" }],
    faultDesc: [{ required: true, message: "请填写故障描述", trigger: "blur" }]
  },
  handleForm: {
    repairId: undefined,
    repairNo: undefined,
    equipmentName: undefined,
    status: "1",
    repairUser: undefined,
    repairResult: undefined
  },
  handleRules: {
    repairResult: [{ required: true, message: "请填写维修结果", trigger: "blur" }]
  }
})

const { queryParams, addForm, addRules, handleForm, handleRules } = toRefs(data)

/** 查询报修列表 */
function getList() {
  loading.value = true
  listRepair(queryParams.value).then(response => {
    repairList.value = response.rows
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
  ids.value = selection.map(item => item.repairId)
  multiple.value = !selection.length
}

/** 打开新增报修对话框 */
function handleAdd() {
  addForm.value = { equipmentId: undefined, faultDesc: undefined }
  listEquipment({ pageNum: 1, pageSize: 999, status: "0" }).then(response => {
    equipmentOptions.value = response.rows
  })
  addOpen.value = true
}

/** 提交报修 */
function submitAdd() {
  proxy.$refs["repairRef"].validate(valid => {
    if (valid) {
      addRepair(addForm.value).then(() => {
        proxy.$modal.msgSuccess("报修已提交，设备状态已更新为“维修中”")
        addOpen.value = false
        getList()
      })
    }
  })
}

/** 打开处理对话框 */
function openHandle(row, status) {
  handleForm.value = {
    repairId: row.repairId,
    repairNo: row.repairNo,
    equipmentName: row.equipmentName,
    status: status,
    repairUser: row.repairUser || undefined,
    repairResult: row.repairResult || undefined
  }
  handleTitle.value = status === "1" ? "开始维修" : "完成维修"
  handleOpen.value = true
}

/** 提交处理 */
function submitHandle() {
  proxy.$refs["handleRef"].validate(valid => {
    if (valid) {
      handleRepair(handleForm.value).then(() => {
        proxy.$modal.msgSuccess(handleForm.value.status === "1" ? "已开始维修" : "维修已完成，设备已恢复为“在库”")
        handleOpen.value = false
        getList()
      })
    }
  })
}

/** 删除报修记录 */
function handleDelete(row) {
  const delIds = row.repairId || ids.value
  proxy.$modal.confirm('是否确认删除报修记录编号为"' + delIds + '"的数据项？').then(function () {
    return delRepair(delIds)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("删除成功")
  }).catch(() => {})
}

/** 导出报修记录 */
function handleExport() {
  proxy.download("lab/repair/export", { ...queryParams.value }, "报修记录_" + new Date().getTime() + ".xlsx")
}

/** 响应看板跳转时携带的状态筛选变化 */
watch(() => route.query.status, (val) => {
  queryParams.value.status = val ? String(val) : undefined
  queryParams.value.pageNum = 1
  getList()
})

getList()
</script>