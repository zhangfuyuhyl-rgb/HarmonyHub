import promptAction from '@ohos.promptAction'
import router from '@ohos.router'
import { getUserInfo, getUserTaskInfo } from '../../../api/user'
import { WustCardItem, WustCard } from '../../../components'
import {
  UserInfoModel,
  UserInfo,
  UserTaskInfoModel,
  UserTaskInfo,
  UserTaskInfoParamsModel,
  UserTaskInfoParams
} from '../../../models'

@Preview //组件加上这个修饰符就可以预览了
@Component
struct My {
  @State
  userInfo: UserInfoModel = new UserInfoModel({} as UserInfo)
  @State
  userTaskInfo: UserTaskInfoModel = new UserTaskInfoModel({} as UserTaskInfo)
  queryTaskParams: UserTaskInfoParamsModel = new UserTaskInfoParamsModel({
    year: new Date().getFullYear().toString(),
    month: (new Date().getMonth() + 1).toString() //小知识，直接获取的月份通常要比实际月份少一
  })

  aboutToAppear() {
    this.getUserInfo()
    this.getUserTaskInfo()
  }

  //获取用户个人信息
  async getUserInfo() {
    this.userInfo = await getUserInfo()
  }

  async getUserTaskInfo() {
    this.userTaskInfo = await getUserTaskInfo(this.queryTaskParams)
  }

  build() {
    Column() {
      // 基本信息
      Column() {
        Image(this.userInfo.avatar || $r("app.media.ic_avatar_driver"))
          .width(67)
          .height(67)
          .borderRadius(34.5)
          .backgroundColor($r('app.color.white'))
        Text(this.userInfo.name)
          .fontSize(18)
          .fontWeight(600)
          .lineHeight(25)
          .margin({
            top: 9,
            bottom: 9
          })
          .fontColor($r('app.color.white'))
        Text(`司机编号: ${this.userInfo.number}`)
          .fontSize(14)
          .fontWeight(400)
          .lineHeight(20)
          .fontColor($r('app.color.white'))
        Text(`手机号: ${this.userInfo.phone}`)
          .fontSize(14)
          .fontWeight(400)
          .lineHeight(20)
          .margin({
            top: 10
          })
          .fontColor($r('app.color.white'))
      }
      .backgroundImage($r("app.media.bg_page_my"))
      .backgroundImageSize(ImageSize.Cover)
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .height(292)
      .margin({
        top: -2
      })

      // 本月任务
      Column() {
        Text("- 本月任务 -").fontSize(14).fontColor($r('app.color.text_secondary')).lineHeight(20)
        Row() {
          Column() {
            //因为创建对象时偷懒了，创建的是空对象，都是undefined所以无法确定taskAmounts的具体情况，只能用？.   否者会报错
            Text(this.userTaskInfo.taskAmounts?.toString())
              .fontSize(18)
              .fontColor($r('app.color.text_primary'))
              .lineHeight(25)
              .margin({
                bottom: 17
              })
            Text("任务总量").fontSize(12).fontColor($r('app.color.text_primary')).lineHeight(17)
          }.justifyContent(FlexAlign.SpaceAround).layoutWeight(1)

          Column() {
            Text(this.userTaskInfo.completedAmounts?.toString())
              .fontSize(18)
              .fontColor($r('app.color.text_primary'))
              .lineHeight(25)
              .margin({ bottom: 17 })
            Text("完成任务量").fontSize(12).fontColor($r('app.color.text_primary')).lineHeight(17)
          }.justifyContent(FlexAlign.SpaceAround).layoutWeight(1)

          Column() {
            Text(this.userTaskInfo.transportMileage?.toString())
              .fontSize(18)
              .fontColor($r('app.color.text_primary'))
              .lineHeight(25)
              .margin({ bottom: 17 })
            Text("运输里程(km)").fontSize(12).fontColor($r('app.color.text_primary')).lineHeight(17)
          }.justifyContent(FlexAlign.SpaceAround).layoutWeight(1)
        }.justifyContent(FlexAlign.SpaceBetween).width('100%').layoutWeight(1)
      }
      .backgroundColor($r('app.color.white'))
      .borderRadius(8)
      .margin({ left: 14.5, right: 14.5, top: -55, bottom: 15 })
      .height(134)
      .padding({ top: 13.5, bottom: 13.5 })
      .justifyContent(FlexAlign.SpaceBetween)

      WustCard() {
        WustCardItem({ leftTitle: '车辆信息', rightTitle: "", onRightClick: () => {
          router.pushUrl({
            url: "pages/Car/Car"
          })
        } })
        WustCardItem({ leftTitle: '任务数据', rightTitle: "", onRightClick: () => {
          router.pushUrl({
            url: "pages/UserTask/UserTask"
          })
        } })
        WustCardItem({ leftTitle: '任务设置', rightTitle: "", showBottomBorder: false
        , onRightClick: () => {
            //promptAction.showToast({message:'还不错'})
            router.pushUrl({
              url: "pages/Setting/Setting"
            })
          } })
      }

    }.width('100%').height('100%').backgroundColor($r('app.color.background_page')).borderRadius(8)
  }
}

export default My

//工具方法一般用命名导出
//主要的核心业务一般用默认导出，比如这里这个My组件只为Index主页页面服务