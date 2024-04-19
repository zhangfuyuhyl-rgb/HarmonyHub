import { TaskListItemModel, TaskListParams, TaskListParamsModel, TaskTypeEnum } from '../../../models'
import { getTaskList } from '../../../api'
import TaskItemCard from './TaskItemCard'
import { WustLoading, WustList } from '../../../components'
import promptAction from '@ohos.promptAction'

@Component
struct TaskList {
  @State
  queryParams: TaskListParamsModel = new TaskListParamsModel({
    page: 1,
    pageSize: 5,
    status: TaskTypeEnum.Waiting
  } as TaskListParams)
  @State
  taskListData: TaskListItemModel[] = []
  @State
  reset: boolean = false //控制按钮筛选和重置两种状态的转化
  // @State
  // refreshIng:boolean=false //控制下拉状态的变量（先用组件，然后发现缺东西了再来声明
  @State
  allPage: number = 1 //总页数
  //
  // @State
  // loading:boolean=false //是否在加载数据
  // aboutToAppear(){
  //   this.getTaskList()
  // }

  layer: CustomDialogController = new CustomDialogController({
    autoCancel: false,
    customStyle: true,
    alignment: DialogAlignment.Center,
    builder: WustLoading()
  })

  async getTaskList(append: boolean) {
    const result = await getTaskList(this.queryParams)
    if (append) {
      //追加数据到数组后方，这里的短路表达式是防止result.items这个本来应该是数组类型，结果后端返回的是null，导致程序崩溃
      this.taskListData = this.taskListData.concat(result.items || [])
    } else {
      this.taskListData = result.items || []
    }

    this.allPage = result.pages; //取到总页数
    this.queryParams.page++; //下一次请求的页码
  }

  //下拉刷新的方法（因为onstageChange中需要用到才来设置的）
  async onRefresh() {
    this.allPage = 1 //总页数也要回到第一页（避免初始化时没有获取到数据而出现后续无法实现上拉加载的情况）（这里影响的是上拉加载这里的逻辑）
    this.queryParams.page = 1 //先将页码重置为1（第一页）
    await this.getTaskList(false) //加上await可以实现只有加载完数据才关闭加载动画的效果
    // this.loading=false  //控制上拉加载（避免当全部数据加载完时，loading永远处于true状态）
    // this.refreshIng=false
    promptAction.showToast({
      message: '刷新成功'
    })
  }

  // @Builder
  // getBottomDisplay(){
  //   //根据条件取控制显示内容
  //   Row({space:10}){
  //     if(this.loading){
  //       //正在加载 已经加载完了
  //       Text(this.allPage<this.queryParams.page?'没有内容了':'正在加载中')
  //         .fontSize(14)
  //         .fontColor($r('app.color.text_secondary'))
  //     }
  //     if(this.allPage>=this.queryParams.page){
  //       //还没请求完，应该显示加载动画
  //       WustLoading({
  //         hWidth:20
  //       })
  //     }
  //   }
  //   .width('100%')
  //   .height(50)
  //   .justifyContent(FlexAlign.Center)
  // }

  // build(){
  //   //下拉刷新需要refresh组件包裹，并且填入一个必填的参数(表示下拉状态）
  //   //两个$$表示双向绑定
  //   Refresh({refreshing:$$this.refreshIng}){
  //     //小知识：List里面只能包裹ListItem
  //     List(){
  //       ForEach(this.taskListData,(item:TaskListItemModel)=>{
  //         ListItem(){
  //           TaskItemCard({taskItemData:item})
  //         }
  //       })
  //       ListItem(){
  //         //显示底部内容
  //         this.getBottomDisplay()
  //       }
  //     }
  //     .onReachEnd(async ()=>{
  //       //进行上拉的分页加载
  //       //30条数据，还没加载完的情况下可以继续加载，如果加载完了就不能再加了
  //       if(this.allPage>=this.queryParams.page){
  //         //此时可以发请求
  //         //加上一个锁，避免前一次还未加载完数据，后一次的上拉又开始请求数据
  //         if(!this.loading){
  //           this.loading=true
  //           await this.getTaskList(true)
  //           this.loading=this.allPage<this.queryParams.page ?true:false //如果已经加载完最后一页，此时永久为true，永远处于加载状态
  //         }
  //       }
  //     })
  //   }.onStateChange(value=>{
  //     if(value===RefreshStatus.Refresh){
  //       //重新加载数据（第一页数据），覆盖原来数据（而上拉加载则是追加数据）
  //       this.onRefresh()
  //     }
  //   })
  // }

  @Builder
  renderItem(item: object) {
    TaskItemCard({ taskItemData: item as TaskListItemModel })
  }

  addZero(value: number) {
    return value.toString().padStart(2, "0")
  }
  //获取搜索按钮的可用性
  getSearchEnable() {
    return !!(this.queryParams.startTime && this.queryParams.endTime)
  }

  @Builder
  getSearchForm() {
    Column() {
      Row() {
        Search({ placeholder: '请输入任务编号', value: this.queryParams.transportTaskId || '' })
          .backgroundColor($r('app.color.background_page'))
          .height(32)
          .onChange(value => {
            //this.queryParams.transportTaskId = value
          })
          .onSubmit(async (value) => { //当点击输入法那个右下角的确定时该函数响应
            this.layer.open()
            //只要已查询，页表肯定回到1,也就是从第一页开始查询
            this.queryParams.page = 1
            if (value) {
              //value有值的情况下，需处理字符串中包含非数字类型（api接口只响应纯数字字符串）
              this.queryParams.startTime = '' //查询单号时忽略给定时间区间
              this.queryParams.endTime = ''
              this.queryParams.transportTaskId = isNaN(parseInt(value)) ? "0" : value
              //将按钮修改为筛选
              this.reset = false
              this.allPage = 0 //锁死当前只能有一条记录
            } else {
              this.allPage = 1 //没有值意味查不到，恢复到正常显示所有已完成的状态
              this.queryParams.transportTaskId = ""
            }
            const result = await getTaskList(this.queryParams) //直接调用接口
            this.taskListData = result.items || []
            this.layer.close()
          })
      }
      .justifyContent(FlexAlign.Center)
      .padding({ left: 15, right: 15, bottom: 5 })

      Row() {
        // 完成搜索页需要测试点击之后键盘和弹层同时弹出的情况
        Button(this.queryParams.startTime || '开始时间')
          .fontSize(14)
          .width(106)
          .height(32)
          .padding({ left: 0, right: 0 })
          .fontColor('#999')
          .backgroundColor($r('app.color.background_page'))
          .onClick(() => {
            DatePickerDialog.show({
              selected: new Date(),
              onAccept: (value: DatePickerResult) => {
                this.queryParams.startTime =
                `${value.year}-${this.addZero(value.month ! + 1)}-${this.addZero(value.day)}` //因为value的month是可选属性，可能为undefined，加1的时候就会报错，所以加一个非空断言
              }
            })
          })

        Text("至")
        Button(this.queryParams.endTime || '结束时间')
          .fontSize(14)
          .width(110)
          .height(32)
          .padding({ left: 0, right: 0 })
          .fontColor('#999')
          .backgroundColor($r('app.color.background_page'))
          .onClick(() => {
            DatePickerDialog.show({
              selected: new Date(),
              onAccept: (value: DatePickerResult) => {
                this.queryParams.endTime =
                `${value.year}-${this.addZero(value.month ! + 1)}-${this.addZero(value.day)}` //因为value的month是可选属性，可能为undefined，加1的时候就会报错，所以加一个非空断言
              }
            })
          })

        Button(this.reset ? "重置" : "筛选")
          .backgroundColor(this.getSearchEnable() ? $r('app.color.primary') : $r('app.color.primary_disabled'))
          .height(32)
          .width(60)
          .enabled(this.getSearchEnable())
          .onClick(async () => {
            this.queryParams.transportTaskId = ""
            if (this.reset) { //重置状态下
              this.queryParams.startTime = ""
              this.queryParams.endTime = ""
              this.reset = false
            } else {
              this.reset = true
            }
            this.layer.open()
            //筛选前将页面状态重新初始化
            this.allPage = 1
            this.queryParams.page = 1
            await this.getTaskList(false)
            this.layer.close()
          })
      }.width('100%').alignItems(VerticalAlign.Center).justifyContent(FlexAlign.SpaceAround)
    }
    .backgroundColor($r('app.color.white'))
    .padding(15)
    .justifyContent(FlexAlign.Center)
    .width('100%')
  }

  build() {
    Column() {
      //只有状态为已完成时 才有搜索框
      if (this.queryParams.status === TaskTypeEnum.Finish) {
        this.getSearchForm()
      }
      WustList({
        //数据源
        dataSource: $taskListData,
        //是否结束
        finished: this.allPage < this.queryParams.page,
        //下拉刷新
        onRefresh: async () => {
          //这里使用箭头函数是为了调整this的指向为父组件，否者根据this指向调用者原则，这会指向子组件
          await this.onRefresh()
        },
        //上拉加载
        onLoad: async () => {
          await this.getTaskList(true)
        },
        renderItem: this.renderItem,
        loadingText: "疯狂加载中",
        finishText: "没啦没啦"
      })
    }
    .height('100%')

  }
}

export default TaskList