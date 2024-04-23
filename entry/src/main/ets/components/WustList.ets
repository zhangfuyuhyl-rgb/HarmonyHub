import { WustLoading } from './WustLoading'
import { ListDataSource } from '../models/base_datasource'
import vibrator from '@ohos.vibrator';
import { AVPlayerClass } from '../utils/av_player'

@Component
struct WustList {
  @State
  refreshIng: boolean = false
  @State
  loading: boolean = false //控制上拉加载的锁
  onLoad: () => void = () => {
  } //上拉加载的函数
  onRefresh: () => void = () => {
  } //下拉刷新的函数

  @Prop //不要通过知道页数而判断是否需要加载，仅需要直接告诉是否需要加载(为了组件与业务完全切开）
  finished: boolean //当前是否已经查询完所有数据
  //理论上应该使用prop，但因为它仅支持boolean,number,string,所以这里使用@Link
  @Link
  @Watch("updateDataSource")
  dataSource: object[] //数据源（object的好处在于可以as任意结构）

  @BuilderParam
  renderItem: (item: object) => void
  //仅仅只需要一次渲染的数据没必要使用声明式修饰符
  loadingText: string = "加载数据中" //加载中文本
  finishText: string = "没有内容啦" //结束文本
  showLoadingIcon: boolean = true //是否显示加载文本
  @State
  refreshStatus: PullEnum = PullEnum.none //初始的下拉状态
  @State
  translateY: number = 0 //记录纵向的偏移量

  startY: number = 0 //记录起始点的坐标，便于计算偏移量
  refreshLimit: number = 50 //定义一个阈值，当滑动距离  超过这个范围，则加大阻尼
  @State
  lazyDataSource: ListDataSource = new ListDataSource()

  updateDataSource() {
    //AlertDialog.show({ message: JSON.stringify(this.dataSource) })
    this.lazyDataSource.reloadData(this.dataSource)
  }

  @Builder
  getBottomDisplay() {
    //根据条件取控制显示内容
    Row({ space: 10 }) {
      //finished 为true的时候 表示已经结束了
      if (this.finished) {
        Text(this.finishText)
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
      } else {
        if (this.loading) {
          Text(this.loadingText)
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
          if (this.showLoadingIcon) {
            //还没请求完，应该显示进度条的动画
            WustLoading({
              hWidth: 20
            })
          }
        }
      }
    }
    .width('100%')
    .height(50)
    .justifyContent(FlexAlign.Center)
  }
  //阻尼函数-偏移量越大-下拉越困难
  ease(distance: number) {
    const damp = 0.05 //阻尼系数，相当于给移动距离打折
    if (distance > this.refreshLimit) {
      return this.refreshLimit + (distance - this.refreshLimit) * damp
    }
    return distance
  }

  @Builder
  getRefreshDisPlay() {
    Row({ space: 10 }) {
      LoadingProgress()
        .color($r('app.color.primary'))
        .width(40)
        .height(40)
      Text(this.getStatusText())
        .fontColor($r('app.color.text_secondary'))
        .fontSize(14)
    }
    .justifyContent(FlexAlign.Center)
    .height(50)
    .width('100%')
  }

  //动态生成文本
  getStatusText() {
    switch (this.refreshStatus) {
      case PullEnum.none:
        return ""
        break;
      case PullEnum.show:
        return "继续下拉"
        break;
      case PullEnum.loading:
        return "松手加载"
        break;
      case PullEnum.waiting:
        return "等待加载中"
        break;
    }
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      if (this.refreshStatus !== PullEnum.none) {
        //放置一个进度条盖到列表下面
        this.getRefreshDisPlay()
      }
      List() {
        //4.0 List必须有一个子元素才会触发onReachEnd
        //Next可以不放任何内容就执行
        //自定义结构的需求：每一个的结构不一样 每一个的数据还不一样 而且还不能在组件中写死
        LazyForEach(this.lazyDataSource, (item: object) => {
          ListItem() {
            if (this.renderItem) {
              this.renderItem(item) //渲染插槽内容
            }
          }.width('100%')
        })
        ListItem() {
          //底部显示内容
          this.getBottomDisplay()
        }
      }
      .translate({
        y: this.translateY
      })
      .onReachEnd(async () => {
        if (!this.finished && !this.loading) {
          this.loading = true
          await this.onLoad()
          this.loading = false
        }
      })
      .onTouch(async (event?: TouchEvent) => {
        if (!event) {
          return
        }
        switch (event.type) {
          case TouchType.Down:
          //按下去
            this.startY = event.touches[0].y
            break;
          case TouchType.Move:
          //移动
            const offset = (event.touches[0].y - this.startY)
            if (offset > 0) {
              //说明是往下拉
              //再加上一个阻尼效果
              this.translateY = this.ease(offset) //列表纵向的偏移量
              if (this.translateY > 0 && this.translateY < this.refreshLimit) {
                this.refreshStatus = PullEnum.show
              } else if (this.translateY > this.refreshLimit) {
                this.refreshStatus = PullEnum.loading //此时松手就能加载了
              } else {
                this.refreshStatus = PullEnum.none //此时是没有下拉状态的
              }
            }
            break;
          case TouchType.Up:
          //抬起
            if (this.refreshStatus === PullEnum.loading) {
              //此时可以认为是下拉刷新
              this.refreshStatus = PullEnum.waiting //等待调用接口
              await this.onRefresh()
              this.loading = false //关闭上拉加载状态（避免当全部数据加载完时，loading永远处于true状态）
              vibrator.startVibration({ duration: 300, type: 'time' }, { id: 0, usage: 'touch' })
              AVPlayerClass.playAudio("success.wav", getContext(this))
            }
            animateTo({ duration: 300 }, () => { //给列表往回移动的过程中添加动画，动画效果是随机的
              this.translateY = 0 //恢复正常状态
              this.refreshStatus = PullEnum.none
            })
            break;
        }
      })
    }

    //    Refresh({ refreshing: $$this.refreshIng }) {

    //     }.onStateChange(async value => {
    //       if (value === RefreshStatus.Refresh) {
    //         //下拉刷新
    //         await this.onRefresh()
    //         this.refreshIng = false //取消加载动画
    //         this.loading = false //关闭上拉加载状态（避免当全部数据加载完时，loading永远处于true状态）
    //         vibrator.startVibration({ duration: 300, type: 'time' }, { id: 0, usage: 'touch' })
    //         AVPlayerClass.playAudio("success.wav", getContext(this))
    //       }
    //     })
    //   }
  }
}
// 加载的状态
export enum PullEnum {
  none = 0, // 正常状态
  show = 1, // 显示下拉状态
  loading = 2, // 下拉刷新中
  waiting = 3 // 等待下拉刷新完成
}

export { WustList }