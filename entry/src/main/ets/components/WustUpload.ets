import picker from '@ohos.file.picker'
@Preview
@Component
struct WustUpload {
  title:string=""
  maxNumber:number=3
  async selectImage(){
    const phonePicker=new picker.PhotoViewPicker();
    const result=await phonePicker.select({
      //特殊自定义类型一般都是在所引模块下的
      MIMEType:picker.PhotoViewMIMETypes.IMAGE_TYPE,
      maxSelectNumber:this.maxNumber
    })
    AlertDialog.show({
      message:JSON.stringify(result.photoUris)
    })
  }
  build() {
    Column(){
      Text(this.title)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({
          top:16,
          bottom:16
        })
      Row(){
        Image($r('app.media.ic_add_img'))
          .width(30)
          .height(30)
      }
      .width(95)
      .height(95)
      .backgroundColor($r('app.color.gray_1'))
      .borderRadius(4)
      .justifyContent(FlexAlign.Center)
      .onClick(()=>{
          this.selectImage()
      })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}

export {WustUpload}