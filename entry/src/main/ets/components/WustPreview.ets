@CustomDialog
@Component
struct WustPreview {
  controller:CustomDialogController
  //接收传入的图片列表
  urls:string []=[]
  selectIndex:number=-1
  build() {
    Column(){
      Row(){
        Swiper(){
          //N个图片
          ForEach(this.urls,(url:string)=>{
              Image(url)
                .width("100%")
                .objectFit(ImageFit.Cover)//让图片覆盖当前内容
          })
        }
        .index(this.selectIndex)//设置显示第几个
        .loop(false)
      }
      .height("100%")
      .onClick(()=>{
        this.controller.close()
      })
    }.height("100%")
    .position({
      y:0//图片顶着左上角放
    })
    .backgroundColor($r('app.color.black'))
    .zIndex(20)//为了让预览器在所有内容的最上方，这里设置z轴坐标

  }
}
export {WustPreview}