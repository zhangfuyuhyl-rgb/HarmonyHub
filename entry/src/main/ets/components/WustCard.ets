@Preview
@Component
struct WUSTCard {

  //自定义组件@Builder就可以看作是一个非常特殊的函数，所以这里就要设置一个接受函数的函数变量
  //又因为传入的自定义组件，所以这里的函数变量要用@BuilerParam修饰
  @BuilderParam
  WUSTCardFn:()=>void//不需要给默认值

  build() {
    Column(){
      Column(){
        //Card只是一个容器，具体内容是要通过传参传入的
        if(this.WUSTCardFn){
          this.WUSTCardFn()
        }
      }
      .backgroundColor($r('app.color.white'))
      .width('100%')
      .borderRadius(10)
      .padding({
        left:15,
        right:15
      })
    }
    .width('100%')
    .padding(15)
  }
}

export {WUSTCard}