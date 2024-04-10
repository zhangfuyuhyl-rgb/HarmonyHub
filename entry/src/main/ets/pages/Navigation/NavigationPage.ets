import webview from '@ohos.web.webview'
import router from '@ohos.router'
import { WustNavBar } from '../../components'
import { WebSdkClass } from '../../utils'
import { CommonRouterParams } from '../../models'

@Entry
@Component
struct NavigationPage {
  aboutToAppear() {
    WebSdkClass.controller = new webview.WebviewController
  }

  aboutToDisappear() { //因为这里WebSdkClass.controller是单例的，也就是共享的，所以每个人用完都要重置一下，否则导航这里用了，定位那个页面又用不了了
    WebSdkClass.controller = null
  }

  build() {
    Column() {
      WustNavBar({ title: '导航' })
      Web({
        src: $rawfile("navigation.html"),
        controller: WebSdkClass.controller !
      }) //即使在初始化给了controller的值，但因为结构定义联合类型中有null，所以系统仍然有可能判断为空，这里加上非空断言,避过系统检查
        .layoutWeight(1)
        .width('100%')
        .onPageEnd(() => { //等到web页面渲染完毕就将值传入加载路径
          const params = router.getParams() as CommonRouterParams
          if (params && params.start && params.end) {
            WebSdkClass.controller!.runJavaScript(`beginDriving('${params.start}','${params.end}')`) //这里是字符串参数，要加单引号
          }
        })
    }
    .width('100%')
    .height('100%')
  }
}