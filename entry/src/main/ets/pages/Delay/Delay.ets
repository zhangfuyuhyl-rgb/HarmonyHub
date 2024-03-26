import router from '@ohos.router'
import { WustCard, WustCardItem, WustNavBar,WustDataTimePicker } from '../../components'
import { CommonRouterParams, DelayParamsType, DelayParamsTypeModel } from '../../models'
import {delay} from '../../api'
import promptAction from '@ohos.promptAction'
@Entry
@Component
struct Delay {
  @State
  oldTime:string=""
  @State
  delayForm:DelayParamsTypeModel=new DelayParamsTypeModel({} as DelayParamsType)

  maxSizeNumber:number=50

  dataTimePicker:CustomDialogController=new CustomDialogController({
    builder:WustDataTimePicker({onFinish:(value:string)=>{
      this.delayForm.delayTime=value
    }}),
    autoCancel:false,
    customStyle:true,
    alignment:DialogAlignment.Bottom
  })
  aboutToAppear(){
   const params=router.getParams() as CommonRouterParams
    if(params && params.oldTime){
      this.oldTime=params.oldTime
      this.delayForm.id=params.id
    }
  }
  getBtnEnable(){
    return !!(this.delayForm.id&&this.delayForm.delayTime&&this.delayForm.delayReason)
  }
  async btnDelay(){
      await delay(this.delayForm)
      promptAction.showToast({
        message:'延迟提货成功',
        duration:3000
      })
    router.back()
  }
  build() {
    Column(){
      WustNavBar({title:"延迟收货"})
      WustCard(){
        WustCardItem({leftTitle:"原定时间",rightTitle:this.oldTime,showRightIcon:false})
        WustCardItem({leftTitle:"延迟时间",rightTitle:this.delayForm.delayTime||"不超过两个小时",
          onRightClick:()=>{
            this.dataTimePicker.open()
        }})
        TextArea({placeholder:'请输入延迟提货原因',text:this.delayForm.delayReason})
          .height(130)
          .borderRadius(8)
          .backgroundColor($r('app.color.background_page'))
          .margin({
            top:20
          })
          .onChange((value)=>{
            if(value.length<=this.maxSizeNumber){
              //控制长度
              this.delayForm.delayReason=value
            }
          })
        Text(`${this.delayForm.delayReason?.length||0}/${this.maxSizeNumber}`)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.End)
          .width('100%')
          .margin({
            top:-30
          })
          .padding({
            right:15
          })
        Row(){
          Button("提交").width(207)
            .height(50)
            .enabled(this.getBtnEnable())
            .backgroundColor(this.delayForm?$r('app.color.primary'):$r('app.color.primary_disabled'))
            .onClick(()=>{
              this.btnDelay()
            })
        }
        .padding({
          top:20,
          bottom:20
        })
      }
    }
    .height('100%')
    .backgroundColor($r('app.color.background_page'))
  }
}