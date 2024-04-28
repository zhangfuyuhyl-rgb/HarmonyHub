import UIAbility from '@ohos.app.ability.UIAbility';
import hilog from '@ohos.hilog';
import window from '@ohos.window';
import Ability from '@ohos.app.ability.Ability';
import { TOKEN_KEY } from '../constants/token_key';
import { AdvertClass } from '../models/advert';
import { UserSettingClass, AVPlayerClass } from '../utils';
import abilityAccessCtrl from '@ohos.abilityAccessCtrl';
import promptAction from '@ohos.promptAction';
import notificationManager from '@ohos.notificationManager';
import wantAgent from '@ohos.app.ability.wantAgent';

export default class EntryAbility extends UIAbility {
  async onCreate(want, launchParam): Promise<void> {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onCreate');
    const manager = abilityAccessCtrl.createAtManager()
    try {
      await manager.requestPermissionsFromUser(this.context, [
        'ohos.permission.MEDIA_LOCATION',
        'ohos.permission.LOCATION',
        'ohos.permission.APPROXIMATELY_LOCATION',
      ])
    } catch (error) {
      promptAction.showToast({
        message: "申请权限失败"
      })
    }

  }

  onDestroy() {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onDestroy');
  }


  async onWindowStageCreate(windowStage: window.WindowStage) {
    // Main window is created, set main page for this ability
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    //判断有没有广告
    const userSetting = new UserSettingClass(this.context)
    // //模拟请求网络 云端，也就是异步请求
    // //自己创建一个异步请求,如果这里不写result的返回类型，在NEXT版本会报错
    // const result = await new Promise<AdvertClass>((resolve)=>{
    //   setTimeout(()=>{
    //     //resolve就是成功执行
    //     resolve({
    //       showAd:true,
    //       adTime:10,
    //       adImg:$r("app.media.start")
    //     } as AdvertClass)
    //   },500)
    // })
    // //将网络返回结果写入首选项中
    // await userSetting.setUserAd(result)
    const adSetting = await userSetting.getUserAd()

    //十秒之后发布通知
    this.publishMessage()

    if (adSetting.showAd) {
      //去广告页
      windowStage.loadContent('pages/Start/Start');
    } else {
      const token = await userSetting.getUserToken()
      if (token) {
        windowStage.loadContent('pages/Index/Index');
      } else {
        windowStage.loadContent('pages/Login/Login');
      }
    }

  }

  publishMessage() {
    setTimeout(async () => {
      //发起一个通知
      notificationManager.publish({
        content: {
          contentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
          normal: {
            title: "温馨提示",
            text: "您有一个新的订单",
            additionalText: "订单提醒"
          }
        },
        wantAgent: await wantAgent.getWantAgent({
          wants: [{
            bundleName: "com.example.shenling",
            abilityName: "ListenAbility",
            parameters: {
              order_id: Date.now()
            }
          }],
          operationType: wantAgent.OperationType.START_ABILITY,
          requestCode: 0 //随便给，目前不知道这个有啥用
        })
      })
      AVPlayerClass.playAudio("reminder.mp3", this.context)
    }, 20000)
  }

  onWindowStageDestroy() {
    // Main window is destroyed, release UI related resources
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground() {
    // Ability has brought to foreground
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground() {
    // Ability has back to background
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onBackground');
  }
}
