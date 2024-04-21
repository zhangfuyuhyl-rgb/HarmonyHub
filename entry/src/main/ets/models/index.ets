export * from './advert'

export * from './user'

export * from './tab'

export * from './task'

export * from './router'

export * from './task_detail'

export * from './common'

export * from './pick_up'

export * from './deliver'

export * from './car_record'

export * from './delay'

export * from './excepition'

export * from './location'

export * from './message'

export * from './car'

export * from './base_datasource'
//统一的类型工具 用来处理所有的接口的返回类型
export class ResponsesData<T> {
  code: number = 0
  msg: string = ""
  //普通写法  data?:T  这样写是因为返回数据有可能有，有可能没有
  //进阶写法
  data: T | null = null
}

//之所以用类，是因为深层更新需要用到new，
//之所以通过接口再生成类，是因为直接用类需要一个一个的初始化变量，太麻烦了