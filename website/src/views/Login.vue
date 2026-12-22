<template>
  <div>
    <div class="page-hero">
      <div class="container">
        <div class="crumb"><router-link to="/">首页</router-link> <span>/</span> <em>登录 / 注册</em></div>
        <h2>会员登录</h2>
        <p>登录后可在线预约，享受更快捷的预订体验</p>
      </div>
    </div>

    <div class="container login-wrap">
      <div class="login-card">
        <div class="tabs">
          <span class="tab" :class="{ active: mode === 'login' }" @click="mode = 'login'">登 录</span>
          <span class="tab" :class="{ active: mode === 'register' }" @click="mode = 'register'">注 册</span>
        </div>

        <el-form ref="formRef" :model="form" :rules="rules" label-position="top" size="large">
          <el-form-item label="手机号" prop="phone">
            <el-input v-model="form.phone" placeholder="请输入手机号" />
          </el-form-item>
          <el-form-item label="密码" prop="password">
            <el-input v-model="form.password" type="password" show-password placeholder="请输入密码" @keyup.enter="submit" />
          </el-form-item>
          <template v-if="mode === 'register'">
            <el-form-item label="姓名" prop="realName">
              <el-input v-model="form.realName" placeholder="请输入姓名" />
            </el-form-item>
            <el-form-item label="身份证号" prop="idCard">
              <el-input v-model="form.idCard" placeholder="请输入身份证号" />
            </el-form-item>
          </template>
          <el-button type="primary" size="large" class="submit-btn" :loading="submitting" @click="submit">
            {{ mode === 'login' ? '登 录' : '注册并登录' }}
          </el-button>
        </el-form>

        <div class="demo-tip">
          <p>演示账号：小敏 15975345612 / admin123</p>
          <p>张三 15978456123 / admin123</p>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { login, register } from '@/api/portal'
import { setCustomer } from '@/utils/auth'

const route = useRoute()
const router = useRouter()
const formRef = ref()
const mode = ref('login')
const submitting = ref(false)

const form = reactive({ phone: '', password: '', realName: '', idCard: '' })

const rules = {
  phone: [{ required: true, message: '请输入手机号', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }],
  realName: [{ required: true, message: '请输入姓名', trigger: 'blur' }],
  idCard: [{ required: true, message: '请输入身份证号', trigger: 'blur' }]
}

function afterAuth(customer) {
  setCustomer(customer)
  ElMessage.success('登录成功')
  const redirect = route.query.redirect
  router.push(redirect || '/')
}

function submit() {
  formRef.value.validate(valid => {
    if (!valid) return
    submitting.value = true
    if (mode.value === 'login') {
      login({ phone: form.phone, password: form.password }).then(res => {
        submitting.value = false
        afterAuth(res.data)
      }).catch(() => { submitting.value = false })
    } else {
      register({ phone: form.phone, password: form.password, realName: form.realName, idCard: form.idCard, sex: '2' }).then(() => {
        submitting.value = false
        ElMessage.success('注册成功')
        // 注册成功后自动登录
        login({ phone: form.phone, password: form.password }).then(res2 => {
          afterAuth(res2.data)
        })
      }).catch(() => { submitting.value = false })
    }
  })
}
</script>

<style scoped>
.crumb { font-size: 13px; opacity: .8; margin-bottom: 16px; }
.crumb a:hover { color: var(--gold-light); }
.crumb em { font-style: normal; color: var(--gold-light); }

.login-wrap { display: flex; justify-content: center; padding: 50px 20px 80px; }
.login-card {
  width: 460px; background: #fff; border-radius: 16px;
  box-shadow: var(--shadow-md); padding: 34px 38px 28px;
}
.tabs { display: flex; margin-bottom: 26px; border-bottom: 2px solid #eee; }
.tab { flex: 1; text-align: center; padding: 14px 0; font-size: 18px; color: #8a94a6; cursor: pointer; position: relative; }
.tab.active { color: #1d3a5f; font-weight: 700; }
.tab.active::after {
  content: ""; position: absolute; left: 50%; bottom: -2px; transform: translateX(-50%);
  width: 48px; height: 4px; border-radius: 3px; background: linear-gradient(90deg, #c8a45d, #e3c98b);
}
.submit-btn { width: 100%; margin-top: 6px; }
.demo-tip { margin-top: 22px; text-align: center; color: #8a94a6; font-size: 13px; line-height: 1.9; }
</style>
