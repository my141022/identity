//
//  editViewController.swift
//  identity
//
//  Created by 森脇悠太 on 2022/08/29.
//

import CropViewController
import UIKit
import Firebase
import FirebaseAuth
import FirebaseFirestore
import PKHUD
import Foundation
import FirebaseStorage
import SwiftUI
import StoreKit

let subcolor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9).cgColor

class editViewController: UIViewController,UIImagePickerControllerDelegate, UINavigationControllerDelegate, CropViewControllerDelegate {
    
    var maxWordCount: Int = 150 //最大文字数
    let placeholder: String = "自己紹介を入力"
    let profilename = UILabel()
    let profilebutton = UIButton()
    let personimage = UIImageView(image: UIImage(systemName: "person.fill"))
    let imagesize = 100
    let whatiam = UITextView()
    let editname = UITextField()
    let coinfield = UITextField()
    let coinfield2 = UITextField()
    let coinfield3 = UITextField()
    var wordCountLabel = UILabel()
    var storeProducts : [Product] = []
    var ActivityIndicator: UIActivityIndicatorView!
    let contentview = UIView()
    let loadview = UIView()
    var whatiamtext = ""
    var editnametext = ""
    let membercoin2 = UILabel()
    let membercoin4 = UILabel()
    let membercoin6 = UILabel()
    var uid = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "編集"
        if let navigationController = navigationController {
            navigationController.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        }
        
        view.backgroundColor = UIColor(red: 6/255, green: 10/255, blue: 30/255, alpha: 1)
        view.addSubview(profilebutton)
        setupimage()
        setupnavigationbar()
        setupwhatiam()
        setupeditname()
        details()
        setupmembercoin()
        setupwaiting()
        if commonprofileimagepath != ""{
            setupfirebaseimage()
        }
        Task{
            await initproducts()
        }
        
    }
    
    @objc func backhome(_ sender : Any) {
        
        self.dismiss(animated: true, completion: nil)
    }
    
    @objc func completion(_ sender : Any){
        upload()
    }
    
    //    func completion2() async {
    //        self.view.addSubview(loadview)
    //        ActivityIndicator.startAnimating()
    //        await upload()
    //        ActivityIndicator.stopAnimating()
    //        loadview.removeFromSuperview()
    //        self.dismiss(animated: true, completion: nil)
    //    }
    
    func setupwaiting(){
        self.ActivityIndicator = UIActivityIndicatorView()
        self.ActivityIndicator.frame = CGRect(x: screenWidth/2 - 25, y: screenHeight/2 - 25, width: 50, height: 50)
        self.ActivityIndicator.color = .white
        self.contentview.addSubview(ActivityIndicator)
        self.contentview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        self.contentview.backgroundColor = UIColor(white: 0, alpha: 0.3)
        self.contentview.isUserInteractionEnabled = false
        self.contentview.isHidden = true
        self.view.addSubview(contentview)
    }
    
    func initproducts() async {
        self.contentview.isUserInteractionEnabled = true
        self.contentview.isHidden = false
        ActivityIndicator.startAnimating()
        self.view.bringSubviewToFront(contentview)
        do{
            storeProducts = try await Product.products(for:["com.SmallCommunity.identity.1." + "\(uid)","com.SmallCommunity.identity.2." + "\(uid)","com.SmallCommunity.identity.3." + "\(uid)"])
            self.contentview.isUserInteractionEnabled = false
            self.contentview.isHidden = true
            self.ActivityIndicator.stopAnimating()
            storeProducts.sort(by: { a, b -> Bool in
                return (a.subscription?.subscriptionPeriod.value)! < (b.subscription?.subscriptionPeriod.value)!
            })
            if !storeProducts.isEmpty {
                updateUI()
            }
            
        }catch{
            self.contentview.isUserInteractionEnabled = false
            self.contentview.isHidden = true
            self.ActivityIndicator.stopAnimating()
        }
        
    }
    
    func updateUI(){
        coinfield.text = "\(storeProducts[0].price)"
        coinfield2.text = "\(storeProducts[1].price)"
        coinfield3.text = "\(storeProducts[2].price)"
        coinfield.isEnabled = false
        coinfield2.isEnabled = false
        coinfield3.isEnabled = false
        membercoin2.text = "円"
        membercoin4.text = "円"
        membercoin6.text = "円"
    }
    
    func loadnow(){
        self.ActivityIndicator.frame = CGRect(x: screenWidth/2 - 25, y: screenHeight/2 - 25, width: 50, height: 50)
        self.ActivityIndicator.color = .white
        loadview.frame = CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight)
        loadview.backgroundColor = mainColor
        loadview.addSubview(ActivityIndicator)
    }
    
    func details(){
        let detail = UILabel()
        detail.text = "名前と自己紹介"
        detail.frame = CGRect(x:10, y:screenWidth/1.478 - 20, width:screenWidth - 10, height:20)
        detail.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.65)
        detail.font = UIFont.systemFont(ofSize: screenWidth/30)
        view.addSubview(detail)
        
        let detail2 = UILabel()
        detail2.text = "会員設定"
        detail2.frame = CGRect(x:10, y:screenWidth/1.29 + screenWidth/4 + 50, width:screenWidth, height:10)
        detail2.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.65)
        detail2.font = UIFont.systemFont(ofSize: screenWidth/30)
        view.addSubview(detail2)
        
        let detail3 = UILabel()
        detail3.text = "こちらの会員設定はweb版でのサブスクリプションの金額としても利用されます。"
        detail3.frame = CGRect(x:20, y:screenWidth/1.29 + screenWidth/4 + 40 + screenWidth/10*4, width:screenWidth*9/10, height:10)
        detail3.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.65)
        detail3.font = UIFont.systemFont(ofSize: screenWidth/30)
        detail3.numberOfLines = 0
        detail3.sizeToFit()
        view.addSubview(detail3)
    }
    
    func setupeditname(){
        let contentview2 = UIView()
        contentview2.frame = CGRect(x:-10, y:screenWidth/1.478, width:screenWidth*2, height:screenWidth/10)
        let border = CALayer()
        border.frame = CGRect(x: 0, y:0, width: contentview2.frame.width, height: 0.4)
        border.backgroundColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.6).cgColor
        let border2 = CALayer()
        border2.frame = CGRect(x: 0, y:contentview2.frame.height, width: contentview2.frame.width, height: 0.4)
        border2.backgroundColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.6).cgColor
        contentview2.layer.addSublayer(border)
        contentview2.layer.addSublayer(border2)
        let editnamelabel = UILabel()
        editnamelabel.frame = CGRect(x:screenWidth/14, y:0, width:screenWidth/4.9, height:contentview2.frame.height)
        editnamelabel.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        editnamelabel.text = "名前"
        editnamelabel.textColor = .white
        contentview2.addSubview(editnamelabel)
        
        
        editname.frame = CGRect(x:screenWidth/3.4, y:1, width:screenWidth/1.63, height:contentview2.frame.height - 1)
        editname.delegate = self
        editname.textColor = .white
        editname.autocorrectionType = .no
        editname.text = commonprofileusername
        editnametext = commonprofileusername
        editname.keyboardType = .emailAddress
        editname.backgroundColor = mainColor
        editname.returnKeyType = .done
        editname.autocorrectionType = .no
        editname.attributedPlaceholder = NSAttributedString(
            string: "名前を入力",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray]
        )
        
        contentview2.addSubview(editname)
        self.view.addSubview(contentview2)
        
    }
    
    func setupwhatiam(){
        let contentview1 = UIView()
        //        contentview1.backgroundColor = .red
        contentview1.frame = CGRect(x:-10, y:screenWidth/1.478 + screenWidth/10, width:screenWidth*2, height:screenWidth/4)
        let border2 = CALayer()
        border2.frame = CGRect(x: 0, y:contentview1.frame.height, width: contentview1.frame.width, height: 0.4)
        border2.backgroundColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.6).cgColor
        contentview1.layer.addSublayer(border2)
        let whatiamlabel = UILabel()
        whatiamlabel.frame = CGRect(x:screenWidth/14, y:0, width:screenWidth/5, height:contentview1.frame.height/2.8)
        whatiamlabel.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        whatiamlabel.text = "自己紹介"
        whatiamlabel.textColor = .white
        //        whatiamlabel.backgroundColor = .red
        contentview1.addSubview(whatiamlabel)
        
        
        whatiam.frame = CGRect(x:screenWidth/3.4, y:0, width:screenWidth/1.7, height:contentview1.frame.height)
        whatiam.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        whatiam.backgroundColor = .clear
        whatiam.delegate = self
        whatiam.textColor = .white
        whatiam.autocorrectionType = .no
        whatiam.text = commonwhatiam
        whatiamtext = commonwhatiam
        whatiam.keyboardType = .emailAddress
        whatiam.returnKeyType = .done
        whatiam.autocorrectionType = .no
        //        whatiam.becomeFirstResponder()
        
        
        wordCountLabel.frame = CGRect(x:screenWidth/1.1, y:0, width:screenWidth/5, height:contentview1.frame.height/2.8)
        wordCountLabel.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
        contentview1.addSubview(wordCountLabel)
        
        contentview1.addSubview(whatiam)
        self.view.addSubview(contentview1)
        
    }
    //    CGRect(x:-10, y:screenWidth/1.29, width:screenWidth*2, height:screenWidth/4)
    func setupmembercoin(){
        let contentview3 = UIView()
        contentview3.frame = CGRect(x:-10, y:screenWidth/1.29 + screenWidth/4 + 70, width:screenWidth*2, height:screenWidth/10)
        contentview3.layer.borderColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.6).cgColor
        contentview3.layer.borderWidth = 0.4
        let membercoin = UILabel()
        membercoin.frame = CGRect(x:screenWidth/14, y:0, width:screenWidth/4.9, height:contentview3.frame.height)
        membercoin.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        membercoin.text = "Tier1"
        membercoin.textColor = .white
        contentview3.addSubview(membercoin)
        self.view.addSubview(contentview3)
        
        membercoin2.frame = CGRect(x:screenWidth/3.4 + screenWidth/1.8, y:0, width:screenWidth/4.9, height:contentview3.frame.height)
        membercoin2.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        membercoin2.text = "coin/円"
        membercoin2.textColor = .white
        contentview3.addSubview(membercoin2)
        self.view.addSubview(contentview3)
        
        
        coinfield.frame = CGRect(x:screenWidth/3.4, y:0, width:screenWidth/1.9, height:contentview3.frame.height)
        coinfield.delegate = self
        coinfield.textColor = .white
        coinfield.autocorrectionType = .no
        coinfield.text = "\(commonmembercoin[0])"
        coinfield.keyboardType = UIKeyboardType.numberPad
        coinfield.backgroundColor = mainColor
        coinfield.returnKeyType = .done
        coinfield.textAlignment = .left
        //        coinfield.rightViewMode = UITextField.ViewMode.always
        coinfield.autocorrectionType = .no
        coinfield.attributedPlaceholder = NSAttributedString(
            string: "会員期間Tier1のコイン",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray]
        )
        contentview3.addSubview(coinfield)
        
        let contentview4 = UIView()
        contentview4.frame = CGRect(x:-10, y:screenWidth/1.29 + screenWidth/4 + 70 + screenWidth/10, width:screenWidth*2, height:screenWidth/10)
        contentview4.layer.borderColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.6).cgColor
        contentview4.layer.borderWidth = 0.4
        let membercoin3 = UILabel()
        membercoin3.frame = CGRect(x:screenWidth/14, y:0, width:screenWidth/4.9, height:contentview4.frame.height)
        membercoin3.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        membercoin3.text = "Tier2"
        membercoin3.textColor = .white
        contentview4.addSubview(membercoin3)
        self.view.addSubview(contentview4)
        
        membercoin4.frame = CGRect(x:screenWidth/3.4 + screenWidth/1.8, y:0, width:screenWidth/4.9, height:contentview4.frame.height)
        membercoin4.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        membercoin4.text = "coin/円"
        membercoin4.textColor = .white
        contentview4.addSubview(membercoin4)
        self.view.addSubview(contentview4)
        
        
        coinfield2.frame = CGRect(x:screenWidth/3.4, y:0, width:screenWidth/1.9, height:contentview4.frame.height)
        coinfield2.delegate = self
        coinfield2.textColor = .white
        coinfield2.autocorrectionType = .no
        coinfield2.text = "\(commonmembercoin[1])"
        coinfield2.keyboardType = UIKeyboardType.numberPad
        coinfield2.backgroundColor = mainColor
        coinfield2.textAlignment = .left
        coinfield2.returnKeyType = .done
        coinfield2.autocorrectionType = .no
        coinfield2.attributedPlaceholder = NSAttributedString(
            string: "会員期間Tier2のコイン",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray]
        )
        contentview4.addSubview(coinfield2)
        
        let contentview5 = UIView()
        contentview5.frame = CGRect(x:-10, y:screenWidth/1.29 + screenWidth/4 + 70 + screenWidth/10*2, width:screenWidth*2, height:screenWidth/10)
        contentview5.layer.borderColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.6).cgColor
        contentview5.layer.borderWidth = 0.4
        let membercoin5 = UILabel()
        membercoin5.frame = CGRect(x:screenWidth/14, y:0, width:screenWidth/4.9, height:contentview5.frame.height)
        membercoin5.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        membercoin5.text = "Tier3"
        membercoin5.textColor = .white
        contentview5.addSubview(membercoin5)
        self.view.addSubview(contentview5)
        
        membercoin6.frame = CGRect(x:screenWidth/3.4 + screenWidth/1.8, y:0, width:screenWidth/4.9, height:contentview5.frame.height)
        membercoin6.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        membercoin6.text = "coin/円"
        membercoin6.textColor = .white
        contentview5.addSubview(membercoin6)
        self.view.addSubview(contentview5)
        
        
        coinfield3.frame = CGRect(x:screenWidth/3.4, y:0, width:screenWidth/1.9, height:contentview5.frame.height)
        coinfield3.delegate = self
        coinfield3.textColor = .white
        coinfield3.autocorrectionType = .no
        coinfield3.text = "\(commonmembercoin[2])"
        coinfield3.keyboardType = UIKeyboardType.numberPad
        coinfield3.backgroundColor = mainColor
        coinfield3.textAlignment = .left
        coinfield3.returnKeyType = .done
        coinfield3.autocorrectionType = .no
        coinfield3.attributedPlaceholder = NSAttributedString(
            string: "会員期間Tier3のコイン",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray]
        )
        contentview5.addSubview(coinfield3)
    }
    
    
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    
    func setupfirebaseimage(){
        self.profilebutton.setImage(commonprofileimage, for: .normal)
        self.profilebutton.imageView?.contentMode = .scaleAspectFit
        self.profilebutton.contentHorizontalAlignment = .fill
        self.profilebutton.contentVerticalAlignment = .fill
        self.profilebutton.layer.cornerRadius = CGFloat(self.imagesize / 2)
        self.profilebutton.clipsToBounds = true
        self.personimage.removeFromSuperview()
    }
    
    
    
    
    fileprivate func upload(){
        
        
        if self.editname.text == nil || self.editname.text! == ""{
            showAlert(title: "情報", message: "名前が入力されていません。", viewController: self){
                
            }
            return
        }
        
        if self.coinfield.text == nil || self.coinfield.text! == "" || self.coinfield2.text == nil || self.coinfield2.text! == "" || self.coinfield3.text == nil || self.coinfield3.text! == ""{
            showAlert(title: "情報", message: "会員費が入力されていません。", viewController: self){
                
            }
            return
        }else if (Int(self.coinfield.text!) == nil || Int(self.coinfield2.text!) == nil || Int(self.coinfield3.text!) == nil){
            showAlert(title: "情報", message: "会員費は数値のみです", viewController: self){
                
            }
            return
        }else if (Int(self.coinfield.text!)! < 100 || Int(self.coinfield2.text!)! < 100 || Int(self.coinfield3.text!)! < 100){
            showAlert(title: "情報", message: "会員費は100円以上のみ可能です。", viewController: self){
                
            }
            return
        }
        
        
        
        if self.coinfield2.text == nil{
            self.coinfield2.text! = "0"
        }else if (Int(self.coinfield2.text!) == nil){
            self.coinfield2.text! = "0"
        }
        if self.coinfield3.text == nil{
            self.coinfield3.text! = "0"
        }else if (Int(self.coinfield3.text!) == nil){
            self.coinfield3.text! = "0"
        }
        
        let db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid)
        let date0 = NSDate()
        let currentTimeStampInSecond = UInt64(floor(date0.timeIntervalSince1970 * 1000))
        let storage = Storage.storage()
        let reference = storage.reference()
        let uname = Auth.auth().currentUser?.uid
        let path = "images/\(String(describing: uname))/profile.png"
        let imageRef = reference.child(path)
        let imageRefdelete = reference.child(commonprofileimagepath)
        if let trueimage = profilebutton.imageView?.image{
            let imageData:Int = NSData(data: trueimage.jpegData(compressionQuality: 1)!).count
            //※画像のデータサイズをKBで表示。
            let dataToKB = Double(imageData) / 1000.0
            var data = profilebutton.imageView?.image?.jpegData(compressionQuality: 1)
            if dataToKB > 500{
                let resizedPicture: UIImage = (profilebutton.imageView?.image?.resize(targetSize: CGSize(width: (profilebutton.imageView?.image?.size.width)! / 10, height: (profilebutton.imageView?.image?.size.height)! / 10)))!
                data = resizedPicture.jpegData(compressionQuality: 0.25)
            }
            let uploadTask = imageRef.putData(data!)
            commonprofileimage = UIImage(data: data!)!
            
            var downloadURL = ""
            uploadTask.observe(.success) { _ in
                commonprofileimagepath = path
                imageRef.downloadURL { url, error in
                    if let url = url {
                        downloadURL = url.absoluteString
                        db.updateData(["imageurl":downloadURL,"profileimagepath":path])
                        
                    }
                }
            }
            uploadTask.observe(.failure) { snapshot in
                self.showAlert(title: "情報", message: "画像のアップロードに失敗しました", viewController: self){
                }
                if let message = snapshot.error?.localizedDescription {
                    print(message)
                }
            }
        }
        
        if self.whatiam.text == nil{
            self.whatiam.text! = ""
        }
        let postmembercoin = [Int(self.coinfield.text!)!,Int(self.coinfield2.text!)!,Int(self.coinfield3.text!)!]
        commonwhatiam = whatiamtext
        commonprofileusername = editnametext
        commonmembercoin = postmembercoin
        db.updateData(["whatiam" : whatiamtext,"name" : editnametext,"match" : setString(editnametext),
                       "membercoin":postmembercoin]) { [self] error in
            if let error = error {
                showAlert(title: "情報", message: "アップロードに失敗しました", viewController: self){
                    return
                }
            } else {
                self.dismiss(animated: true, completion: nil)
//
//                // 更新が完了したら画面を閉じるなどの処理を行います
//                DispatchQueue.main.async {
//                    self.dismiss(animated: true, completion: nil)
//                }
            }
        }
        
        
    }
    
    func showAlert(title: String, message: String, viewController: UIViewController, completion: (() -> Void)? = nil) {
        // UIAlertControllerのインスタンス化
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        
        // OKボタンの作成
        let defaultAction = UIAlertAction(title: "OK", style: .default) { action in
            completion?() // 渡された処理を実行
        }
        
        // アラートにOKボタンを追加
        alertController.addAction(defaultAction)
        
        // アラートの表示
        present(alertController, animated: true, completion: nil)
    }

    
    
    func setString(_ str2: String) -> [String] {
        var str: [String] = [str2]
        let str3 = str2.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "　", with: "")
        let num = str3.count
        if(num > 3){
            for i in 3...num {
                for j in 0...num - i {
                    let subs = (str3 as NSString).substring(with: NSRange(location: j, length: i))
                    str.append(subs)
                }
            }
        }
        return str
    }

    
    
    func setupnavigationbar(){
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "キャンセル", style: .done, target: self, action: #selector(backhome(_:)))
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "完了", style: .done, target: self, action: #selector(completion(_:)))
    }
    
    
    func setupimage(){
        personimage.frame = CGRect(x: 0, y: 0, width: imagesize - 10, height: imagesize - 10)
        
        //        profilebutton.setImage(personimage, for: .normal)
        personimage.center = CGPoint(x:imagesize/2, y:imagesize/2)
        profilebutton.addSubview(personimage)
        profilebutton.imageView?.contentMode = .center
        profilebutton.contentHorizontalAlignment = .fill
        profilebutton.contentVerticalAlignment = .fill
        profilebutton.frame = CGRect(x: Int(screenWidth)/2 - imagesize/2, y: Int(screenWidth)/4, width: imagesize, height: imagesize)
        profilebutton.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.6)
        profilebutton.tintColor = UIColor(red: 1, green: 1, blue: 1, alpha: 0.6)
        profilebutton.layer.borderColor = UIColor(red: 1, green: 1, blue: 1, alpha:
                                                    0.7).cgColor
        profilebutton.layer.cornerRadius = CGFloat(imagesize / 2)
        profilebutton.addTarget(self,
                                action: #selector(presentCropViewButton(_:)),
                                for: UIControl.Event.touchUpInside)
    }
    
    
    @IBAction func presentCropViewButton(_ sender: UIButton) {
        
        setImagePicker()
    }
    
    func setImagePicker(){
        
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.mediaTypes = ["public.image"]
        picker.delegate = self
        present(picker, animated: true, completion: nil)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        guard let pickerImage = (info[UIImagePickerController.InfoKey.originalImage] as? UIImage) else { return }
        
        //CropViewControllerを初期化する。pickerImageを指定する。
        let cropController = CropViewController(croppingStyle: .circular, image: pickerImage)
        
        cropController.delegate = self
        
        //AspectRatioのサイズをimageViewのサイズに合わせる。
        cropController.customAspectRatio = profilebutton.frame.size
        
        //今回は使わない、余計なボタン等を非表示にする。
        cropController.aspectRatioPickerButtonHidden = true
        cropController.resetAspectRatioEnabled = false
        cropController.rotateButtonsHidden = true
        
        //cropBoxのサイズを固定する。
        cropController.cropView.cropBoxResizeEnabled = false
        
        //pickerを閉じたら、cropControllerを表示する。
        picker.dismiss(animated: true) {
            
            self.present(cropController, animated: true, completion: nil)
        }
    }
    
    @objc func cropViewController(_ cropViewController: CropViewController, didCropToCircularImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
        //トリミング編集が終えたら、呼び出される。
        updateImageViewWithImage(image, fromCropViewController: cropViewController)
    }
    
    func updateImageViewWithImage(_ image: UIImage, fromCropViewController cropViewController: CropViewController) {
        //トリミングした画像をimageViewのimageに代入する。
        profilebutton.setImage(image, for: .normal)
        profilebutton.layer.cornerRadius = CGFloat(imagesize / 2)
        profilebutton.imageView?.contentMode = .scaleAspectFit
        profilebutton.contentHorizontalAlignment = .fill
        profilebutton.contentVerticalAlignment = .fill
        self.personimage.removeFromSuperview()
        
        cropViewController.dismiss(animated: true, completion: nil)
    }
    
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.view.endEditing(true)
    }
    
    
    
}

extension UIImage {
    
    func resize(targetSize: CGSize) -> UIImage {
        return UIGraphicsImageRenderer(size:targetSize).image { _ in
            self.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
    
}


extension editViewController: UITextViewDelegate {
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let existingLines = textView.text.components(separatedBy: .newlines)//既に存在する改行数
        let newLines = text.components(separatedBy: .newlines)//新規改行数
        let linesAfterChange = existingLines.count + newLines.count - 1 //最終改行数。-1は編集したら必ず1改行としてカウントされるから。
        return linesAfterChange <= 4 && textView.text.count + (text.count - range.length) <= maxWordCount
    }
    
    func textViewDidChange(_ textView: UITextView) {
        guard let whatiam = self.whatiam.text else { return }
        whatiamtext = whatiam
        let existingLines = textView.text.components(separatedBy: .newlines)//既に存在する改行数
        if existingLines.count <= 4 {
            self.wordCountLabel.text = "\(maxWordCount - textView.text.count)"
        }
    }
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.text == placeholder {
            textView.text = nil
            textView.textColor = .white
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.textColor = .darkGray
            textView.text = placeholder
        }
    }
    
}


extension editViewController: UITextFieldDelegate {
    
    func textFieldDidChangeSelection(_ textField: UITextField) {
        
        guard let editname = self.editname.text else { return }
        editnametext = editname
        if editname.count > 20 {
            // 最大文字数超えた場合は切り捨て
            self.editname.text! = String(editname.prefix(20))
        }
        
        
        
        
        // 文字列から全角半角スペースを取り除く
        //        passwordTextField.text = password.removingWhiteSpace()
    }
}

class PaddedTextField: UITextField {
    
    // パディングを設定
    let padding = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 8)
    
    override func textRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.inset(by: padding)
    }
    
    override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.inset(by: padding)
    }
    
    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.inset(by: padding)
    }
    
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        // パディングを含む領域がタップされた場合にもタップイベントを受け付ける
        let hitFrame = bounds.inset(by: padding)
        return hitFrame.contains(point)
    }
}
