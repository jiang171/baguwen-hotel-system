<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="88px">
      <el-form-item label="所属酒店" prop="deptId">
        <el-select v-model="queryParams.deptId" placeholder="请选择所属酒店" clearable filterable style="width: 240px">
          <el-option v-for="h in hotelOptions" :key="h.deptId" :label="h.hotelName" :value="h.deptId" />
        </el-select>
      </el-form-item>
      <el-form-item label="房间类型" prop="roomTypeId">
        <el-select v-model="queryParams.roomTypeId" placeholder="请选择房间类型" clearable style="width: 160px">
          <el-option v-for="t in roomTypeOptions" :key="t.roomTypeId" :label="t.typeName" :value="t.roomTypeId" />
        </el-select>
      </el-form-item>
      <el-form-item label="房间状态" prop="roomStatus">
        <el-select v-model="queryParams.roomStatus" placeholder="房间状态" clearable style="width: 130px">
          <el-option v-for="dict in room_status" :key="dict.value" :label="dict.label" :value="dict.value" />
        </el-select>
      </el-form-item>
      <el-form-item label="清洁状态" prop="cleanStatus">
        <el-select v-model="queryParams.cleanStatus" placeholder="清洁状态" clearable style="width: 130px">
          <el-option v-for="dict in clean_status" :key="dict.value" :label="dict.label" :value="dict.value" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['hotel:room:add']">新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="success" plain icon="Edit" :disabled="single" @click="handleUpdate" v-hasPermi="['hotel:room:edit']">修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete" v-hasPermi="['hotel:room:remove']">删除</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="roomList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="50" align="center" />
      <el-table-column label="所属酒店" align="center" prop="hotelName" :show-overflow-tooltip="true" min-width="190" />
      <el-table-column label="房间号" align="center" prop="roomNo" width="90" />
      <el-table-column label="房间类型" align="center" prop="typeName" width="110" />
      <el-table-column label="床型" align="center" prop="bedType" :show-overflow-tooltip="true" min-width="150" />
      <el-table-column label="可住人数" align="center" prop="capacity" width="80">
        <template #default="scope">{{ scope.row.capacity }} 人</template>
      </el-table-column>
      <el-table-column label="房间面积" align="center" prop="area" width="80" />
      <el-table-column label="所属楼层" align="center" prop="floor" width="90" />
      <el-table-column label="是否入住" align="center" width="90">
        <template #default="scope">
          <el-tag :type="scope.row.roomStatus === '1' ? 'danger' : (scope.row.roomStatus === '2' ? 'warning' : 'success')">
            {{ roomStatusText(scope.row.roomStatus) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="清洁状态" align="center" width="90">
        <template #default="scope">
          <el-tag :type="scope.row.cleanStatus === '0' ? 'success' : (scope.row.cleanStatus === '2' ? 'warning' : 'info')">
            {{ cleanStatusText(scope.row.cleanStatus) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" width="150" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['hotel:room:edit']">修改</el-button>
          <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['hotel:room:remove']">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

    <el-dialog :title="title" v-model="open" width="640px" append-to-body>
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
        <el-row>
          <el-col :span="12">
            <el-form-item label="所属酒店" prop="deptId">
              <el-select v-model="form.deptId" placeholder="请选择所属酒店" filterable style="width: 100%" @change="loadRoomTypes">
                <el-option v-for="h in hotelOptions" :key="h.deptId" :label="h.hotelName" :value="h.deptId" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="房间号" prop="roomNo">
              <el-input v-model="form.roomNo" placeholder="如: 1001" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="房间类型" prop="roomTypeId">
              <el-select v-model="form.roomTypeId" placeholder="请选择房间类型" style="width: 100%">
                <el-option v-for="t in roomTypeOptions" :key="t.roomTypeId" :label="t.typeName" :value="t.roomTypeId" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="床型" prop="bedType">
              <el-input v-model="form.bedType" placeholder="如: 1.2m 单人床" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="可住人数" prop="capacity">
              <el-input-number v-model="form.capacity" :min="1" :max="20" controls-position="right" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="房间面积" prop="area">
              <el-input v-model="form.area" placeholder="如: 22㎡" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="所属楼层" prop="floor">
              <el-input v-model="form.floor" placeholder="如: 1-5 层" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="房间状态" prop="roomStatus">
              <el-select v-model="form.roomStatus" style="width: 100%">
                <el-option v-for="dict in room_status" :key="dict.value" :label="dict.label" :value="dict.value" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="清洁状态" prop="cleanStatus">
              <el-select v-model="form.cleanStatus" style="width: 100%">
                <el-option v-for="dict in clean_status" :key="dict.value" :label="dict.label" :value="dict.value" />
              </el-select>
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

<script setup name="Room">
import { listRoom, getRoom, addRoom, updateRoom, delRoom } from '@/api/hotel/room'
import { allHotel } from '@/api/hotel/hotel'
import { listRoomTypeByDept } from '@/api/hotel/roomType'

const { proxy } = getCurrentInstance()
const roomList = ref([])
const hotelOptions = ref([])
const roomTypeOptions = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const title = ref('')

const room_status = ref([
  { label: '空闲', value: '0' },
  { label: '已入住', value: '1' },
  { label: '已预订', value: '2' },
  { label: '维修', value: '3' }
])
const clean_status = ref([
  { label: '已清洁', value: '0' },
  { label: '待清洁', value: '1' },
  { label: '清洁中', value: '2' }
])

const data = reactive({
  form: {},
  queryParams: { pageNum: 1, pageSize: 10, deptId: undefined, roomTypeId: undefined, roomStatus: undefined, cleanStatus: undefined },
  rules: {
    deptId: [{ required: true, message: '请选择所属酒店', trigger: 'change' }],
    roomNo: [{ required: true, message: '房间号不能为空', trigger: 'blur' }],
    roomTypeId: [{ required: true, message: '请选择房间类型', trigger: 'change' }]
  }
})

const { queryParams, form, rules } = toRefs(data)

function roomStatusText(v) {
  const d = room_status.value.find(x => x.value === v)
  return d ? d.label : v
}
function cleanStatusText(v) {
  const d = clean_status.value.find(x => x.value === v)
  return d ? d.label : v
}

function loadHotels() {
  allHotel().then(response => {
    hotelOptions.value = response.data || []
  })
}

function loadRoomTypes(deptId) {
  if (!deptId) { roomTypeOptions.value = []; return }
  listRoomTypeByDept(deptId).then(response => {
    roomTypeOptions.value = response.data || []
  })
}

function getList() {
  loading.value = true
  listRoom(queryParams.value).then(response => {
    roomList.value = response.rows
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
    roomId: undefined,
    deptId: undefined,
    roomNo: undefined,
    roomTypeId: undefined,
    bedType: undefined,
    capacity: 1,
    area: undefined,
    floor: undefined,
    roomStatus: '0',
    cleanStatus: '0',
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
  ids.value = selection.map(item => item.roomId)
  single.value = selection.length !== 1
  multiple.value = !selection.length
}

function handleAdd() {
  reset()
  loadHotels()
  open.value = true
  title.value = '添加房间'
}

function handleUpdate(row) {
  reset()
  loadHotels()
  const roomId = row.roomId || ids.value
  getRoom(roomId).then(response => {
    form.value = response.data
    loadRoomTypes(form.value.deptId)
    open.value = true
    title.value = '修改房间'
  })
}

function submitForm() {
  proxy.$refs['formRef'].validate(valid => {
    if (valid) {
      if (form.value.roomId != null) {
        updateRoom(form.value).then(response => {
          proxy.$modal.msgSuccess('修改成功')
          open.value = false
          getList()
        })
      } else {
        addRoom(form.value).then(response => {
          proxy.$modal.msgSuccess('新增成功')
          open.value = false
          getList()
        })
      }
    }
  })
}

function handleDelete(row) {
  const roomIds = row.roomId || ids.value
  proxy.$modal.confirm('是否确认删除房间编号为"' + roomIds + '"的数据项？').then(function () {
    return delRoom(roomIds)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess('删除成功')
  }).catch(() => {})
}

loadHotels()
getList()
</script>
