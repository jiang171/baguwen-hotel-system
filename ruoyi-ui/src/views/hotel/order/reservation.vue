<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="88px">
      <el-form-item label="订单号" prop="orderNo">
        <el-input v-model="queryParams.orderNo" placeholder="请输入订单号" clearable style="width: 220px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="预约人" prop="guestName">
        <el-input v-model="queryParams.guestName" placeholder="请输入预约人" clearable style="width: 180px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="联系电话" prop="phone">
        <el-input v-model="queryParams.phone" placeholder="请输入联系电话" clearable style="width: 180px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="订单状态" prop="orderStatus">
        <el-select v-model="queryParams.orderStatus" placeholder="订单状态" clearable style="width: 130px">
          <el-option label="待确认" value="0" />
          <el-option label="已预订" value="1" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['hotel:order:add']">新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="success" plain icon="Edit" :disabled="single" @click="handleUpdate" v-hasPermi="['hotel:order:edit']">修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete" v-hasPermi="['hotel:order:remove']">删除</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="orderList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="50" align="center" />
      <el-table-column label="订单号" align="center" prop="orderNo" width="170" />
      <el-table-column label="所属酒店" align="center" prop="hotelName" :show-overflow-tooltip="true" min-width="180" />
      <el-table-column label="房间号" align="center" prop="roomNo" width="80" />
      <el-table-column label="房间类型" align="center" prop="typeName" width="110" />
      <el-table-column label="床型" align="center" prop="bedType" :show-overflow-tooltip="true" min-width="130" />
      <el-table-column label="预约人" align="center" prop="guestName" width="90" />
      <el-table-column label="联系电话" align="center" prop="phone" width="120" />
      <el-table-column label="早餐" align="center" prop="breakfastCount" width="60" />
      <el-table-column label="预约入住时间" align="center" prop="checkInTime" width="150" />
      <el-table-column label="退房时间" align="center" prop="checkOutTime" width="150" />
      <el-table-column label="押金" align="center" prop="deposit" width="80" />
      <el-table-column label="订单状态" align="center" width="90">
        <template #default="scope">
          <el-tag :type="scope.row.orderStatus === '0' ? 'warning' : 'success'">{{ orderStatusText(scope.row.orderStatus) }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="来源" align="center" width="80">
        <template #default="scope">{{ sourceText(scope.row.source) }}</template>
      </el-table-column>
      <el-table-column label="操作" align="center" width="220" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-button v-if="scope.row.orderStatus === '0'" link type="primary" icon="CircleCheck" @click="handleConfirm(scope.row)" v-hasPermi="['hotel:order:confirm']">确认</el-button>
          <el-button v-if="scope.row.orderStatus === '0' || scope.row.orderStatus === '1'" link type="warning" icon="CircleClose" @click="handleCancel(scope.row)" v-hasPermi="['hotel:order:cancel']">取消</el-button>
          <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['hotel:order:edit']">修改</el-button>
          <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['hotel:order:remove']">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

    <el-dialog :title="title" v-model="open" width="720px" append-to-body>
      <el-form ref="formRef" :model="form" :rules="rules" label-width="110px">
        <el-row>
          <el-col :span="12">
            <el-form-item label="所属酒店" prop="deptId">
              <el-select v-model="form.deptId" placeholder="请选择所属酒店" filterable style="width: 100%" @change="onHotelChange">
                <el-option v-for="h in hotelOptions" :key="h.deptId" :label="h.hotelName" :value="h.deptId" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="房间" prop="roomId">
              <el-select v-model="form.roomId" placeholder="请选择空闲房间" filterable style="width: 100%">
                <el-option v-for="r in roomOptions" :key="r.roomId" :label="r.roomNo + '（' + r.typeName + '）'" :value="r.roomId" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="预约人" prop="guestName">
              <el-input v-model="form.guestName" placeholder="请输入预约人姓名" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="联系电话" prop="phone">
              <el-input v-model="form.phone" placeholder="请输入联系电话" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="身份证号" prop="idCard">
              <el-input v-model="form.idCard" placeholder="请输入身份证号" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="早餐份数" prop="breakfastCount">
              <el-input-number v-model="form.breakfastCount" :min="0" :max="10" controls-position="right" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="预约入住时间" prop="checkInTime">
              <el-date-picker v-model="form.checkInTime" type="datetime" value-format="YYYY-MM-DD HH:mm:ss" placeholder="选择入住时间" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="退房时间" prop="checkOutTime">
              <el-date-picker v-model="form.checkOutTime" type="datetime" value-format="YYYY-MM-DD HH:mm:ss" placeholder="选择退房时间" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="押金(元)" prop="deposit">
              <el-input-number v-model="form.deposit" :min="0" :precision="2" controls-position="right" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="订单来源" prop="source">
              <el-select v-model="form.source" style="width: 100%">
                <el-option label="后台" value="1" />
                <el-option label="官网" value="2" />
                <el-option label="小程序" value="3" />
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

<script setup name="Reservation">
import { listOrder, getOrder, addOrder, updateOrder, delOrder, confirmOrder, cancelOrder } from '@/api/hotel/order'
import { allHotel } from '@/api/hotel/hotel'
import { listAvailableRoom } from '@/api/hotel/room'

const { proxy } = getCurrentInstance()
const orderList = ref([])
const hotelOptions = ref([])
const roomOptions = ref([])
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
  queryParams: { pageNum: 1, pageSize: 10, orderNo: undefined, guestName: undefined, phone: undefined, orderStatus: undefined, statuses: '0,1' },
  rules: {
    deptId: [{ required: true, message: '请选择所属酒店', trigger: 'change' }],
    roomId: [{ required: true, message: '请选择房间', trigger: 'change' }],
    guestName: [{ required: true, message: '预约人不能为空', trigger: 'blur' }],
    phone: [{ required: true, message: '联系电话不能为空', trigger: 'blur' }],
    checkInTime: [{ required: true, message: '请选择入住时间', trigger: 'change' }],
    checkOutTime: [{ required: true, message: '请选择退房时间', trigger: 'change' }]
  }
})

const { queryParams, form, rules } = toRefs(data)

function orderStatusText(v) {
  return { '0': '待确认', '1': '已预订', '2': '已入住', '3': '已退房', '4': '已取消' }[v] || v
}
function sourceText(v) {
  return { '1': '后台', '2': '官网', '3': '小程序' }[v] || v
}

function loadHotels() {
  allHotel().then(response => { hotelOptions.value = response.data || [] })
}

function loadRooms(deptId) {
  if (!deptId) { roomOptions.value = []; return }
  listAvailableRoom({ deptId }).then(response => { roomOptions.value = response.data || [] })
}

function onHotelChange(deptId) {
  loadRooms(deptId)
}

function getList() {
  loading.value = true
  listOrder(queryParams.value).then(response => {
    orderList.value = response.rows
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
    orderId: undefined,
    deptId: undefined,
    roomId: undefined,
    orderStatus: '0',
    guestName: undefined,
    phone: undefined,
    idCard: undefined,
    breakfastCount: 0,
    checkInTime: undefined,
    checkOutTime: undefined,
    deposit: 0,
    source: '1',
    remark: undefined
  }
  roomOptions.value = []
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
  ids.value = selection.map(item => item.orderId)
  single.value = selection.length !== 1
  multiple.value = !selection.length
}

function handleAdd() {
  reset()
  loadHotels()
  open.value = true
  title.value = '新增预约'
}

function handleUpdate(row) {
  reset()
  loadHotels()
  const orderId = row.orderId || ids.value
  getOrder(orderId).then(response => {
    form.value = response.data
    loadRooms(form.value.deptId)
    open.value = true
    title.value = '修改预约'
  })
}

function submitForm() {
  proxy.$refs['formRef'].validate(valid => {
    if (valid) {
      if (form.value.orderId != null) {
        updateOrder(form.value).then(response => {
          proxy.$modal.msgSuccess('修改成功')
          open.value = false
          getList()
        })
      } else {
        form.value.orderStatus = '0'
        addOrder(form.value).then(response => {
          proxy.$modal.msgSuccess('新增成功')
          open.value = false
          getList()
        })
      }
    }
  })
}

function handleConfirm(row) {
  proxy.$modal.confirm('是否确认预约订单【' + row.orderNo + '】？').then(function () {
    return confirmOrder(row.orderId)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess('确认成功')
  }).catch(() => {})
}

function handleCancel(row) {
  proxy.$modal.confirm('是否取消预约订单【' + row.orderNo + '】？').then(function () {
    return cancelOrder(row.orderId)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess('取消成功')
  }).catch(() => {})
}

function handleDelete(row) {
  const orderIds = row.orderId || ids.value
  proxy.$modal.confirm('是否确认删除订单编号为"' + orderIds + '"的数据项？').then(function () {
    return delOrder(orderIds)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess('删除成功')
  }).catch(() => {})
}

getList()
</script>
