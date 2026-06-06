import { ElMessageBox } from 'element-plus'

interface ConfirmOptions {
  title?: string
  type?: 'warning' | 'info' | 'success' | 'error'
  confirmText?: string
  cancelText?: string
}

export function useConfirm() {
  /**
   * 弹出确认框，返回 Promise。
   * 用户点「取消」时 Promise reject，调用方 catch 即可静默忽略。
   */
  const confirm = (message: string, options?: ConfirmOptions) =>
    ElMessageBox.confirm(message, options?.title ?? '确认操作', {
      confirmButtonText: options?.confirmText ?? '确定',
      cancelButtonText: options?.cancelText ?? '取消',
      type: options?.type ?? 'warning',
      draggable: true,
      buttonSize: 'default',
    })

  return { confirm }
}
