<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch">
      <el-form-item label="实验室名称" prop="labName">
        <el-input
          v-model="queryParams.labName"
          placeholder="请输入实验室名称"
          clearable
          style="width: 200px"
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="所在楼宇" prop="building">
        <el-input
          v-model="queryParams.building"
          placeholder="请输入所在楼宇"
          clearable
          style="width: 180px"
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="请选择状态" clearable style="width: 140px">
          <el-option
            v-for="dict in lab_lab_status"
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
        <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['lab:laboratory:add']">新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="success" plain icon="Edit" :disabled="single" @click="handleUpdate" v-hasPermi="['lab:laboratory:edit']">修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete" v-hasPermi="['lab:laboratory:remove']">删除</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="laboratoryList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="编号" align="center" prop="labId" width="70" />
      <el-table-column label="实验室名称" align="center" prop="labName" :show-overflow-tooltip="true" />
      <el-table-column label="所在楼宇" align="center" prop="building" width="130" />
      <el-table-column label="房间号" align="center" prop="roomNo" width="100" />
      <el-table-column label="负责人" align="center" prop="manager" width="100" />
      <el-table-column label="联系电话" align="center" prop="phone" width="140" />
      <el-table-column label="状态" align="center" prop="status" width="90">
        <template #default="scope">
          <dict-tag :options="lab_lab_status" :value="scope.row.status" />
        </template>
      </el-table-column>
      <el-table-column label="设备数量" align="center" prop="equipmentCount" width="100">
        <template #default="scope">
          <el-tag :type="(scope.row.equipmentCount || 0) > 0 ? 'success' : 'info'" effect="plain" round>
            {{ scope.row.equipmentCount || 0 }} 台
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="备注" align="center" prop="remark" :show-overflow-tooltip="true" />
      <el-table-column label="操作" align="center" width="180" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['lab:laboratory:edit']">修改</el-button>
          <el-button
            link
            type="primary"
            icon="Delete"
            :disabled="(scope.row.equipmentCount || 0) > 0"
            :title="(scope.row.equipmentCount || 0) > 0 ? '该实验室下仍有 ' + scope.row.equipmentCount + ' 台设备，无法删除' : ''"
            @click="handleDelete(scope.row)"
            v-hasPermi="['lab:laboratory:remove']"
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

    <!-- 添加或修改实验室对话框 -->
    <el-dialog :title="title" v-model="open" width="560px" append-to-body>
      <el-form ref="laboratoryRef" :model="form" :rules="rules" label-width="90px">
        <el-form-item label="实验室名称" prop="labName">
          <el-input v-model="form.labName" placeholder="请输入实验室名称" maxlength="60" />
        </el-form-item>
        <el-row>
          <el-col :span="12">
            <el-form-item label="所在楼宇" prop="building">
              <el-input v-model="form.building" placeholder="如：实训楼A座" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="房间号" prop="roomNo">
              <el-input v-model="form.roomNo" placeholder="如：A-301" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="12">
            <el-form-item label="负责人" prop="manager">
              <el-input v-model="form.manager" placeholder="请输入负责人" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="联系电话" prop="phone">
              <el-input v-model="form.phone" placeholder="请输入联系电话" maxlength="20" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item label="状态" prop="status">
          <el-radio-group v-model="form.status">
            <el-radio
              v-for="dict in lab_lab_status"
              :key="dict.value"
              :value="dict.value"
            >{{ dict.label }}</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input v-model="form.remark" type="textarea" placeholder="请输入备注" />
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitForm">确 定</el-button>
          <el-button @click="cancel">取 消</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="LabLaboratory">
import { listLaboratory, getLaboratory, addLaboratory, updateLaboratory, delLaboratory } from "@/api/lab/laboratory"

const { proxy } = getCurrentInstance()
const { lab_lab_status } = useDict("lab_lab_status")

const laboratoryList = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const title = ref("")

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    labName: undefined,
    building: undefined,
    status: undefined
  },
  rules: {
    labName: [{ required: true, message: "实验室名称不能为空", trigger: "blur" }],
    phone: [{ pattern: /^[0-9+\-\s]{5,20}$/, message: "请输入正确的联系电话（5-20 位数字、+ 或 -）", trigger: "blur" }]
  }
})

const { queryParams, form, rules } = toRefs(data)

/** 查询实验室列表 */
function getList() {
  loading.value = true
  listLaboratory(queryParams.value).then(response => {
    laboratoryList.value = response.rows
    total.value = response.total
    loading.value = false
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
    labId: undefined,
    labName: undefined,
    building: undefined,
    roomNo: undefined,
    manager: undefined,
    phone: undefined,
    status: "0",
    remark: undefined
  }
  proxy.resetForm("laboratoryRef")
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
  ids.value = selection.map(item => item.labId)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

/** 新增按钮操作 */
function handleAdd() {
  reset()
  open.value = true
  title.value = "新增实验室"
}

/** 修改按钮操作 */
function handleUpdate(row) {
  reset()
  const labId = row.labId || ids.value[0]
  getLaboratory(labId).then(response => {
    form.value = response.data
    open.value = true
    title.value = "修改实验室"
  })
}

/** 提交按钮 */
function submitForm() {
  proxy.$refs["laboratoryRef"].validate(valid => {
    if (valid) {
      if (form.value.labId != undefined) {
        updateLaboratory(form.value).then(response => {
          proxy.$modal.msgSuccess("修改成功")
          open.value = false
          getList()
        })
      } else {
        addLaboratory(form.value).then(response => {
          proxy.$modal.msgSuccess("新增成功")
          open.value = false
          getList()
        })
      }
    }
  })
}

/** 删除按钮操作 */
function handleDelete(row) {
  const delIds = row.labId || ids.value
  proxy.$modal.confirm('是否确认删除实验室编号为"' + delIds + '"的数据项？').then(function () {
    return delLaboratory(delIds)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("删除成功")
  }).catch(() => {})
}

getList()
</script>