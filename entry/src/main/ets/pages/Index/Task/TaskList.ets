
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
  allPage:number=1

  @State
  loading:boolean=false //是否在加载数据
  // aboutToAppear(){
  //   this.getTaskList()
  // }
  async getTaskList(){
    const result=await getTaskList(this.queryParams)
    //追加数据到数组后方
    this.taskListData=this.taskListData.concat(result.items)
    this.allPage=result.pages;//取到总页数
    this.queryParams.page++;//下一次请求的页码
  }
  build(){
    //小知识：List里面只能包裹ListItem
    List(){
      ForEach(this.taskListData,(item:TaskListItemModel)=>{
        ListItem(){
          TaskItemCard({taskItemData:item})
        }
      })
      ListItem()
    }
    .onReachEnd(async ()=>{
      //进行上拉的分页加载
      //30条数据，还没加载完的情况下可以继续加载，如果加载完了就不能再加了
      if(this.allPage>=this.queryParams.page){
        //此时可以发请求
        //加上一个锁，避免前一次还未加载完数据，后一次的上拉又开始请求数据
        if(!this.loading){
          this.loading=true
          await this.getTaskList()
          this.loading=false
        }
      }
    })
  }
}

export default TaskList