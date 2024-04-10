import { TabClass, TaskListParams, TaskListParamsModel, TaskTypeEnum } from '../../../models'
import TaskList from './TaskList'

@Preview
@Component
struct TaskTabs {
  @State
  tabsData: TabClass[] = [
    {
      name: 'waiting',
      title: '待提货'
    },
    {
      name: 'line',
      title: '在途'
    },
    {
      name: 'finish',
      title: '已完成'
    }
  ]

  //记录当前选中的页签状态
  @State
  currentTabName: string = "waiting"

  //为了自定义页签的显示内容，这里使用自定义组件函数传自定义UI给tabBar
  @Builder
  getTabBar(item: TabClass) {
    Column() {
      Text(item.title)
        .fontColor(this.currentTabName === item.name ? $r('app.color.text_primary') : $r('app.color.text_secondary'))
        .fontSize(16)
        .height(50)
        .lineHeight(50)
        .animation({
          duration: 300
        })
      Divider()
        .strokeWidth(4)
        .lineCap(LineCapStyle.Round)
        .color($r('app.color.primary'))
        .width(this.currentTabName === item.name ? 23 : 0)
    }
  }

  build() {
    Tabs() {
      ForEach(this.tabsData, (item: TabClass) => {
        TabContent() {
          if (item.name === 'waiting') {
            //待提货
            TaskList()
          } else if (item.name === 'line') {
            //在途（整体页面逻辑和在提货一致，仅仅只是请求数据的一个参数不同，于是考虑复用组件）
            TaskList({ queryParams: new TaskListParamsModel({
              page: 1,
              pageSize: 5,
              status: TaskTypeEnum.Line
            } as TaskListParams) }) //类型断言成interface
          } else if (item.name === 'finish') {
            TaskList({ queryParams: new TaskListParamsModel({
              page: 1,
              pageSize: 5,
              status: TaskTypeEnum.Finish //查询的是已完成任务
            } as TaskListParams) })
          }
        }
        .tabBar(this.getTabBar(item))
      })
    }
    .barWidth(200)
    .onChange((index) => {
      this.currentTabName = this.tabsData[index].name
    })
    .animationDuration(300)
  }
}

export default TaskTabs