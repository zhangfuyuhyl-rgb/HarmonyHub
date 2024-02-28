import router from '@ohos.router'
import { getTaskDetail } from '../../api'
import { WustNavBar,WustToggleCard} from '../../components'
import { CommonRouterParams ,TaskDetailInfoModel,TaskDetailInfo} from '../../models'
@Entry
@Component
struct TaskDetail {
  scroll:Scroller=new Scroller() //属于外力控制

  @State
  taskDetailData:TaskDetailInfoModel =new TaskDetailInfoModel({} as TaskDetailInfo)

  aboutToAppear(){
    const params=router.getParams() as CommonRouterParams
    if(params && params.id){
      this.getTaskDetail(params.id)
    }
  }
  async getTaskDetail(id:string){
     this.taskDetailData = await getTaskDetail(id)
  }

  build() {
    Column(){
      WustNavBar({title:'任务详情'})
      Scroll(this.scroll){
        //Scroll里面只能有一个组件
        Column(){
          WustToggleCard({title:'基本信息'}){
            Text(JSON.stringify(this.taskDetailData))
          }
          WustToggleCard({title:'基本信息'}){
            Text(JSON.stringify(this.taskDetailData))
          }
          WustToggleCard({title:'基本信息'}){
            Text(JSON.stringify(this.taskDetailData))
          }
        }
      }
      .padding({
        bottom:120
      })
    }
    .backgroundColor($r('app.color.background_page'))
    .height('100%')
  }
}