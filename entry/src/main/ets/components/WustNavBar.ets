import router from '@ohos.router'
@Preview
@Component
struct WustNavBar {
  //即使不带state，传入变量也是可以渲染的，只是只在第一次初始化的时候渲染
  title:string="系统设置"

  @State
  showBackIcon:boolean=true
  build() {
    Stack({alignContent:Alignment.TopStart}){
      Row(){
        Text(this.title)
          .fontColor($r("app.color.text_primary"))
          .fontSize(18)
          .fontWeight(600)
      }
      .height('100%')
      .width('100%')
      .justifyContent(FlexAlign.Center)
      //显示图标
      if(this.showBackIcon){
        Image($r('app.media.ic_btn_nav_back'))
          .width(44)
          .height(44)
          .fillColor($r("app.color.text_primary"))
          .onClick(()=>{
            router.back()
          })
      }
    }
    .height(50)
    .backgroundColor($r('app.color.white'))
  }
}

export {WustNavBar}