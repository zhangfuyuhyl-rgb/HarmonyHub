import { WUSTCard } from '../../components/WustCard'
import { WustCardItem } from '../../components/WustCardItem'
@Entry
@Component
struct Setting {

  build() {
    Column(){
      WUSTCard(){
        WustCardItem({leftTitle:'更换手机',rightTitle:''})
        WustCardItem({leftTitle:'修改密码',rightTitle:''})
        WustCardItem({leftTitle:'消息通知设置',rightTitle:''})
        WustCardItem({leftTitle:'消息缓存',rightTitle:'',showBottomBorder:false})
      }
      Row(){
        Button("退出",{type:ButtonType.Normal})
          .backgroundColor($r("app.color.white"))
          .fontColor($r("app.color.text_primary"))
          .height(60)
          .width("100%")
          .borderRadius(8)
      }
      .width('100%')
      .padding({
        left:15,
        right:15
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r("app.color.background_page"))
  }
}