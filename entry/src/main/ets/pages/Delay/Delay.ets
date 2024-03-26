import { WustCard, WustCardItem, WustNavBar } from '../../components'
@Entry
@Component
struct Delay {
  build() {
    Column(){
      WustNavBar({title:"延迟收货"})
      WustCard(){
        WustCardItem({leftTitle:"原定时间",rightTitle:"2022-10-22 14:25",showRightIcon:false})
        WustCardItem({leftTitle:"延迟时间",rightTitle:""})
        TextArea({placeholder:'请输入延迟提货原因'})
          .height(130)
          .borderRadius(8)
          .backgroundColor($r('app.color.background_page'))
          .margin({
            top:20
          })
        Text("0/50")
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
            .backgroundColor($r('app.color.primary_disabled'))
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