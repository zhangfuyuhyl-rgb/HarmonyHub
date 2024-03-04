//上传文件
import {BASE_URL,TOKEN_KEY} from '../constants'
import request from '@ohos.request'
import {Request as RequestClass} from '../utils'
import File from '@system.file'
import { ImageList, ImageListModel } from '../models'
export const uploadImage=async (context:Context,files:request.File[])=>{
  //拼接所需要的config参数
  const config:request.UploadConfig={
    url:`${BASE_URL}/files/imageUpload`,
    method:'POST',
    header:{
      "Authorization":AppStorage.Get<string>(TOKEN_KEY)||'',
      "Content_Type":"multipart/form-data"   //formData类型这个千万不能写错了
    },
    files,
    data:[]
  }
  //上传容易产生异常
  try{

    return new Promise<ImageList[]>(async (resolve,reject)=>{
      const task=await request.uploadFile(context,config)
      //执行到这个位置不代表上传完成，只是代表任务队列执行完成
      task.on("fail",()=>{
        AlertDialog.show({
          message:"上传失败"
        })
        reject(new Error("图片上传失败"))
      })
      task.on("complete",async ()=>{
        //已经成功了，但是需要请求地址（本来这个uploadFile这个api就应该返回阿里云服务器的存储图片地址，
        //但由于4.0版本缺陷，没能成功返回。
        //这里利用唯一的图片的名称单独地再向服务器发一个获取图片地址的请求，上传一次图片就发一次请求
        const result=await Promise.all<string>(files.map(item=>RequestClass.get<string>("/files/imageUrl",{
          imageName:item.filename.slice(0,item.filename.indexOf('.')) //后面这个操作是为了把".jpg"干掉，单纯只要文件名
        } as FileParams)))

        resolve(result.map(url=>new ImageListModel({url})))
        //因为map是返回一个新的数组，而get返回的又是一个promise，所以最终这个得到的结果会是[promise,promise,promise],此时并不知道promise有没有执行完。
        //此时使用promise.all来等到所有promise都执行完，它才会结束
        //要注意一点就是Next中data的object类型，所以不能直接用字面量赋值，必须要先声明一个类，将这个字面量as成这个类
      })
    })

  }catch (error){
      AlertDialog.show({
        message:error.message
      })
    }
}

class FileParams{
  imageName:string="" //类中的必须要初始化对象
}
