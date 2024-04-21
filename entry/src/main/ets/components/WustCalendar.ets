import DayJs, { Dayjs } from 'dayjs'

class DayItem {
  date: number = 0 //日
  month: number = 0 //年
  year: number = 0 //月
  isSelected?: boolean = false //当前日期是否被选着
}

class DateResult {
  year: string = ""
  month: string = ""
}

@Preview
@Component
struct WustCalendar {
  @Prop
  @Watch("updateCurrentDate")
  currentDate: string
  weeks: string[] = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"]
  @State
  days: DayItem[] = []
  @State
  format: string = "YYYY-MM-DD" //序列化日期的格式
  changeMonth: (value: DateResult) => void = () => {
  }

  updateCurrentDate() {
    this.days = this.getDays(this.currentDate)
  }
  //生成六周42天的日期 包含上个月的 包含这个月的 包含下个月的
  getDays(dateStr: string) {
    const len = 42 //总长度
    const days: DayItem[] = []
    const date = dateStr ? DayJs(dateStr) : DayJs() //DayJs不传值认为是当前时间
    //当前月有多少天
    const currentDays = date.daysInMonth() //拿到当前月有多少天

    if (dateStr) {
      DayJs(dateStr)
    }
    //先去算当前月的数据
    for (let index = 1;index <= currentDays; index++) {
      days.push({
        date: index,
        month: date.month() + 1,
        year: date.year(),
        isSelected: date.month() == DayJs().month() && index == DayJs().date() && date.year() == DayJs().year()
      })
    }

    //计算上个月的数据
    const prevMonth = date.date(0) //上个月最后一天的数据对象
    const preMonthLastDate = prevMonth.date() //上个月的最后一天
    //要判断一下 上个月的最后一天是周几
    const prevDays = prevMonth.day()
    if (prevDays < 6) { //上个月显示的天数不能在这个月的显示区域内占满一行
      for (let index = 0;index <= prevDays; index++) {
        days.unshift({
          date: preMonthLastDate - index,
          month: prevMonth.month() + 1,
          year: prevMonth.year()
        })
      }
      //计算下个月的数据
      const nextMonth = date.date(currentDays + 1) //得到了下个月的第一天的日期
      const start = days.length
      for (let index = 1;index <= len - start; index++) {
        days.push({
          date: index,
          month: nextMonth.month() + 1,
          year: nextMonth.year()
        })
      }

    }


    return days
  }
  //判断是否在当前月内
  inTheMonth(month: number) {
    return DayJs(this.currentDate).month() === month - 1
  }

  aboutToAppear() {
    this.days = this.getDays(this.currentDate)
  }

  build() {
    Column() {
      Row({ space: 20 }) {
        Image($r('app.media.ic_date_right'))
          .width(30)
          .height(30)
          .rotate({ angle: 180 })
          .onClick(() => {
            this.currentDate = DayJs(this.currentDate).subtract(1, "month").format(this.format)
            this.changeMonth({
              year: DayJs(this.currentDate).year().toString(),
              month: (DayJs(this.currentDate).month() + 1).toString()
            })
          })
        Text(DayJs(this.currentDate).format("YYYY年MM月"))
        Image($r('app.media.ic_date_right'))
          .width(30)
          .height(30)
          .onClick(() => {
            this.currentDate = DayJs(this.currentDate).add(1, "month").format(this.format)
            this.changeMonth({
              year: DayJs(this.currentDate).year().toString(),
              month: (DayJs(this.currentDate).month() + 1).toString()
            })
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding(15)
      //排列周几的名称
      GridRow({ columns: 7 }) {
        //子组件
        ForEach(this.weeks, (item: string) => {
          GridCol() {
            Text(item)
              .fontColor($r('app.color.text_secondary')).fontSize(12)
          }.height(40)
        })
        ForEach(this.days, (item: DayItem) => {
          GridCol() {
            Column() {
              Text(item.date.toString())
                .width(32)
                .height(32)
                .fontSize(14)
                .fontColor(item.isSelected ? $r('app.color.white') : (this.inTheMonth(item.month) ? $r("app.color.text_primary") : $r("app.color.text_secondary")))
                .backgroundColor(item.isSelected ? $r('app.color.primary') : $r('app.color.white'))
                .borderRadius(item.isSelected ? 16 : 0)
                .textAlign(TextAlign.Center)
            }
            .alignItems(HorizontalAlign.Center)
          }
        })
      }
    }
    .backgroundColor($r("app.color.white"))
  }
}

export { WustCalendar }