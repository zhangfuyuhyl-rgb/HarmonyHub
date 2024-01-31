
import { LoginFormModel, UserInfoModel } from '../models/user'
import { Request } from '../utils/request'

//登录接口实现
export const login =(data:LoginFormModel)=>{
  return Request.post<string>("/login/account",data)
}

//获取用户信息的接口

export const getUserInfo =()=>{
  return Request.get<UserInfoModel>("/users")
}