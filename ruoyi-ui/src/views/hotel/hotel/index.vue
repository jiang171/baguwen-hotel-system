<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="88px">
      <el-form-item label="酒店名称" prop="hotelName">
        <el-input v-model="queryParams.hotelName" placeholder="请输入酒店名称" clearable style="width: 220px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="所在城市" prop="city">
        <el-input v-model="queryParams.city" placeholder="请输入所在城市" clearable style="width: 180px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="酒店状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="酒店状态" clearable style="width: 160px">
          <el-option v-for="dict in hotel_status" :key="dict.value" :label="dict.label" :value="dict.value" />
        </el-select>
      </el-form-item>
      <el-form-item label="所属星级" prop="starLevel">
        <el-select v-model="queryParams.starLevel" placeholder="所属星级" clearable style="width: 160px">
          <el-option label="五星级" value="五星级" />
          <el-option label="四星级" value="四星级" />
          <el-option label="三星级" value="三星级" />
          <el-option label="无星级" value="无星级" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['hotel:hotel:add']">新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="success" plain icon="Edit" :disabled="single" @click="handleUpdate" v-hasPermi="['hotel:hotel:edit']">修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete" v-hasPermi="['hotel:hotel:remove']">删除</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['hotel:hotel:export']">导出</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="hotelList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="50" align="center" />
      <el-table-column label="酒店名称" align="center" prop="hotelName" :show-overflow-tooltip="true" min-width="200" />
      <el-table-column label="酒店编号" align="center" prop="hotelCode" width="120" />
      <el-table-column label="所属分公司" align="center" prop="parentDeptName" width="140" />
      <el-table-column label="所属星级" align="center" prop="starLevel" width="90" />
      <el-table-column label="所在城市" align="center" prop="city" width="90" />
      <el-table-column label="详细地址" align="center" prop="address" :show-overflow-tooltip="true" min-width="180" />
      <el-table-column label="联系电话" align="center" prop="phone" width="120" />
      <el-table-column label="营业时间" align="center" prop="businessHours" width="120" />
      <el-table-column label="酒店状态" align="center" width="90">
        <template #default="scope">
          <el-tag :type="scope.row.status === '0' ? 'success' : (scope.row.status === '1' ? 'warning' : 'danger')">
            {{ statusText(scope.row.status) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="负责人" align="center" prop="manager" width="90" />
      <el-table-column label="负责人电话" align="center" prop="managerPhone" width="120" />
      <el-table-column label="操作" align="center" width="150" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['hotel:hotel:edit']">修改</el-button>
          <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['hotel:hotel:remove']">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

    <!-- 添加或修改酒店对话框 -->
    <el-dialog :title="title" v-model="open" width="680px" append-to-body>
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
        <el-row>
          <el-col :span="12">
            <el-form-item label="酒店名称" prop="hotelName">
              <el-input v-model="form.hotelName" placeholder="请输入酒店名称" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="酒店编号" prop="hotelCode">
              <el-input v-model="form.hotelCode" placeholder="请输入酒店编号" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="所属分公司" prop="parentId">
              <el-tree-select v-model="form.parentId" :data="deptOptions" :props="{ value: 'id', label: 'label', children: 'children' }"
                value-key="id" placeholder="请选择所属分公司" check-strictly />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="所属星级" prop="starLevel">
              <el-select v-model="form.starLevel" placeholder="请选择所属星级" style="width: 100%">
                <el-option label="五星级" value="五星级" />
                <el-option label="四星级" value="四星级" />
                <el-option label="三星级" value="三星级" />
                <el-option label="无星级" value="无星级" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="所在城市" prop="city">
              <el-input v-model="form.city" placeholder="请输入所在城市" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="联系电话" prop="phone">
              <el-input v-model="form.phone" placeholder="请输入联系电话" />
            </el-form-item>
          </el-col>
          <el-col :span="24">
            <el-form-item label="详细地址" prop="address">
              <el-input v-model="form.address" placeholder="请输入详细地址" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="营业时间" prop="businessHours">
              <el-input v-model="form.businessHours" placeholder="如: 全天 24 小时" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="酒店状态" prop="status">
              <el-radio-group v-model="form.status">
                <el-radio v-for="dict in hotel_status" :key="dict.value" :value="dict.value">{{ dict.label }}</el-radio>
              </el-radio-group>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="负责人" prop="manager">
              <el-input v-model="form.manager" placeholder="请输入负责人" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="负责人电话" prop="managerPhone">
              <el-input v-model="form.managerPhone" placeholder="请输入负责人电话" />
            </el-form-item>
          </el-col>
          <el-col :span="24">
            <el-form-item label="备注" prop="remark">
              <el-input v-model="form.remark" type="textarea" placeholder="请输入备注" />
            </el-form-item>
          </el-col>
        </el-row>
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

<script setup name="Hotel">
import { listHotel, getHotel, addHotel, updateHotel, delHotel } from '@/api/hotel/hotel'
import { listDept } from '@/api/system/dept'

const { proxy } = getCurrentInstance()
const hotelList = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const title = ref('')
const deptOptions = ref([])

const hotel_status = ref([
  { label: '营业中', value: '0' },
  { label: '装修中', value: '1' },
  { label: '已停业', value: '2' }
])

const data = reactive({
  form: {},
  queryParams: { pageNum: 1, pageSize: 10, hotelName: undefined, city: undefined, status: undefined, starLevel: undefined },
  rules: {
    hotelName: [{ required: true, message: '酒店名称不能为空', trigger: 'blur' }],
    parentId: [{ required: true, message: '请选择所属分公司', trigger: 'change' }],
    city: [{ required: true, message: '所在城市不能为空', trigger: 'blur' }],
    phone: [{ required: true, message: '联系电话不能为空', trigger: 'blur' }]
  }
})

const { queryParams, form, rules } = toRefs(data)

function statusText(status) {
  const item = hotel_status.value.find(d => d.value === status)
  return item ? item.label : status
}

function mapDept(node) {
  return {
    id: node.deptId,
    label: node.deptName,
    children: node.children ? node.children.map(mapDept) : []
  }
}

function getDeptTree() {
  listDept().then(response => {
    const tree = proxy.handleTree(response.data, 'deptId')
    deptOptions.value = tree.map(mapDept)
  })
}

/** 查询酒店列表 */
function getList() {
  loading.value = true
  listHotel(queryParams.value).then(response => {
    hotelList.value = response.rows
    total.value = response.total
    loading.value = false
  })
}

// 取消按钮
function cancel() {
  open.value = false
  reset()
}

// 表单重置
function reset() {
  form.value = {
    hotelId: undefined,
    parentId: undefined,
    deptId: undefined,
    hotelName: undefined,
    hotelCode: undefined,
    starLevel: undefined,
    city: undefined,
    address: undefined,
    phone: undefined,
    businessHours: undefined,
    status: '0',
    manager: undefined,
    managerPhone: undefined,
    remark: undefined
  }
  proxy.resetForm('formRef')
}

/** 搜索按钮操作 */
function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

/** 重置按钮操作 */
function resetQuery() {
  proxy.resetForm('queryRef')
  handleQuery()
}

/** 多选框选中数据 */
function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.hotelId)
  single.value = selection.length !== 1
  multiple.value = !selection.length
}

/** 新增按钮操作 */
function handleAdd() {
  reset()
  getDeptTree()
  open.value = true
  title.value = '添加酒店'
}

/** 修改按钮操作 */
function handleUpdate(row) {
  reset()
  getDeptTree()
  const hotelId = row.hotelId || ids.value
  getHotel(hotelId).then(response => {
    form.value = response.data
    open.value = true
    title.value = '修改酒店'
  })
}

/** 提交按钮 */
function submitForm() {
  proxy.$refs['formRef'].validate(valid => {
    if (valid) {
      if (form.value.hotelId != null) {
        updateHotel(form.value).then(response => {
          proxy.$modal.msgSuccess('修改成功')
          open.value = false
          getList()
        })
      } else {
        addHotel(form.value).then(response => {
          proxy.$modal.msgSuccess('新增成功')
          open.value = false
          getList()
        })
      }
    }
  })
}

/** 删除按钮操作 */
function handleDelete(row) {
  const hotelIds = row.hotelId || ids.value
  proxy.$modal.confirm('是否确认删除酒店编号为"' + hotelIds + '"的数据项？').then(function () {
    return delHotel(hotelIds)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess('删除成功')
  }).catch(() => {})
}

/** 导出按钮操作 */
function handleExport() {
  proxy.download('hotel/hotel/export', { ...queryParams.value }, `hotel_${new Date().getTime()}.xlsx`)
}

getList()
</script>
