import webview from '@ohos.web.webview'
import { WustCard, WustCardItem, WustNavBar } from '../../components'
import { WebSdkClass } from '../../utils'
import { AddressItem } from '../../models'
import router from '@ohos.router'

@Entry
@Component
struct SelectLocation {
  webSdk: WebSdkClass = new WebSdkClass()
  @State
  list: AddressItem[] = []

  async aboutToAppear() {
    WebSdkClass.controller = new webview.WebviewController()
    WebSdkClass.context = getContext(this)
    WebSdkClass.context.eventHub.on("search_list", (json: string) => {
      this.list = JSON.parse(json) as AddressItem[]
    })

  }

  async aboutToDisappear() {
    WebSdkClass.controller = null
    WebSdkClass.context = null
  }

  build() {
    Column() {
      WustNavBar({ title: '当前位置' })
      //  地图区域
      Web({ src: $rawfile("location.html"), controller: WebSdkClass.controller ! })
        .height('100%')
        .width('100%')
        .javaScriptProxy({
          object: this.webSdk,
          name: 'wust', //自定义sdk的名称
          methodList: ["toast", "alert", "getLocation", "receiveData"], //sdk内的方法名称
          controller: WebSdkClass.controller !
        })
      Column() {
        WustCard() {
          ForEach(this.list, (item: AddressItem) => {
            WustCardItem({ leftTitle: item.address, rightTitle: `${item.distance}米` })
              .onClick(() => {
                router.back({
                  url: 'pages/ExceptionReport/ExceptionReport',
                  params: { //可以理解为params是个字面量对象
                    address: item.address.substring(0, 8)
                  }
                })
              })
          })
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