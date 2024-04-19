import { BASE_URL, TOKEN_KEY } from '../constants'
import http from '@ohos.net.http'
import { UserSettingClass } from './setting'
import promptAction from '@ohos.promptAction'
import router from '@ohos.router'
import { ResponsesData } from '../models'

//创建一个网络请求，永远是第一步
const httpRequest = http.createHttp()

interface EmptyInterface {}

//支持get post put delete
//Next版本不支持在箭头函数上传递泛型

async function requestHttp<T>(url: string = "", method: http.RequestMethod = http.RequestMethod.GET, data?: object): Promise<T> {
  let urlStr = BASE_URL + url //拼接地址
  //参数放哪里
  //GET时 自动拼入到url上
  if (method === http.RequestMethod.GET) {
    if (data && Object.keys(data).length) {
      urlStr += "?" + Object.keys(data).map(key => {
        if (data[key]) {
          return `${key}=${data[key]}`
        }
        return ""
      }).join("&") //各字段中间以&连接
    }
  }

  //设置请求对象
  let config: http.HttpRequestOptions = {
    method,
    readTimeout: 10000, //超时时间
    extraData: method === http.RequestMethod.GET ? "" : data || {
    } as EmptyInterface, //在请求消息数据时data为undefined,但后台无法识别这个undefined
    //请求头
    header: {
      'Content-Type': 'application/json',
      'Authorization': AppStorage.Get<string>(TOKEN_KEY) || ''
    }
  }

  //发请求
  try {
    const res = await httpRequest.request(urlStr, config)
    if (res.responseCode === 401) {
      //token超时
      AppStorage.Set<string>(TOKEN_KEY, "") //不可以使用Delete，因为它删不掉持久化数据
      new UserSettingClass(getContext()).setUserToken("") //删除首选项的token
      promptAction.showToast({
        message: 'token超时了'
      })
      //回登录
      router.replaceUrl({
        url: 'pages/Login/Login'
      })
      //返回错误 停止执行
      return Promise.reject(new Error("token超时了"))
    }
    else if (res.responseCode === 404) {
      promptAction.showToast({
        message: '请求地址不正确'
      })
      return Promise.reject(new Error("请求地址不正确"))
    } else {
      //res.result
      const result = JSON.parse(res.result as string) as ResponsesData<T>
      //code值只要不是200都是失败的
      if (result.code === 200) {
        return result.data as T
      } else {
        promptAction.showToast({
          message: "服务器异常"
        })
        return Promise.reject(new Error(result.msg))
      }
    }

  } catch (error) {
    promptAction.showToast({ message: error.message })
    return Promise.reject(error)
  }

  finally {
    httpRequest.destroy() //销毁请求，请求结束
  }
}

//导出静态方法，方便外部直接链式引用
export class Request {
  static get<T>(url: string, data?: object): Promise<T> {
    return requestHttp<T>(url, http.RequestMethod.GET, data)
  }

  static post<T>(url: string, data?: object): Promise<T> {
    return requestHttp<T>(url, http.RequestMethod.POST, data)
  }

  static put<T>(url: string, data?: object): Promise<T> {
    return requestHttp<T>(url, http.RequestMethod.PUT, data)
  }

  static delete<T>(url: string, data?: object): Promise<T> {
    return requestHttp<T>(url, http.RequestMethod.DELETE, data)
  }
}