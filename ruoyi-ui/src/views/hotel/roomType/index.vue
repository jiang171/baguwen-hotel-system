<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="88px">
      <el-form-item label="所属酒店" prop="deptId">
        <el-select v-model="queryParams.deptId" placeholder="请选择所属酒店" clearable filterable style="width: 240px">
          <el-option v-for="h in hotelOptions" :key="h.deptId" :label="h.hotelName" :value="h.deptId" />
        </el-select>
      </el-form-item>
      <el-form-item label="房间类型" prop="typeName">
        <el-input v-model="queryParams.typeName" placeholder="请输入房间类型" clearable style="width: 180px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="可住人数" prop="capacity">
        <el-select v-model="queryParams.capacity" placeholder="可住人数" clearable style="width: 120px">
          <el-option label="1人" :value="1" />
          <el-option label="2人" :value="2" />
          <el-option label="3人" :value="3" />
          <el-option label="4人及以上" :value="4" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['hotel:roomType:add']">新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="success" plain icon="Edit" :disabled="single" @click="handleUpdate" v-hasPermi="['hotel:roomType:edit']">修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete" v-hasPermi="['hotel:roomType:remove']">删除</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="roomTypeList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="50" align="center" />
      <el-table-column label="所属酒店" align="center" prop="hotelName" :show-overflow-tooltip="true" min-width="200" />
      <el-table-column label="房间类型" align="center" prop="typeName" width="120" />
      <el-table-column label="类型编号" align="center" prop="typeCode" width="110" />
      <el-table-column label="房型简称" align="center" prop="shortName" width="110" />
      <el-table-column label="可住人数" align="center" prop="capacity" width="90">
        <template #default="scope">{{ scope.row.capacity }} 人</template>
      </el-table-column>
      <el-table-column label="房间面积" align="center" prop="area" width="90" />
      <el-table-column label="所属楼层" align="center" prop="floors" width="100" />
      <el-table-column label="备注" align="center" prop="remark" :show-overflow-tooltip="true" min-width="160" />
      <el-table-column label="操作" align="center" width="150" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['hotel:roomType:edit']">修改</el-button>
          <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['hotel:roomType:remove']">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

    <el-dialog :title="title" v-model="open" width="640px" append-to-body>
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="所属酒店" prop="deptId">
          <el-select v-model="form.deptId" placeholder="请选择所属酒店" filterable style="width: 100%">
            <el-option v-for="h in hotelOptions" :key="h.deptId" :label="h.hotelName" :value="h.deptId" />
          </el-select>
        </el-form-item>
        <el-row>
          <el-col :span="12">
            <el-form-item label="房间类型" prop="typeName">
              <el-input v-model="form.typeName" placeholder="如: 标准单人间" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="类型编号" prop="typeCode">
              <el-input v-model="form.typeCode" placeholder="如: STD-S-01" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="房型简称" prop="shortName">
              <el-input v-model="form.shortName" placeholder="如: 标单" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="可住人数" prop="capacity">
              <el-input-number v-model="form.capacity" :min="1" :max="10" controls-position="right" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="房间面积" prop="area">
              <el-input v-model="form.area" placeholder="如: 22㎡" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="所属楼层" prop="floors">
              <el-input v-model="form.floors" placeholder="如: 1-5 层" />
            </el-form-item>
          </el-col>
          <el-col :span="24">
            <el-form-item label="房型图片" prop="image">
              <el-input v-model="form.image" placeholder="图片地址(可留空)" />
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

<script setup name="RoomType">
import { listRoomType, getRoomType, addRoomType, updateRoomType, delRoomType } from '@/api/hotel/roomType'
import { allHotel } from '@/api/hotel/hotel'

const { proxy } = getCurrentInstance()
const roomTypeList = ref([])
const hotelOptions = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const title = ref('')

const data = reactive({
  form: {},
  queryParams: { pageNum: 1, pageSize: 10, deptId: undefined, typeName: undefined, capacity: undefined },
  rules: {
    deptId: [{ required: true, message: '请选择所属酒店', trigger: 'change' }],
    typeName: [{ required: true, message: '房间类型不能为空', trigger: 'blur' }],
    typeCode: [{ required: true, message: '类型编号不能为空', trigger: 'blur' }],
    capacity: [{ required: true, message: '可住人数不能为空', trigger: 'blur' }]
  }
})

const { queryParams, form, rules } = toRefs(data)

function loadHotels() {
  allHotel().then(response => {
    hotelOptions.value = response.data || []
  })
}

/** 查询房间类型列表 */
function getList() {
  loading.value = true
  listRoomType(queryParams.value).then(response => {
    roomTypeList.value = response.rows
    total.value = response.total
    loading.value = false
  })
}

function cancel() {
  open.value = false
  reset()
}

function reset() {
  form.value = {
    roomTypeId: undefined,
    deptId: undefined,
    typeName: undefined,
    typeCode: undefined,
    shortName: undefined,
    image: undefined,
    capacity: 1,
    area: undefined,
    floors: undefined,
    remark: undefined
  }
  proxy.resetForm('formRef')
}

function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

function resetQuery() {
  proxy.resetForm('queryRef')
  handleQuery()
}

function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.roomTypeId)
  single.value = selection.length !== 1
  multiple.value = !selection.length
}

function handleAdd() {
  reset()
  loadHotels()
  open.value = true
  title.value = '添加房间类型'
}

function handleUpdate(row) {
  reset()
  loadHotels()
  const roomTypeId = row.roomTypeId || ids.value
  getRoomType(roomTypeId).then(response => {
    form.value = response.data
    open.value = true
    title.value = '修改房间类型'
  })
}

function submitForm() {
  proxy.$refs['formRef'].validate(valid => {
    if (valid) {
      if (form.value.roomTypeId != null) {
        updateRoomType(form.value).then(response => {
          proxy.$modal.msgSuccess('修改成功')
          open.value = false
          getList()
        })
      } else {
        addRoomType(form.value).then(response => {
          proxy.$modal.msgSuccess('新增成功')
          open.value = false
          getList()
        })
      }
    }
  })
}

function handleDelete(row) {
  const roomTypeIds = row.roomTypeId || ids.value
  proxy.$modal.confirm('是否确认删除房间类型编号为"' + roomTypeIds + '"的数据项？').then(function () {
    return delRoomType(roomTypeIds)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess('删除成功')
  }).catch(() => {})
}

loadHotels()
getList()
</script>
