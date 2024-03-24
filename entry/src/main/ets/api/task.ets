import {Request} from '../utils'
import {DeliverParamsTypeModel, PickUpParamsModel, TaskDetailInfoModel, TaskListDataModel,TaskListParamsModel} from '../models'

//类型传值时，既可以用interface，也可以用class
export const getTaskList= (params:TaskListParamsModel)=>{
  return Request.get<TaskListDataModel>("/tasks/list",params)
}

//获取任务详情的接口
export const getTaskDetail=(id:string)=>{
  return Request.get<TaskDetailInfoModel>(`/tasks/details/${id}`)
}

//提货
export const pickUp = (data: PickUpParamsModel) => {
  return Request.post<null>("/tasks/takeDelivery", data)
}
//交货
export const deliver =(data:DeliverParamsTypeModel)=>{
  return Request.post<null>("/tasks/deliver",data)
}
