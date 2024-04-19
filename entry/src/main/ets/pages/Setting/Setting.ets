import router from '@ohos.router'
import { WustCard, WustCardItem, WustNavBar, WustConfirm } from '../../components'
import { USER_SETTING } from '../../constants/setting_key'
import { TOKEN_KEY } from '../../constants/token_key'
import { UserSettingClass } from '../../utils/setting'

@Entry
@Component
struct Setting {
  confirm: CustomDialogController = new CustomDialogController({
    builder: WustConfirm({
      message: '确定退出登录吗',
      buttonList: [{
        text: "取消",
      }, {
        text: "确定",
        fontColor: $r('app.color.text_primary'),
        action: () => {
          //传入退出登录的函数
          this.logout()
        }
      }]
    }), //结构 CustomBuilder结构可以传组件结构
    customStyle: true, //自由设置样式-builder样式才不会收到影响
    alignment: DialogAlignment.Center,
    autoCancel: false
  })

  logout() {
    AppStorage.Set<string>(TOKEN_KEY, "")
    new UserSettingClass(getContext(this)).setUserToken("")
    router.replaceUrl({
      url: "pages/Login/Login"
    })
  }

  build() {
    Column() {
      WustNavBar({ title: '系统设置' })
      WustCard() {
        WustCardItem({ leftTitle: '更换手机', rightTitle: '', onRightClick: () => {
          router.pushUrl({ url: "pages/Setting/BindMobile" })
        } })
        WustCardItem({ leftTitle: '修改密码', rightTitle: '', onRightClick: () => {
          router.pushUrl({ url: "pages/Setting/ChangePassword" })
        } })
        WustCardItem({ leftTitle: '消息通知设置', rightTitle: '', onRightClick: () => {
          router.pushUrl({ url: "pages/Setting/MessageSend" })
        } })
        WustCardItem({ leftTitle: '消息缓存', rightTitle: '', showBottomBorder: false })
      }

      Row() {
        Button("退出", { type: ButtonType.Normal })
          .backgroundColor($r("app.color.white"))
          .fontColor($r("app.color.text_primary"))
          .height(60)
          .width("100%")
          .borderRadius(8)
          .onClick(() => {
            this.confirm.open()
          })
      }
      .width('100%')
      .padding({
        left: 15,
        right: 15
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r("app.color.background_page"))
  }
}