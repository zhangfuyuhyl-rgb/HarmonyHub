//上传文件
import {BASE_URL,TOKEN_KEY} from '../constants'
import request from '@ohos.request'
export const uploadImage=async (context:Context,files:request.File[])=>{
  //拼接所需要的config参数
  const config:request.UploadConfig={
    url:`${BASE_URL}/files/imageUpload`,
    method:'POST',
    header:{
      'Authorization':AppStorage.Get<string>(TOKEN_KEY)||'',
      "Content_Type":"multipart/from-data",   //formData类型
    },
    files,
    data:[]
  }
  //上传容易产生异常
  try{
    const task=await request.uploadFile(context,config)
    //执行到这个位置不代表上传完成，只是代表任务队列执行完成
    task.on("fail",()=>{
      AlertDialog.show({
        message:"上传失败"
      })
    })
    task.on("complete",()=>{
      AlertDialog.show({
        message:"上传成功"
      })
    })
  }catch (error){
      AlertDialog.show({
        message:error.message
      })
    }
}
