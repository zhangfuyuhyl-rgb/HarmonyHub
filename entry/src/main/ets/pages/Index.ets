import { TOKEN_KEY } from '../constants/token_key'
PersistentStorage.PersistProp(TOKEN_KEY, "")
@Entry
@Component
struct Index {
  @State message: string = 'Hello World'

  build() {
    Row() {
      Column() {
        Text(this.message)
          .fontSize(50)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.primary'))
      }
      .width('100%')
    }
    .height('100%')
  }
}