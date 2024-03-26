import promptAction from '@ohos.promptAction'
import router from '@ohos.router'
import { WustCard, WustCardItem, WustNavBar,WustCheckBox ,WustDataTimePicker} from '../../components'
import { CommonRouterParams } from '../../models/router'
import { TaskDetailInfo, TaskDetailInfoModel, CarRecordTypeModel, CarRecordType } from '../../models'
import {getTaskDetail,carRecord} from '../../api'
@Entry
@Component
struct CarRecord {
  @State
  carRecord:CarRecordTypeModel=new CarRecordTypeModel({} as CarRecordType )
  @State
  taskDetailData:TaskDetailInfoModel = new TaskDetailInfoModel({} as TaskDetailInfo)
  dataTimePicker:CustomDialogController = new CustomDialogController({
    autoCancel:false,
    customStyle:true,
    alignment:DialogAlignment.Bottom,
    builder:WustDataTimePicker({
      onFinish:(value)=>{
        this.carRecord.endTime=value
      }
    })
  })
  aboutToAppear(){
    const params=router.getParams() as CommonRouterParams
    if(params&&params.id){
      this.getTaskDetail(params.id)
    }
  }
  async getTaskDetail(id:string){
    this.taskDetailData= await getTaskDetail(id)
  }
  async btnCarRecord(){
    if(!this.carRecord.endTime){
      promptAction.showToast({message:"请选择回车时间"})
      return
    }
    //这里的回车登记的参数有个非常容易犯错误的点
    //回车登记数据中的id 来自任务详情中的任务运输id并非任务id
    this.carRecord.id=this.taskDetailData.transportTaskId
    this.carRecord.startTime=this.taskDetailData.actualDepartureTime

    //提交回车登记
    await carRecord(this.carRecord)
    promptAction.showToast({message:"回车登记成功"})

    //此时这一次的运输任务已经结束
    router.clear()//清空前面跳过的栈
    router.pushUrl({
      url:'pages/Index/Index'
    })
  }
  build() {
    Column(){
      WustNavBar({title:"回车登记"})
      WustCard(){
        WustCardItem({leftTitle:'出车时间',rightTitle:this.taskDetailData.actualDepartureTime,showRightIcon:false})
        WustCardItem({leftTitle:'回车时间',rightTitle:this.carRecord.endTime||'请选择',showBottomBorder:false,
          onRightClick:()=>{
            this.dataTimePicker.open()
          }
        })
      }
      //三个的组件
      WustCheckBox({title:'车辆违章',value:this.carRecord.isBreakRules,
        checkChange:(value)=>{
          this.carRecord.isBreakRules=value
      }})
      WustCheckBox({title:'车辆故障',value:this.carRecord.isFault,
        checkChange:(value)=>{
          this.carRecord.isFault=value
        }
      })
      WustCheckBox({title:'车辆事故',value:this.carRecord.isAccident,
        checkChange:(value)=>{
          this.carRecord.isAccident=value
        }
      })
      Row(){
        Button("交车")
          .height(50)
          .backgroundColor($r('app.color.primary'))
          .width(207)
          .onClick(()=>{
            this.btnCarRecord()
          })
      }
      .justifyContent(FlexAlign.Center)
      .backgroundColor($r('app.color.white'))
      .height(70)
      .width('100%')
      .position({//重定位坐标系
        y:'100%'
      })
      .translate({//再把坐标系往上移动70个vp
        y:-70
      })
    }
    .backgroundColor($r('app.color.background_page'))
    .height('100%')
  }
}
