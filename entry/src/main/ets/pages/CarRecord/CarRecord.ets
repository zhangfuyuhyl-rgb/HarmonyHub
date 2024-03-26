import promptAction from '@ohos.promptAction'
import { WustCard, WustCardItem, WustNavBar,WustCheckBox ,WustDataTimePicker} from '../../components'
@Entry
@Component
struct CarRecord {
  dataTimePicker:CustomDialogController = new CustomDialogController({
    autoCancel:false,
    customStyle:true,
    alignment:DialogAlignment.Bottom,
    builder:WustDataTimePicker({
      onFinish:(value)=>{
        promptAction.showToast({message:value})
      }
    })
  })
  build() {
    Column(){
      WustNavBar({title:"回车登记"})
      WustCard(){
        WustCardItem({leftTitle:'出车时间',rightTitle:'2022.05.04 13:00',showRightIcon:false})
        WustCardItem({leftTitle:'回车时间',rightTitle:'请选择',showBottomBorder:false,
          onRightClick:()=>{
            this.dataTimePicker.open()
          }
        })
      }
      //三个的组件
      WustCheckBox({title:'车辆违章',value:false})
      WustCheckBox({title:'车辆故障',value:false})
      WustCheckBox({title:'车辆事故',value:false})
      Row(){
        Button("交车")
          .height(50)
          .backgroundColor($r('app.color.primary'))
          .width(207)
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
