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

  build() {
    Refresh({ refreshing: $$this.refreshIng }) {
      List() {

        //4.0 List必须有一个子元素才会触发onReachEnd
        //Next可以不放任何内容就执行
        //自定义结构的需求：每一个的结构不一样 每一个的数据还不一样 而且还不能在组件中写死
        LazyForEach(this.lazyDataSource, (item: object) => {
          ListItem() {
            if (this.renderItem) {
            }
            this.renderItem(item) //渲染插槽内容
          }
        })
        ListItem() {
          //底部显示内容
          this.getBottomDisplay()
        }
      }
      .onReachEnd(async () => {
        if (!this.finished && !this.loading) {
          this.loading = true
          await this.onLoad()
          this.loading = false
        }
      })

    }.onStateChange(async value => {
      if (value === RefreshStatus.Refresh) {
        //下拉刷新
        await this.onRefresh()
        this.refreshIng = false //取消加载动画
        this.loading = false //关闭上拉加载状态（避免当全部数据加载完时，loading永远处于true状态）
        vibrator.startVibration({ duration: 300, type: 'time' }, { id: 0, usage: 'touch' })
        AVPlayerClass.playAudio("success.wav", getContext(this))
      }
    })
  }
}

export { WustList }