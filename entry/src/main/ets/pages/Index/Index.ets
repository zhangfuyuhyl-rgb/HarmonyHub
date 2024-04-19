import { TOKEN_KEY } from '../../constants'
import { TabClass } from '../../models'
import Message from './Message/Message'
import My from './My/My'
import TaskTabs from './Task/TaskTabs'

PersistentStorage.PersistProp(TOKEN_KEY, "")

@Entry
@Component
struct Index {
  @State
  tabsData: TabClass[] = [{
    //这里的title是用来显示的，这里的name类似于数据库中的主键，是用来标识的
    title: '任务',
    name: 'task',
    icon: $r("app.media.ic_tab_btn_task")
  }, {
    title: '消息',
    name: 'message',
    icon: $r("app.media.ic_tab_btn_mess_nor")
  }, {
    title: '我的',
    name: 'my',
    icon: $r("app.media.ic_tab_btn_mine_nor")
  }
  ]
  @State
  currentName: string = "task"

  @Builder //可以直接写ArkUI
  getTabBar(item) {
    Column() {
      Image(item.icon)
        .width(22)
        .height(22)
        .fillColor(item.name === this.currentName ? $r('app.color.primary') : $r('app.color.text_secondary'))
      Text(item.title)
        .fontSize(12)
        .fontColor(item.name === this.currentName ? $r('app.color.primary') : $r('app.color.text_secondary'))
        .fontWeight(400)
        .margin({
          top: 5
        })
    }
  }

  build() {
    Tabs({ barPosition: BarPosition.End }) {
      ForEach(this.tabsData, (item: TabClass) => {
        TabContent() {
          if (item.name === 'task') {
            TaskTabs()
          } else if (item.name === 'message') {
            Message()
          } else {
            My()
          }
        }.tabBar(this.getTabBar(item))
      })
    }
    .onChange(index => {
      this.currentName = this.tabsData[index].name
    })
    .animationDuration(300)
  }
}