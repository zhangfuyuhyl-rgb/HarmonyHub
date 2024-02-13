
import {TaskListItemModel, TaskListParams, TaskListParamsModel,TaskTypeEnum} from '../../../models'
import { getTaskList } from '../../../api'
import TaskItemCard  from './TaskItemCard'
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
    //小知识：List里面只能包裹ListItem
    List(){
      ForEach(this.taskListData,(item:TaskListItemModel)=>{
        ListItem(){
          TaskItemCard({taskItemData:item})
        }
      })
    }
  }
}

export default TaskList