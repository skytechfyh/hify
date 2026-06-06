import axios from 'axios'
import type { Result } from '@/types/common'
import { ElMessage } from 'element-plus'

const request = axios.create({
  timeout: 60000
})

request.interceptors.response.use(
  (response) => {
    const result: Result = response.data
    if (result.code !== 200) {
      ElMessage.error(result.message || '请求失败')
      return Promise.reject(new Error(result.message))
    }
    return response
  },
  (error) => {
    ElMessage.error(error.message || '网络错误')
    return Promise.reject(error)
  }
)

export default request
