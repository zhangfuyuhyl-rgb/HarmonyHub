//用于公共的路由传参，因为getparams的api返回的是object对象
import { ExceptionListModel } from '.'
//在next版本中的object对象是无法使用链式调用的
//所以这里统一路由传参的的变量类型
export class CommonRouterParams {
  id?: string = ""
  oldTime?: string = ""
  address?: string = ""
  addExcept?: boolean = false
  formData?: ExceptionListModel
  start?: string = ""
  end?: string = ""
}