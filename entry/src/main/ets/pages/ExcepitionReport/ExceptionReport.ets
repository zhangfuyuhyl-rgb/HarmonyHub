
import { WustCard, WustCardItem, WustDataTimePicker, WustLoadClass, WustNavBar, WustUpload } from '../../components'
import { ExceptionParamsType, ExceptionParamsTypeModel } from '../../models'
@Entry
@Component
struct ExceptionReport {
  @State exceptionImagesList: WustLoadClass = new WustLoadClass()
  @State
  exceptionForm:ExceptionParamsTypeModel =new ExceptionParamsTypeModel({} as ExceptionParamsType)
  dataTimePicker:CustomDialogController=new CustomDialogController({
    builder:WustDataTimePicker({onFinish:(value:string)=>{
        this.exceptionForm.exceptionTime=value
    }}),
    autoCancel:false,
    customStyle:true,
    alignment:DialogAlignment.Bottom
  })
  build() {
    Column() {
      WustNavBar({ title: '上报异常' })
      WustCard() {
        WustCardItem({ leftTitle: '异常时间', rightTitle: this.exceptionForm.exceptionTime||'请选择' ,
          onRightClick:()=>{
            this.dataTimePicker.open()
          }
        })
        WustCardItem({ leftTitle: '上报位置', rightTitle: '请选择' })
        WustCardItem({ leftTitle: '异常类型', rightTitle: '请选择' })
        WustCardItem({ leftTitle: '异常描述', rightTitle: '', showRightIcon: false, showBottomBorder: false })
        TextArea({
          placeholder: '请输入异常描述'
        }).height(130).borderRadius(8).placeholderColor($r('app.color.text_secondary')).fontSize(14)
        Text(`0/50`)
          .margin({
            top: -30
          })
          .textAlign(TextAlign.End)
          .width('100%')
          .padding({ right: 15 })
          .fontColor($r('app.color.text_secondary'))
        Row().height(20)

      }
      WustCard() {
        WustUpload({ title: '上传图片(最多6张)',  upClass: this.exceptionImagesList, canUpload: true  })
        Row().height(20)
      }
      Row() {
        Button("提交").height(50).width(207).backgroundColor($r('app.color.primary_disabled'))
      }.position({
        y: '100%'
      }).height(70).translate({
        y: -70
      }).width('100%').justifyContent(FlexAlign.Center).backgroundColor($r('app.color.white'))
    }
    .height('100%').backgroundColor($r('app.color.background_page'))
  }
}