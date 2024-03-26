import picker from '@ohos.file.picker'
import fs from '@ohos.file.fs' //用于操作文件
import util from '@ohos.util'
import defaultAppManager from '@ohos.bundle.defaultAppManager'
import request from '@ohos.request'
import { uploadImage } from '../api/upload'
import { ImageList } from '../models'
import {WustLoading} from './WustLoading'
import {WustPreview} from './WustPreview'

@Preview
@Component
struct WustUpload {
  @Prop
  canUpload:boolean=true//默认可以上传
  title:string=""
  maxNumber:number=3

  @State
  list:string[]=[]
  @State
  index:number=-1
  layer:CustomDialogController=new CustomDialogController({
    alignment:DialogAlignment.Center,
    autoCancel:false,
    customStyle:true,
    builder:WustLoading({loadingText:"图片上传中"})
  })

  preview:CustomDialogController =new CustomDialogController({
    autoCancel:false,
    customStyle:true,
    alignment:DialogAlignment.Center,
    builder:WustPreview({
      urls:this.list,
      selectIndex:this.index
    })
  })
  @ObjectLink
  upClass:WustLoadClass
  async selectImage(){
    const phonePicker=new picker.PhotoViewPicker();
    const result=await phonePicker.select({
      //特殊自定义类型一般都是在所引模块下的
      MIMEType:picker.PhotoViewMIMETypes.IMAGE_TYPE,
      maxSelectNumber:this.maxNumber-this.upClass.images.length//为了限制可选数量
    })
    //循环数组
    if(result.photoUris?.length){
      this.layer.open()

      //在cache目录下新建一个自己的目录
      const addFolderName="xiaozhang"
      //沙箱路径可以通过上下文获取
      const defaultDir=getContext(this).cacheDir+"/"+addFolderName

      let files:request.File[]=[] //声明参数列表

      //注意这里forEach是无法使用异步的，一个处理完后才能走下一步
      result.photoUris.forEach(url=>{
        //url是media的地址
        //fs是操作文件的对象
        //使用fs读文件
        const file=fs.openSync(url,fs.OpenMode.READ_ONLY) //得到文件对象
        //拷贝到沙箱目录下 cache/（因为只有沙箱目录下的文件才能上传）
        //要重新起一个唯一的文件名(为了在后端数据库中找到指定内容

        //判断是否已经创建“xiaozhang”文件夹，没有就创建一个，但不能每次都创建
        if(!fs.listFileSync(getContext(this).cacheDir).includes(addFolderName)){
          fs.mkdirSync(defaultDir)
        }
        const tempFileName=util.generateRandomUUID()+'.jpg'
        const fileUri=defaultDir+"/"+tempFileName
        fs.copyFileSync(file.fd,fileUri)//沙箱路径
        files.push({
          name:'file' , //与接口中的body的参数名一致
          filename:tempFileName,
          type:'jpg',
          uri:`internal://cache/${addFolderName}/${tempFileName}`
        })
      })
     const images= await uploadImage(getContext(this),files)
      this.upClass.images=this.upClass.images.concat(images) //连接图片（concat会合并两个数组并返回一个新的数组）
      this.layer.close()
    }
  }
  build() {
    Column(){
      Text(this.title)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({
          top:16,
          bottom:16
        })
      //渲染图片
      Flex({wrap:FlexWrap.Wrap}){//设置可换行的属性
          ForEach(this.upClass.images,(item:ImageList,index:number)=>{
            Stack({alignContent:Alignment.TopEnd}){
              Image(item.url)
                .width(95)
                .height(95)
                .borderRadius(4)
                .onClick(()=>{
                  //字符串数组
                  this.list=this.upClass.images.map(item=>item.url)
                  this.index=index
                  this.preview.open()//弹出预览
                })
              if(this.canUpload){
                Image($r('app.media.ic_btn_delete'))
                  .width(30)
                  .height(30)
                  .onClick(()=>{
                    this.upClass.images=this.upClass.images.filter((_,i)=>i!==index)
                  })
              }
            }
            .margin({
              right:15,
              bottom:10
            })
          })
        //这个添加图片的显示，和当前的图片数量有关以及最大图片数量有关
        if(this.maxNumber>this.upClass.images.length&&this.canUpload){
          Row(){
            Image($r('app.media.ic_add_img'))
              .width(30)
              .height(30)
          }
          .width(95)
          .height(95)
          .backgroundColor($r('app.color.gray_1'))
          .borderRadius(4)
          .justifyContent(FlexAlign.Center)
          .onClick(()=>{
            this.selectImage()
          })
        }
      }

    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}

@Observed
class WustLoadClass{
  images:ImageList[]=[]
}

export {WustUpload,WustLoadClass}