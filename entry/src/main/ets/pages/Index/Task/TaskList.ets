
import {TaskListItemModel, TaskListParams, TaskListParamsModel,TaskTypeEnum} from '../../../models'
import { getTaskList } from '../../../api'
import TaskItemCard  from './TaskItemCard'
import {WustLoading} from '../../../components'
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

  @Builder
  getBottomDisplay(){
    //根据条件取控制显示内容
    Row({space:10}){
      if(this.loading){
        //正在加载 已经加载完了
        Text(this.allPage<this.queryParams.page?'没有内容了':'正在加载中')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
      }
      if(this.allPage>=this.queryParams.page){
        //还没请求完，应该显示加载动画
        WustLoading({
          hWidth:20
        })
      }
    }
    .width('100%')
    .height(50)
    .justifyContent(FlexAlign.Center)
  }

  build(){
    //小知识：List里面只能包裹ListItem
    List(){
      ForEach(this.taskListData,(item:TaskListItemModel)=>{
        ListItem(){
          TaskItemCard({taskItemData:item})
        }
      })
      ListItem(){
        //显示底部内容
        this.getBottomDisplay()
      }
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
          this.loading=this.allPage<this.queryParams.page ?true:false //如果已经加载完最后一页，此时永久为true，永远处于加载状态
        }
      }
    })
  }
}

export default TaskList