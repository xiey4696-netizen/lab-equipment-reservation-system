<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch">
      <el-form-item label="资产编号" prop="assetNo">
        <el-input
          v-model="queryParams.assetNo"
          placeholder="请输入资产编号"
          clearable
          style="width: 180px"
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
      <el-form-item label="设备分类" prop="categoryId">
        <el-select v-model="queryParams.categoryId" placeholder="请选择分类" clearable style="width: 160px">
          <el-option
            v-for="item in categoryOptions"
            :key="item.categoryId"
            :label="item.categoryName"
            :value="item.categoryId"
          />
        </el-select>
      </el-form-item>
      <el-form-item label="所属实验室" prop="labId">
        <el-select v-model="queryParams.labId" placeholder="请选择实验室" clearable style="width: 180px">
          <el-option
            v-for="item in labOptions"
            :key="item.labId"
            :label="item.labName"
            :value="item.labId"
          />
        </el-select>
      </el-form-item>
      <el-form-item label="设备状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="请选择状态" clearable style="width: 140px">
          <el-option
            v-for="dict in lab_equipment_status"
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
        <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['lab:equipment:add']">新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="success" plain icon="Edit" :disabled="single" @click="handleUpdate" v-hasPermi="['lab:equipment:edit']">修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete" v-hasPermi="['lab:equipment:remove']">删除</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['lab:equipment:list']">导出台账</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="equipmentList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="资产编号" align="center" prop="assetNo" width="130" />
      <el-table-column label="设备名称" align="center" prop="equipmentName" :show-overflow-tooltip="true" />
      <el-table-column label="设备分类" align="center" prop="categoryName" width="110" />
      <el-table-column label="规格型号" align="center" prop="model" :show-overflow-tooltip="true" />
      <el-table-column label="所属实验室" align="center" prop="labName" width="140" />
      <el-table-column label="状态" align="center" prop="status" width="90">
        <template #default="scope">
          <dict-tag :options="lab_equipment_status" :value="scope.row.status" />
        </template>
      </el-table-column>
      <el-table-column label="采购单价(元)" align="center" prop="price" width="120">
        <template #default="scope">
          <span class="price-text">¥ {{ formatPrice(scope.row.price) }}</span>
        </template>
      </el-table-column>
      <el-table-column label="采购日期" align="center" prop="purchaseDate" width="110" />
      <el-table-column label="保管人" align="center" prop="keeper" width="90" />
      <el-table-column label="备注" align="center" prop="remark" :show-overflow-tooltip="true" />
      <el-table-column label="操作" align="center" width="230" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['lab:equipment:edit']">修改</el-button>
          <el-button
            v-if="scope.row.status === '0'"
            link
            type="danger"
            icon="CircleClose"
            @click="handleScrap(scope.row)"
            v-hasPermi="['lab:equipment:edit']"
          >报废</el-button>
          <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['lab:equipment:remove']">删除</el-button>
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

    <!-- 添加或修改设备对话框 -->
    <el-dialog :title="title" v-model="open" width="680px" append-to-body>
      <el-form ref="equipmentRef" :model="form" :rules="rules" label-width="95px">
        <el-row>
          <el-col :span="12">
            <el-form-item label="资产编号" prop="assetNo">
              <el-input v-model="form.assetNo" placeholder="如：EQ-2026-0017" maxlength="40" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="设备名称" prop="equipmentName">
              <el-input v-model="form.equipmentName" placeholder="请输入设备名称" maxlength="80" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="12">
            <el-form-item label="设备分类" prop="categoryId">
              <el-select v-model="form.categoryId" placeholder="请选择分类" style="width: 100%">
                <el-option
                  v-for="item in categoryOptions"
                  :key="item.categoryId"
                  :label="item.categoryName"
                  :value="item.categoryId"
                />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="所属实验室" prop="labId">
              <el-select v-model="form.labId" placeholder="请选择实验室" style="width: 100%">
                <el-option
                  v-for="item in labOptions"
                  :key="item.labId"
                  :label="item.labName"
                  :value="item.labId"
                />
              </el-select>
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item label="规格型号" prop="model">
          <el-input v-model="form.model" placeholder="请输入规格型号" maxlength="80" />
        </el-form-item>
        <el-row>
          <el-col :span="12">
            <el-form-item label="采购单价" prop="price">
              <el-input-number v-model="form.price" :min="0" :precision="2" :step="100" controls-position="right" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="采购日期" prop="purchaseDate">
              <el-date-picker
                v-model="form.purchaseDate"
                type="date"
                value-format="YYYY-MM-DD"
                placeholder="请选择采购日期"
                style="width: 100%"
              />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="12">
            <el-form-item label="保管人" prop="keeper">
              <el-input v-model="form.keeper" placeholder="请输入保管人" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="设备状态">
              <div class="status-readonly">
                <dict-tag :options="lab_equipment_status" :value="form.equipmentId ? form.status : '0'" />
                <span class="status-hint">由预约、借还、报修、报废流程自动流转，不可手工修改</span>
              </div>
            </el-form-item>
          </el-col>
        </el-row>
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

<script setup name="LabEquipment">
import { listEquipment, getEquipment, addEquipment, updateEquipment, delEquipment, scrapEquipment } from "@/api/lab/equipment"
import { listCategory } from "@/api/lab/category"
import { listLaboratory } from "@/api/lab/laboratory"

const { proxy } = getCurrentInstance()
const route = useRoute()
const { lab_equipment_status } = useDict("lab_equipment_status")

const equipmentList = ref([])
const categoryOptions = ref([])
const labOptions = ref([])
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
    assetNo: undefined,
    equipmentName: undefined,
    categoryId: undefined,
    labId: undefined,
    status: route.query.status ? String(route.query.status) : undefined
  },
  rules: {
    assetNo: [{ required: true, message: "资产编号不能为空", trigger: "blur" }],
    equipmentName: [{ required: true, message: "设备名称不能为空", trigger: "blur" }],
    categoryId: [{ required: true, message: "请选择设备分类", trigger: "change" }],
    labId: [{ required: true, message: "请选择所属实验室", trigger: "change" }]
  }
})

const { queryParams, form, rules } = toRefs(data)

/** 查询设备台账列表 */
function getList() {
  loading.value = true
  listEquipment(queryParams.value).then(response => {
    equipmentList.value = response.rows
    total.value = response.total
    loading.value = false
  })
}

/** 加载分类与实验室下拉选项 */
function loadOptions() {
  listCategory({ pageNum: 1, pageSize: 999 }).then(response => {
    categoryOptions.value = response.rows
  })
  listLaboratory({ pageNum: 1, pageSize: 999 }).then(response => {
    labOptions.value = response.rows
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
    equipmentId: undefined,
    assetNo: undefined,
    equipmentName: undefined,
    categoryId: undefined,
    model: undefined,
    labId: undefined,
    status: "0",
    price: 0,
    purchaseDate: undefined,
    keeper: undefined,
    remark: undefined
  }
  proxy.resetForm("equipmentRef")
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
  ids.value = selection.map(item => item.equipmentId)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

/** 新增按钮操作 */
function handleAdd() {
  reset()
  open.value = true
  title.value = "新增设备"
}

/** 修改按钮操作 */
function handleUpdate(row) {
  reset()
  const equipmentId = row.equipmentId || ids.value[0]
  getEquipment(equipmentId).then(response => {
    form.value = response.data
    open.value = true
    title.value = "修改设备"
  })
}

/** 提交按钮 */
function submitForm() {
  proxy.$refs["equipmentRef"].validate(valid => {
    if (valid) {
      if (form.value.equipmentId != undefined) {
        updateEquipment(form.value).then(response => {
          proxy.$modal.msgSuccess("修改成功")
          open.value = false
          getList()
        })
      } else {
        addEquipment(form.value).then(response => {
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
  const delIds = row.equipmentId || ids.value
  proxy.$modal.confirm('是否确认删除设备编号为"' + delIds + '"的数据项？').then(function () {
    return delEquipment(delIds)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("删除成功")
  }).catch(() => {})
}

/** 采购单价格式化（千分位保留两位小数） */
function formatPrice(value) {
  const num = Number(value || 0)
  return num.toLocaleString("zh-CN", { minimumFractionDigits: 2, maximumFractionDigits: 2 })
}

/** 导出设备台账 */
function handleExport() {
  proxy.download("lab/equipment/export", { ...queryParams.value }, "设备台账_" + new Date().getTime() + ".xlsx")
}

/** 设备报废 */
function handleScrap(row) {
  proxy.$modal.confirm('是否确认将设备【' + row.equipmentName + '（' + row.assetNo + '）】办理报废？报废后该设备将不可再预约、借出或报修。').then(function () {
    return scrapEquipment(row.equipmentId)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("设备已办理报废")
  }).catch(() => {})
}

/** 响应看板跳转时携带的状态筛选变化 */
watch(() => route.query.status, (val) => {
  queryParams.value.status = val ? String(val) : undefined
  queryParams.value.pageNum = 1
  getList()
})

loadOptions()
getList()
</script>

<style scoped>
.price-text {
  font-variant-numeric: tabular-nums;
  color: #0f2742;
  font-weight: 500;
}
.status-readonly {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 8px;
  min-height: 32px;
}
.status-hint {
  font-size: 12px;
  color: #94a3b8;
  line-height: 1.4;
}
</style>