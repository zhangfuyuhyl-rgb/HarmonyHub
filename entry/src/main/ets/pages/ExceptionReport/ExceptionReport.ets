
import router from '@ohos.router'
import { WustCard, WustCardItem, WustDataTimePicker, WustLoadClass, WustNavBar, WustSelectCard, WustUpload } from '../../components'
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
  @State
  exceptErrorList: string[] = ["发动机启动困难", "不着车、漏油", "照明失灵", "有异常响动", "排烟异常、温度异常", "其他问题"]

  //类型弹层
  typeDialog:CustomDialogController=new CustomDialogController({
    autoCancel:false,
    customStyle:true,
    alignment:DialogAlignment.Bottom,
    builder:WustSelectCard({
      confirm:()=>{
        this.exceptionForm.exceptionType=this.exceptErrorList[this.selectIndex]
      }
      ,
      cardContent:()=>{
        //调用一个builder修饰的函数
        this.getCardContent()
      }
    })
  })
  @State
  selectIndex:number=0
  // 单个的渲染选项,传入的是class说明这是一个引用传值，数据变化会触发视图渲染
  @Builder
  getSingleItem(item:ExceptionItemClass) {
    Row() {
      Text(item.name).fontSize(14).fontWeight(400).fontColor($r('app.color.text_primary'))
      Row() {
        Image(this.selectIndex===item.index?$r("app.media.ic_check_true"):$r("app.media.ic_check_false")).width(32).height(32)
      }
      .onClick(()=>{
        this.selectIndex=item.index
      })
    }
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
    .border({
      width: {
        bottom: 1
      },
      color: $r('app.color.background_divider')
    })
    .width('100%')
    .height(60)
  }


  @Builder
  getCardContent(){
      ForEach(this.exceptErrorList,(item:string,index:number)=>{
        this.getSingleItem({name:item,index} as ExceptionItemClass)
      })
  }
  build() {
    Column() {
      WustNavBar({ title: '上报异常' })
      WustCard() {
        WustCardItem({ leftTitle: '异常时间', rightTitle: this.exceptionForm.exceptionTime||'请选择' ,
          onRightClick:()=>{
            this.dataTimePicker.open()
          }
        })
        WustCardItem({ leftTitle: '上报位置', rightTitle: '请选择',
          onRightClick:()=>{
            router.pushUrl({
              url:"pages/SelectLocation/SelectLocation"
            })
          }
        })
        WustCardItem({ leftTitle: '异常类型', rightTitle:this.exceptionForm.exceptionType|| '请选择' ,
          onRightClick:()=>{
            this.typeDialog.open()
          }
        })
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

class ExceptionItemClass{
  name:string=""
  index:number=0
}