
import {TaskListItemModel, TaskListParams, TaskListParamsModel,TaskTypeEnum} from '../../../models'
import { getTaskList } from '../../../api'
@Component
struct TaskList{
  @State
  queryParams:TaskListParamsModel= new TaskListParamsModel({
    page:1,
    pageSize:5,
    status:TaskTypeEnum.Waiting
  } as TaskListParams)

  @State
  taskListData:TaskListItemModel[]=[]
  aboutToAppear(){
    this.getTaskList()
  }
  async getTaskList(){
    const result=await getTaskList(this.queryParams)
    this.taskListData=result.items
  }
  build(){
    Text(JSON.stringify(this.taskListData))
  }
}

export default TaskList