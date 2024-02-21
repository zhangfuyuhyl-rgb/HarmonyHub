export * from './advert'
export * from './user'
export * from './tab'
export * from './task'
export * from './router'
//统一的类型工具 用来处理所有的接口的返回类型
export class ResponsesData<T>{
  code:number=0
  msg:string=""
  //普通写法  data?:T  这样写是因为返回数据有可能有，有可能没有
  //进阶写法
  data:T|null=null
}