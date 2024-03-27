import { WustCard, WustCardItem, WustNavBar } from '../../components'

@Entry
@Component
struct SelectLocation {
  build() {
    Column() {
      WustNavBar({ title: '当前位置' })
      //  地图区域
      Text("地图")
      Column() {
        WustCard() {
          WustCardItem({ leftTitle: '回龙观街道', rightTitle: '100m以内' })
          WustCardItem({ leftTitle: '金燕龙科研楼', rightTitle: '100m以内' })
          WustCardItem({ leftTitle: '春野画室', rightTitle: '100m以内' })
          WustCardItem({ leftTitle: '光滑时代(金艳龙科研楼店)', rightTitle: '100m以内' })
        }
      }.position({
        y: '100%'
      }).translate({
        y: -260
      })

    }
    .height('100%').backgroundColor($r('app.color.background_page'))
  }
}