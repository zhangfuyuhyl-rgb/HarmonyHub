
import { LoginFormModel } from '../models/user'
import { Request } from '../utils/request'

//登录接口实现
export const login =(data:LoginFormModel)=>{
  return Request.post<string>("/login/account",data)
}