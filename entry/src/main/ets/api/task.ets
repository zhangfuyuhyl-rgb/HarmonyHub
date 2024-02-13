import {Request} from '../utils'
import {TaskListDataModel,TaskListParamsModel} from '../models'

export const getTaskList= (params:TaskListParamsModel)=>{
  return Request.get<TaskListDataModel>("/tasks/list",params)
}