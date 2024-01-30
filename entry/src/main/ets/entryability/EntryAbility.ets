import UIAbility from '@ohos.app.ability.UIAbility';
import hilog from '@ohos.hilog';
import window from '@ohos.window';
import { TOKEN_KEY } from '../constants/token_key';
import { AdvertClass } from '../models/advert';
import { UserSettingClass } from '../utils/setting';

export default class EntryAbility extends UIAbility {
  onCreate(want, launchParam) {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onCreate');
  }

  onDestroy() {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onDestroy');
  }


  async onWindowStageCreate(windowStage: window.WindowStage) {
    // Main window is created, set main page for this ability
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    //判断有没有广告
    const userSetting=new UserSettingClass(this.context)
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
    const adSetting=await userSetting.getUserAd()
    if(adSetting.showAd){
      //去广告页
      windowStage.loadContent('pages/Start/Start');
    }else{
      const token=await userSetting.getUserToken()
      if(token){
        windowStage.loadContent('pages/Index/Index');
      }else{
        windowStage.loadContent('pages/Login/Login');
      }
    }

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
