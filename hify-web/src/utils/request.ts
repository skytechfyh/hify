import axios from 'axios'
import { ElMessage } from 'element-plus'
import type { Result } from '@/types/common'

const instance = axios.create({
  baseURL: '/api',
  timeout: 60000
})

instance.interceptors.response.use(
  (response) => {
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    const result: Result<any> = response.data
    if (result.code !== 200) {
      ElMessage.error(result.message || '请求失败')
      return Promise.reject(new Error(result.message))
    }
    return result.data
  },
  (error) => {
    ElMessage.error(error.message || '网络错误')
    return Promise.reject(error)
  }
)

export function get<T>(url: string, params?: object): Promise<T> {
  return instance.get(url, { params }) as unknown as Promise<T>
}

export function post<T>(url: string, data?: object): Promise<T> {
  return instance.post(url, data) as unknown as Promise<T>
}

export function put<T>(url: string, data?: object): Promise<T> {
  return instance.put(url, data) as unknown as Promise<T>
}

export function del<T>(url: string): Promise<T> {
  return instance.delete(url) as unknown as Promise<T>
}
