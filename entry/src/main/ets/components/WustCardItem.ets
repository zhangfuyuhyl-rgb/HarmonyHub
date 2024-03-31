@Preview
@Component
struct WustCardItem {
  onRightClick: () => void = () => {
  }
  //左右侧文本都是通过传参传进来的
  leftTitle: string = "车辆信息"
  @Prop //为什么左侧不加：因为只有右侧是可变的
  rightTitle: string

  //右侧是否显示图标这个是在初始化时就已经定好的，故不需要加上prop
  showRightIcon: boolean = true

  //控制是否显示下边框
  showBottomBorder: boolean = true

  build() {
    //Row组件默认垂直方向居中
    Row() {
      Text(this.leftTitle)
        .fontSize(14)
        .fontColor($r("app.color.text_primary"))
        .layoutWeight(1)
        .textOverflow({
          overflow: TextOverflow.Ellipsis
        })
        .maxLines(1)
      Row() {
        //右侧有可能是文本，也有可能是图片
        if (this.rightTitle) {
          Text(this.rightTitle)
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
        }


        if (this.showRightIcon) {
          Image($r("app.media.ic_btn_more"))
            .width(24)
            .height(24)
        }

      }.onClick(() => {
        this.onRightClick()
      })

    }
    .justifyContent(FlexAlign.SpaceBetween)
    .height(60)
    .width('100%')
    .border({
      color: $r('app.color.background_divider'),
      width: {
        bottom: this.showBottomBorder ? 1 : 0
      }
    })

  }
}

export { WustCardItem }