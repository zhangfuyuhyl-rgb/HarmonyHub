import { WustCard, WustCardItem, WustNavBar, } from '../../components'
import router from '@ohos.router'
import { CommonRouterParams, ExceptionListModel, ExceptionList, ImageList } from '../../models'

@Entry
@Component
struct ExceptDetail {
  @State submitForm: ExceptionListModel = new ExceptionListModel({} as ExceptionList)

  aboutToAppear() {
    const params = router.getParams() as CommonRouterParams
    if (params && params.formData) {
      // 检查formData
      this.submitForm = params.formData
    }
  }

  @Builder
  getCardChildren() {
    WustCardItem({ leftTitle: '异常时间', rightTitle: this.submitForm.exceptionTime, showRightIcon: false, })
    WustCardItem({ leftTitle: '上报位置', rightTitle: this.submitForm.exceptionPlace, showRightIcon: false, })
    WustCardItem({ leftTitle: '异常类型', rightTitle: this.submitForm.exceptionType, showRightIcon: false })
    WustCardItem({ leftTitle: '异常描述', showBottomBorder: false, showRightIcon: false, rightTitle: '' })
    Row() {
      Text(this.submitForm.exceptionDescribe).fontSize(14).fontColor($r('app.color.text_primary'))
    }.padding(15).justifyContent(FlexAlign.Start).width('100%')
  }

  @Builder
  getUpload() {
    if (this.submitForm.exceptionImagesList?.length) {
      Text("异常图片").width('100%').padding(10)
      Flex({ wrap: FlexWrap.Wrap, direction: FlexDirection.Row }) {
        ForEach(this.submitForm.exceptionImagesList, (item: ImageList) => {
          Image(item.url)
            .width(95)
            .height(95)
            .borderRadius(4)
            .margin({ right: 15 })
        })
      }
      .width('100%').margin({ top: 16.5, bottom: 16.5 })
    }
  }

  build() {
    Column() {
      WustNavBar({ title: '异常详情' })
      WustCard() {
        this.getCardChildren()
      }

      WustCard() {
        this.getUpload()
      }
    }.height('100%').backgroundColor($r('app.color.background_page'))
  }
}

export default ExceptDetail