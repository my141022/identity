//
//  Postvideoviewcontroller.swift
//  identity
//
//  Created by 森脇悠太 on 2022/09/01.
//

import UIKit
import AVKit
import DKImagePickerController
import Photos
import PhotosUI
import Firebase
import FirebaseAuth
import FirebaseFirestore
import PKHUD
import Foundation
import FirebaseStorage
import Network
import Kronos
import CropViewController






class Postvideoviewcontroller: UIViewController,UIScrollViewDelegate,UIGestureRecognizerDelegate,PHPickerViewControllerDelegate, CropViewControllerDelegate, UITextFieldDelegate  {
    
    var maxWordCount: Int = 50 //最大文字数
    var wordCountLabel = UILabel()
    let placeholder = "タイトルを入力"
    let pickerimage = UIImageView()
    let postscrollview = UIScrollView()
    let mainscrollview = UIScrollView()
    let CommitBtn = UIButton(frame:CGRect.init(x: screenWidth/3 - 25, y: 0, width: 50, height: 50))
    let CommitBtn2 = UIButton(frame:CGRect.init(x: screenWidth/3*2 - 25, y: 0, width: 50, height: 50))
    var num = 0
    let imagediff = screenWidth*0.05
    var textviewheight = screenWidth*0.05
    var fitssize : CGSize!
    var asset : AVURLAsset!
    var playerItem : AVPlayerItem!
    var videoPlayer = AVPlayer()
    let posttext = UITextView()
    let coinfield = UITextField()
    var image = UIImage()
    var image2 = UIImage()
    let capturingTime: CMTime =  CMTimeMake(value: 0, timescale: 1)
    var imageGenerator: AVAssetImageGenerator!
    var cgImage: CGImage!
    var pathString = ""
    var newurl : URL!
    let grobalsemaphore = DispatchSemaphore(value: 0)
    var imageView = UIImageView()
    let thumbnaillabel = UILabel()
    let videolabel = UILabel()
    var videosetter = 0
    var thumbnailsetter = 0
    let plusview = UIImageView()
    let plusview2 = UIImageView()
    var ActivityIndicator: UIActivityIndicatorView!
    let membercoin = UILabel()
    let membercoin2 = UILabel()

    
    enum Picker{
        case thumbnail
        case video
    }
    var picked : Picker!
    
//    enum Seter{
//        case image
//        case video
//        case no
//    }
//    var seter : Seter!
    
    
    
    override func viewDidLoad() {
        
        if #available(iOS 15.0, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            // NavigationBarの背景色の設定
            appearance.backgroundColor = mainColor
            // NavigationBarのタイトルの文字色の設定
            appearance.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
            self.navigationController?.navigationBar.standardAppearance = appearance
            self.navigationController?.navigationBar.scrollEdgeAppearance = appearance
        }
        
        super.viewDidLoad()
        let audioSession: AVAudioSession = AVAudioSession.sharedInstance()
        try! audioSession.setCategory(AVAudioSession.Category.playback)
        view.backgroundColor = mainColor
        setupnavigationbar()
        setupmainscrollview()
        setupposttext()
        setupscrollview()
        setupthumbnaillabel()
        setupthumbnail()
        setupvideolabel()
        setupcointtext()
        setuploadanimation()
        
        
        
    }
    
    
    
    
    
    @objc func setupimagephpicker(){
            self.view.endEditing(true)
            picked = .thumbnail
            var configuration = PHPickerConfiguration()
            configuration.selectionLimit = 1 // 選択上限。0にすると無制限に。
            configuration.filter = .images // 取得できるメディアの種類。
//            configuration.preferredAssetRepresentationMode = .compatible

            // configuration.filter = .any([.videos,livePhotos]) // 複数種類メディア
            let picker = PHPickerViewController(configuration: configuration)
            picker.delegate = self
            present(picker, animated: true)
    }
    
    @objc func setupmoviephpicker(){
            self.view.endEditing(true)
            picked = .video
            var configuration = PHPickerConfiguration()
//            configuration.preferredAssetRepresentationMode = .compatible
            configuration.selectionLimit = 1
            configuration.preferredAssetRepresentationMode = .current

            configuration.filter = .videos // 取得できるメディアの種類。
            let picker = PHPickerViewController(configuration: configuration)
            picker.delegate = self
            present(picker, animated: true)
    }
    
    
    func setuploadanimation(){
        self.ActivityIndicator = UIActivityIndicatorView()
        self.ActivityIndicator.frame = CGRect(x: postscrollview.frame.size.width/2 - screenWidth/20, y: postscrollview.frame.size.height/2 - screenWidth/20, width: screenWidth/10, height: screenWidth/10)
        self.ActivityIndicator.color = .white
        self.postscrollview.addSubview(ActivityIndicator)
    }
    
    
    func setupposttext(){
        
        posttext.frame = CGRect(x:screenWidth/15, y:screenWidth/7, width: screenWidth*13/15, height: screenWidth * 0.1)
        posttext.font = UIFont.systemFont(ofSize: screenWidth * 0.05)
        posttext.delegate = self
        posttext.autocorrectionType = .yes
        posttext.keyboardType = .default
        posttext.returnKeyType = .default
        posttext.autocorrectionType = .no
//        posttext.becomeFirstResponder()
        posttext.backgroundColor = mainColor
        
        
//        let Custombar = UIView(frame: CGRect.init(x: 0, y: 0, width: screenWidth, height: 50))
//        Custombar.backgroundColor = mainColor
//        
//        CommitBtn.setImage(UIImage(systemName: "camera"), for: .normal)
//        CommitBtn.addTarget(self, action:#selector(setupimagephpicker), for: .touchUpInside)
//        Custombar.addSubview(CommitBtn)
//        
//        CommitBtn2.setImage(UIImage(systemName: "play.rectangle"), for: .normal)
//        CommitBtn2.addTarget(self, action:#selector(setupmoviephpicker), for: .touchUpInside)
//        Custombar.addSubview(CommitBtn2)
//        posttext.inputAccessoryView = Custombar
        posttext.delegate = self
        mainscrollview.addSubview(posttext)
        
        wordCountLabel.frame = CGRect(x:screenWidth/1.1, y:screenWidth/7, width: screenWidth/10, height: screenHeight/25)
        wordCountLabel.textColor = UIColor(red: 200/255, green: 200/255, blue: 200/255, alpha: 0.9)
        wordCountLabel.text = String(maxWordCount)
        posttext.text = placeholder
        posttext.textColor = .darkGray
        wordCountLabel.backgroundColor = mainColor
        mainscrollview.addSubview(wordCountLabel)
        
    }
    
    func setupthumbnaillabel(){
        thumbnaillabel.text = "サムネイルを選択"
        thumbnaillabel.frame = CGRect(x:screenWidth/15, y:screenWidth/7 + screenWidth*0.05 + 20, width: screenWidth*13/15, height: 20)
        thumbnaillabel.font = UIFont.systemFont(ofSize: screenWidth * 0.05)
        thumbnaillabel.backgroundColor = mainColor
        mainscrollview.addSubview(thumbnaillabel)
    }
    
    func setupthumbnail(){
        imageView = UIImageView(frame: CGRect(x:screenWidth/15, y:screenWidth/7 + screenWidth*0.05 + 40, width: screenWidth*13/15, height: screenWidth*13/15/16*9))
        imageView.backgroundColor = UIColor(red: 220/255, green: 220/255, blue: 220/255, alpha: 1)
        imageView.layer.cornerRadius = imageView.frame.size.width * 0.01
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(setupimagephpicker))
        tap.delegate = self
        tap.numberOfTapsRequired = 1
        imageView.addGestureRecognizer(tap)
        self.mainscrollview.addSubview(imageView)
        plusview2.image = UIImage(systemName: "plus.circle")
        plusview2.frame = CGRect(x: imageView.frame.size.width/2 - screenWidth/20, y: imageView.frame.size.height/2 - screenWidth/20, width: screenWidth/10, height: screenWidth/10)
        imageView.addSubview(plusview2)
        plusview2.tintColor = UIColor(.white)
    }
    
    func setupvideolabel(){
        videolabel.text = "動画を選択"
        videolabel.frame = CGRect(x:screenWidth/15, y:screenWidth/7 + screenWidth*0.05 + screenWidth*13/15/16*9 + 50, width: screenWidth*13/15, height: 20)
        videolabel.font = UIFont.systemFont(ofSize: screenWidth * 0.05)
        videolabel.backgroundColor = mainColor
        mainscrollview.addSubview(videolabel)
    }
    
    
    func setupscrollview(){
        postscrollview.frame = CGRect(x:screenWidth/15, y:screenWidth/7 + screenWidth*0.05 + screenWidth*13/15/16*9 + 70, width: screenWidth*13/15, height: screenHeight/3)
        postscrollview.backgroundColor = UIColor(red: 220/255, green: 220/255, blue: 220/255, alpha: 1)
        postscrollview.delegate = self
        postscrollview.isPagingEnabled = true
        postscrollview.showsHorizontalScrollIndicator = false
        mainscrollview.addSubview(postscrollview)
        let tap = UITapGestureRecognizer(target: self, action: #selector(setupmoviephpicker))
        tap.delegate = self
        tap.numberOfTapsRequired = 1
        postscrollview.addGestureRecognizer(tap)
        plusview.image = UIImage(systemName: "plus.circle")
        plusview.frame = CGRect(x: postscrollview.frame.size.width/2 - screenWidth/20, y: postscrollview.frame.size.height/2 - screenWidth/20, width: screenWidth/10, height: screenWidth/10)
        postscrollview.addSubview(plusview)
        plusview.tintColor = UIColor(.white)
    }
    
    func setupmainscrollview(){
        mainscrollview.frame = CGRect(x:0, y:0, width: screenWidth, height: screenHeight)
        mainscrollview.contentSize = CGSize(width: screenWidth, height:screenHeight*2.0)
        mainscrollview.backgroundColor = mainColor
        mainscrollview.delegate = self
        mainscrollview.showsHorizontalScrollIndicator = false
        self.view.addSubview(mainscrollview)
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.keyboardhide))
        tap.delegate = self
        tap.numberOfTapsRequired = 1
        mainscrollview.addGestureRecognizer(tap)
    }
    
    func setupcointtext(){
        
        membercoin.frame = CGRect(x:screenWidth/14, y:screenWidth/7 + screenWidth*0.05 + screenWidth*13/15/16*9 + 100 + screenHeight/3, width:screenWidth/2.8, height:screenWidth/10)
        membercoin.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        membercoin.text = "購入に必要なコイン:"
        membercoin.textColor = .white
        self.mainscrollview.addSubview(membercoin)
        
        membercoin2.frame = CGRect(x:screenWidth/3.4 + screenWidth/1.8, y:screenWidth/7 + screenWidth*0.05 + screenWidth*13/15/16*9 + 100 + screenHeight/3, width:screenWidth/8, height:screenWidth/10)
        membercoin2.font = UIFont.systemFont(ofSize: screenWidth * 0.04)
        membercoin2.text = "coin"
        membercoin2.textColor = .white
        self.mainscrollview.addSubview(membercoin2)
        
        coinfield.frame = CGRect(x:screenWidth/2.3, y:screenWidth/7 + screenWidth*0.05 + screenWidth*13/15/16*9 + 100 + screenHeight/3 , width: screenWidth/2.9, height: screenWidth/10)
        coinfield.delegate = self
        coinfield.textColor = .white
        coinfield.autocorrectionType = .no
        coinfield.text = "0"
        coinfield.keyboardType = UIKeyboardType.numberPad
        coinfield.backgroundColor = mainColor
        coinfield.returnKeyType = .done
        coinfield.textAlignment = .left
        //        coinfield.rightViewMode = UITextField.ViewMode.always
        coinfield.autocorrectionType = .no
        coinfield.attributedPlaceholder = NSAttributedString(
            string: "コインを入力",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray]
        )
        self.mainscrollview.addSubview(coinfield)
//        coinfield.backgroundColor = .red
    }
    
    
    @objc func backhome(_ sender : Any) {
        
        self.dismiss(animated: true, completion: nil)
    }
    
    @objc func finishpost(){
            let alert: UIAlertController = UIAlertController(title: "選択", message: "どこに投稿しますか？", preferredStyle: UIAlertController.Style.alert)
            
        let defaultAction1: UIAlertAction = UIAlertAction(title: "一般公開", style: UIAlertAction.Style.default, handler:{ [self] (action: UIAlertAction!) -> Void in
                self.posttextmovie(k:0)
            })
            
        let defaultAction2: UIAlertAction = UIAlertAction(title: "会員のみ", style: UIAlertAction.Style.default, handler:{ [self] (action: UIAlertAction!) -> Void in
                self.posttextmovie(k:1)
            })
            
            let cancelAction: UIAlertAction = UIAlertAction(title: "キャンセル", style: UIAlertAction.Style.cancel, handler:{ (action: UIAlertAction!) -> Void in
            })
            
            alert.addAction(cancelAction)
            alert.addAction(defaultAction1)
            alert.addAction(defaultAction2)
            
            present(alert, animated: true, completion: nil)
        
       
    }
    
    
    
    @objc func govideo(){
        self.playerItem = AVPlayerItem(asset: (self.asset)!)
        self.videoPlayer = AVPlayer(playerItem: self.playerItem)
        let playerView = AVPlayerViewController()
        playerView.player = self.videoPlayer
        //                    let audioSession = AVAudioSession.sharedInstance()
        //                    try audioSession.setCategory(.playback)
        self.present(playerView, animated: true)
    }
    
       
    @objc func tapView(_ sender : UITapGestureRecognizer) {
        removeAllSubviews(parentView: postscrollview)
        self.videosetter = 0
        
    }
    
    @objc func tapView2(_ sender : UITapGestureRecognizer) {
        let subviews = imageView.subviews
        for subview in subviews {
            subview.removeFromSuperview()
        }
        imageView.addSubview(plusview2)
        self.thumbnailsetter = 0
        
    }
    
    
    func setupnavigationbar(){
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "キャンセル", style: .done, target: self, action: #selector(backhome(_:)))
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "投稿", style: .done, target: self, action: #selector(finishpost))
        
        
        self.navigationController?.navigationBar.barTintColor = mainColor
        self.navigationController?.navigationBar.isTranslucent = false
        let navBarTitleView = UIView(frame: CGRect(x: 0, y: 0, width: screenWidth, height: 50))
        navBarTitleView.backgroundColor = mainColor
        self.navigationItem.titleView = navBarTitleView
    }
    
    func removeAllSubviews(parentView: UIScrollView){
        DispatchQueue.main.async{ [self] in
            let subviews = parentView.subviews
            for subview in subviews {
                subview.removeFromSuperview()
            }
            postscrollview.addSubview(plusview)
        }
    }
    
    
    
    func cantalart(){
        let alert = UIAlertController(title: "エラー", message: "投稿できませんでした", preferredStyle: .alert)
        //ここから追加
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
//            self.dismiss(animated: true, completion: nil)
        }
        alert.addAction(ok)
        //ここまで追加
        present(alert, animated: true, completion: nil)
    }
    
    func cantalart2(){
        let alert = UIAlertController(title: "エラー", message: "サムネイルと動画を選択してください", preferredStyle: .alert)
        //ここから追加
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
//            self.dismiss(animated: true, completion: nil)
        }
        alert.addAction(ok)
        //ここまで追加
        present(alert, animated: true, completion: nil)
    }
    
    func cantalart4(){
        let alert = UIAlertController(title: "エラー", message: "コインは数値のみです", preferredStyle: .alert)
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
        }
        alert.addAction(ok)
        present(alert, animated: true, completion: nil)
    }
    
    func isNonNegativeInteger(_ input: String) -> Bool {
        if let number = Int(input), number >= 0 {
            return true
        } else {
            return false
        }
    }
    
    func finish(){
        let alert = UIAlertController(title: "情報", message: "投稿が完了しました", preferredStyle: .alert)
        //ここから追加
        let ok = UIAlertAction(title: "OK", style: .default) { (action) in
            self.dismiss(animated: true, completion: nil)
        }
        alert.addAction(ok)
        //ここまで追加
        present(alert, animated: true, completion: nil)
    }
    
    
//    func posttextimage(k : Int){
//        var postdata : [String : Any] = [:]
//        let monitor = NWPathMonitor()
//        let queue = DispatchQueue(label: "com.sample")
//        
//        monitor.pathUpdateHandler = { path in
//            if path.status == .satisfied {
//            } else {
//                DispatchQueue.main.sync {
//                    self.cantalart()
//                    //                    return
//                }
//            }
//        }
//        monitor.start(queue: queue)
//        
//        var db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("posts").document()
//        
//        if(k == 1){
//            db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("composts").document()
//        }
//        
//        print("7")
//        if(self.wordCountLabel.text == "\(maxWordCount)"){
////            if(self.images.count == 0){
////                self.cantalart()
////                return
////            }
//            self.posttext.text! = ""
//        }
//        Clock.sync(completion:  { [self] now, offset in
//            let currentTimeStampInSecond = Int64(floor(now!.timeIntervalSince1970 * 1000*(-1)))
//        let storage = Storage.storage()
//        let reference = storage.reference()
////        if(images.count != 0){
////            postdata["posttext"] = self.posttext.text!
////            postdata["time"] = currentTimeStampInSecond
////            postdata["uid"] = Auth.auth().currentUser!.uid
////        }
//        var n = 0
////        for i in  0 ..< (images.count){
////            print("1")
////            let path = "\(String(Auth.auth().currentUser!.uid))/post/\(currentTimeStampInSecond)/\(i).png"
////            let imageRef = reference.child(path)
////            let resizedPicture: UIImage = (images[i].resize(targetSize: CGSize(width: (images[i].size.width) / 5, height: (images[i].size.height) / 5)))
////            let data = resizedPicture.jpegData(compressionQuality: 0.5)
////            
////            let uploadTask = imageRef.putData(data!)
////            uploadTask.observe(.success) { _ in
////                print("2")
////                imageRef.downloadURL { [self] url, error in
////                    print("3")
////                    if let url = url {
////                        print("4")
////                        let downloadURL = url.absoluteString
////                        print("i:",i)
////                        postdata["imageurl\(i)"] = downloadURL
////                        n = n + 1
////                        if(n == images.count){
////                            db.setData(postdata)
////                        }
////                            
////                    }
////                    
////                }
////            }
////            uploadTask.observe(.failure) { snapshot in
////                print("失敗　　　　　　　　　　　　　　　　　　　　")
////                //                self.backhome(self)
////                self.cantalart()
////                //                if let message = snapshot.error?.localizedDescription {
////                //                 print(message)
////                //                }
////            }
////            
////            if(i+1 == images.count){
////                backhome(self)
////            }
////        }
////        if(images.count == 0){
////            db.setData(["posttext" : self.posttext.text!,
////                        "time" : currentTimeStampInSecond,
////                        "uid" : Auth.auth().currentUser!.uid]){ error in
////                if error != nil {
////                    self.cantalart()
////                    return
////                }
////            }
////            backhome(self)
////        }
//        })
//        
//    }
    
    
    
    
    func posttextmovie(k : Int){
        var n = 0
        var postdata : [String : Any] = [:]
        if((self.videosetter * self.thumbnailsetter) == 0){
            self.cantalart2()
            return
        }
        
        if(!isNonNegativeInteger(coinfield.text ?? "0")){
            self.cantalart4()
            return
        }else{
            if let num = coinfield.text{
                postdata["coin"] = Int(num)
            }
        }
        
        dismiss(animated: true)
        let monitor = NWPathMonitor()
        let queue = DispatchQueue(label: "com.sample")
        
        monitor.pathUpdateHandler = { path in
            if path.status == .satisfied {
            } else {
                storyboardclass.cantalart()
                return
                
            }
        }
        
        
        monitor.start(queue: queue)
        
        var db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("movie").document()
        var dbhome = Firestore.firestore().collection("home").document(db.documentID)
        postdata["release"] = "general"
        if(k == 1){
           db = Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("commovie").document()
            postdata["release"] = "member"
        }
        if(self.wordCountLabel.text == "\(maxWordCount)"){
            self.posttext.text! = ""
        }
        Clock.sync(completion:  { [self] now, offset in
            if let now = now{
//                compressVideo(inputURL: self.newurl) { [self]compressedURL in
//                    guard let compressedURL = compressedURL else {
//                        return
//                    }
                uploadmovie(k:k,now:now,url:self.newurl){ movieurl in
                        if let movieurl = movieurl{
                            postdata["posttext"] = self.posttext.text!
                            postdata["date"] = Timestamp(date: now)
                            postdata["uid"] = Auth.auth().currentUser!.uid
                            postdata["movieurl"] = movieurl
                            postdata["likes"] = 0
                            postdata["comment"] = 0
                            postdata["interested"] = []
                            postdata["canapp"] = "canapp"
                            postdata["type"] = "video"
                            postdata["score"] = 0
                            postdata["impression"] = 0
                            postdata["bought"] = 0
                            n = n + 1
                            if(n == 2){
                                db.setData(postdata){ [self] error in
                                    if error != nil {
                                        storyboardclass.cantalart()
                                        return
                                    }else{
                                        addpostnum(k: k)
                                        if(k==0){
                                            dbhome.setData(postdata){ error in
                                                if error != nil {
                                                    storyboardclass.cantalart()
                                                    return
                                                }else{
                                                    storyboardclass.finish()
                                                    return
                                                }
                                            }
                                        }else{
                                            storyboardclass.finish()
                                            return
                                        }
                                    }
                                }
                            }
                            
                        }else{
                            storyboardclass.cantalart()
                            return
                        }
                    }
//                }
            }
        })
        
        Clock.sync(completion:  { [self] now, offset in
            let currentTimeStampInSecond = Int64(floor(now!.timeIntervalSince1970 * 1000*(-1)))
            var path = ""
            if(k==0){
                path = "\(String(Auth.auth().currentUser!.uid))/thumbnail/\(currentTimeStampInSecond)/0.png"
            }else if(k==1){
                path = "\(String(Auth.auth().currentUser!.uid))/comthumbnail/\(currentTimeStampInSecond)/0.png"
            }
            let storage = Storage.storage()
            let reference = storage.reference()
            let imageRef = reference.child(path)
            let resizedPicture: UIImage = (image2.resize(targetSize: CGSize(width: (image2.size.width) / 3, height: (image2.size.height) / 3)))
            let data = resizedPicture.jpegData(compressionQuality: 0.5)
            if let data = data{
                let uploadTask = imageRef.putData(data)
                
                uploadTask.observe(.success) { _ in
                    imageRef.downloadURL {  url, error in
                        if let url = url {
                            let downloadURL = url.absoluteString
                            postdata["thumbnail"] = downloadURL
                            n = n + 1
                            if(n == 2){
                                db.setData(postdata){ [self] error in
                                    if error != nil {
                                        storyboardclass.cantalart()
                                        return
                                    }else{
                                        addpostnum(k: k)
                                        if(k==0){
                                            dbhome.setData(postdata){ error in
                                                if error != nil {
                                                    storyboardclass.cantalart()
                                                    return
                                                }else{
                                                    storyboardclass.finish()
                                                    return
                                                }
                                            }
//                                            posttofollower(postdata)
                                        }else{
                                            storyboardclass.finish()
                                            return
                                        }
                                    }
                                }

                            }
                            
                            
                        }
                        
                    }
                }
                uploadTask.observe(.failure) { snapshot in
                    storyboardclass.cantalart()
                    return
                }
            }else{
                storyboardclass.cantalart()
                return
            }
        })
   }
    
    func addpostnum(k: Int) {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("User not logged in")
            return
        }

        let userDocRef = Firestore.firestore().collection("users").document(userId)

        userDocRef.getDocument { (document: DocumentSnapshot?, error: Error?) in
            if let error = error {
                print("Error getting document: \(error)")
                return
            }

            guard let document = document, document.exists else {
                // ドキュメントが存在しない場合、新しいデータを作成します
                if k == 0 {
                    userDocRef.setData(["publicvideopostnum": 1], merge: true)
                } else if k == 1 {
                    userDocRef.setData(["membervideopostnum": 1], merge: true)
                }
                return
            }

            // ドキュメントが存在する場合
            var updateData: [String: Any] = [:]

            if k == 0 {
                if let publicvideopostnum = document.data()?["publicvideopostnum"] as? Int {
                    updateData["publicvideopostnum"] = publicvideopostnum + 1
                } else {
                    updateData["publicvideopostnum"] = 1
                }
            } else if k == 1 {
                if let membervideopostnum = document.data()?["membervideopostnum"] as? Int {
                    updateData["membervideopostnum"] = membervideopostnum + 1
                } else {
                    updateData["membervideopostnum"] = 1
                }
            }

            // データを更新
            userDocRef.updateData(updateData) { error in
                if let error = error {
                    print("Error updating document: \(error)")
                } else {
                    print("Document successfully updated")
                }
            }
        }
    }

    
    
    func posttofollower(postdata: [String:Any]){
        Firestore.firestore().collection("users").document(Auth.auth().currentUser!.uid).collection("follower").document("follower").getDocument(){ [self] (document , error) in
            if error != nil {
                return
            }else{
                if let document = document,document.exists,let data = document.data() as? [String:Bool]{
                    let followers = data.filter { $0.value }.map { $0.key }
                    var db:DocumentReference!
                    for follower in followers {
                        db = Firestore.firestore().collection("users").document(follower).collection("followpost").document()
                        db.setData(postdata)
                    }
                }
            }
        }
    }
    
    
    func uploadmovie(k:Int,now:Date,url:URL,completion : ((String?) -> Void)?) {
            let currentTimeStampInSecond = Int64(floor(now.timeIntervalSince1970 * 1000))
            let storage = Storage.storage()
            let reference = storage.reference()
            var downloadURL = "nothing"
            
            var path = ""
            if(k==0){
                path = "\(String(Auth.auth().currentUser!.uid))/video/\(currentTimeStampInSecond).mp4"
            }else if(k==1){
                path = "\(String(Auth.auth().currentUser!.uid))/comvideo/\(currentTimeStampInSecond).mp4"
            }
            let movieRef = reference.child(path)
            var moviedata: Data!
            //圧縮待ち
            do{
                moviedata = try Data(contentsOf: url)
            }catch{
                print("8888888")
                self.cantalart()
            }
            
            let uploadTask = movieRef.putData(moviedata)
            print("ee")
            
            uploadTask.observe(.success) { _ in
                
                self.grobalsemaphore.signal()
                print("2")
                print(downloadURL)
                //                semaphore2.signal()
                
                movieRef.downloadURL{ url2, error in
                    print("gg")
                    if let url2 = url2 {
                        print("成功")
                        downloadURL = url2.absoluteString
                        completion?(downloadURL)
                        do {
                            try FileManager.default.removeItem(at: url)
                        } catch {
                        }
                        
                        
                    }
                    
                    
                }
            }
            uploadTask.observe(.failure) {
                snapshot in
                
                self.grobalsemaphore.signal()
                //                semaphore2.signal()
                print("失敗")
                do {
                    try FileManager.default.removeItem(at: url)
                } catch {
                }
                self.cantalart()
                return
                //                }
            }

    }
    
    
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.view.endEditing(true)
    }
    
    @objc func keyboardhide(){
        self.view.endEditing(true)
    }
    
    
    func compressVideo(inputURL: URL, completion: @escaping (URL?) -> Void) {
        let outputURL = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString).appendingPathExtension("mp4")

        let asset = AVAsset(url: inputURL)

        guard let exportSession = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetHEVCHighestQuality) else {
            completion(nil)
            return
        }

        exportSession.outputURL = outputURL
        exportSession.outputFileType = AVFileType.mp4

        exportSession.exportAsynchronously {
            switch exportSession.status {
            case .completed:
                completion(outputURL)
            default:
                completion(nil)
            }
        }
    }
    
    
    func compression(inputURL: URL, completion: @escaping (URL?) -> Void){
        var currentTimeStampInSecond = UInt64()
        Clock.sync(completion:  { now, offset in
            currentTimeStampInSecond = UInt64(floor(now!.timeIntervalSince1970 * 1000))
        })
        
            var documentDirectoryFileURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
//            documentDirectoryFileURL = NSTemporaryDirectory()
            
            
            //②保存するためのパスを作成する
            // 作成するテキストファイルの名前
            let fileName = "\(currentTimeStampInSecond).mp4"
            

            // ディレクトリのパスにファイル名をつなげてファイルのフルパスを作る
            let path = documentDirectoryFileURL.appendingPathComponent(fileName)
            documentDirectoryFileURL = path
            
            
            
            
            
            let videoURL: URL = documentDirectoryFileURL
            let mixComposition  = AVMutableComposition()
            
            //アセットの作成
            //動画のアセットとトラックを作成
            let videoAsset: AVURLAsset = AVURLAsset(url: inputURL, options:nil)
            
            // 元の動画ファイルから、動画（音声なし）トラックの取得
            let videoTrack: AVAssetTrack = (videoAsset.tracks(withMediaType: AVMediaType.video))[0]
            
            // ベースとなる動画のコンポジション作成
            let compositionVideoTrack: AVMutableCompositionTrack! = mixComposition.addMutableTrack(withMediaType: AVMediaType.video, preferredTrackID: kCMPersistentTrackID_Invalid)
            // 動画の長さ設定
            try! compositionVideoTrack.insertTimeRange(CMTimeRangeMake(start: CMTime.zero, duration: videoAsset.duration), of: videoTrack, at: CMTime.zero)
            // 音声付きの動画か判定
            
            if videoAsset.tracks(withMediaType: AVMediaType.audio).count > 0 {
                // 音声付き動画の場合、音声を取得し設定する
                // 元の動画ファイルから、オーディオトラックの取得
                let audioTrack: AVAssetTrack = (videoAsset.tracks(withMediaType: AVMediaType.audio))[0]
                // ベースとなる音声のコンポジション作成
                let compositionAudioTrack: AVMutableCompositionTrack! = mixComposition.addMutableTrack(withMediaType: AVMediaType.audio, preferredTrackID: kCMPersistentTrackID_Invalid)
                // 音声の長さ設定
                try! compositionAudioTrack.insertTimeRange(CMTimeRangeMake(start: CMTime.zero, duration: videoAsset.duration), of: audioTrack, at: CMTime.zero)
            }
            
            // 回転方向の設定
            compositionVideoTrack.preferredTransform = videoTrack.preferredTransform
            // 動画のサイズを取得
            var videoSize: CGSize = videoTrack.naturalSize
            videoSize.width = videoSize.width/5
            videoSize.height = videoSize.height/5
            // 動画が縦の場合は「true」で、横の場合には「false」が入る
            var isPortrait: Bool = false
            // ビデオを縦横方向
            let transform: CGAffineTransform = videoTrack.preferredTransform
            // 動画が縦かどうかを判定する
            if (transform.a == 0 && transform.d == 0 && (transform.b == 1.0 || transform.b == -1.0) && (transform.c == 1.0 || transform.c == -1.0)) {
                // 動画が縦の場合
                isPortrait = true
                // 「videoSize」に設定している「高さ」と「幅」を反転させる（デフォルトが横向きのサイズの為）
                videoSize = CGSize(width: videoSize.height, height: videoSize.width)
            }
            
            // 合成用コンポジション作成
            let videoComp: AVMutableVideoComposition = AVMutableVideoComposition()
            videoComp.renderSize = videoSize
            // フレームレートの設定
            // TODO: ここの値を調整する事で、動画のフレームレートを落として、容量の削減につながる
            videoComp.frameDuration = CMTimeMake(value: 1, timescale: 30)
            // インストラクションを合成用コンポジションに設定
            let instruction: AVMutableVideoCompositionInstruction = AVMutableVideoCompositionInstruction()
            instruction.timeRange = CMTimeRangeMake(start: CMTime.zero, duration: videoAsset.duration)
            let layerInstruction: AVMutableVideoCompositionLayerInstruction = AVMutableVideoCompositionLayerInstruction.init(assetTrack: compositionVideoTrack)
            instruction.layerInstructions = [layerInstruction]
            videoComp.instructions = [instruction]
            
            if isPortrait {
                
                let FirstAssetScaleFactor: CGAffineTransform = CGAffineTransform(scaleX: 1.0, y: 1.0)
                layerInstruction.setTransform(videoTrack.preferredTransform.concatenating(FirstAssetScaleFactor), at: CMTime.zero)
            }
            
            // 動画のコンポジションをベースにAVAssetExportを生成
            let semaphore = DispatchSemaphore(value: 0)
            let assetExport = AVAssetExportSession(asset: mixComposition, presetName: AVAssetExportPresetHEVCHighestQuality)
            // 合成用コンポジションを設定
            assetExport!.videoComposition = videoComp
            var exportUrl: URL = videoURL
            assetExport!.outputFileType = AVFileType.mp4
            assetExport!.outputURL = exportUrl
            assetExport!.shouldOptimizeForNetworkUse = true
            // エクスポート実行
        assetExport!.exportAsynchronously(completionHandler: { [self]  () -> Void in
                if assetExport!.status == AVAssetExportSession.Status.failed {
                    print("sippai sita you")
                    completion(nil)
                }
                if assetExport!.status == AVAssetExportSession.Status.completed {
                    print("seikou sita yo")
                    completion(exportUrl)
                    
                }
                
            })
    }
            
    
    func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int){
        cropViewController.dismiss(animated: true, completion: nil)
        self.thumbnailsetter = 1
        self.image2 = image
        self.addimage2()
    }
    
    func cropViewController(_ cropViewController: CropViewController, didFinishCancelled cancelled: Bool){
        cropViewController.dismiss(animated: true, completion: nil)
        var configuration = PHPickerConfiguration()
        configuration.selectionLimit = 1 // 選択上限。0にすると無制限に。
        configuration.filter = .images // 取得できるメディアの種類。
//            configuration.preferredAssetRepresentationMode = .compatible

        // configuration.filter = .any([.videos,livePhotos]) // 複数種類メディア
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: false)
    }

            
     
    
    func picker(_ picker: PHPickerViewController,didFinishPicking results: [PHPickerResult]) {
        print("xxxxxxxxxxxxxxxxxxxxx")
        if results.isEmpty {
            picker.dismiss(animated: false)
            return
        }
        picker.dismiss(animated: true, completion: nil)
        if(picked == .thumbnail){
            let semaphore = DispatchSemaphore(value: 0)
            // 画像が選択されたらPickerを閉じて、選択した画像を反映
            let result = results[0]
                result.itemProvider.loadObject(ofClass: UIImage.self) {[self] item, error in
                        if let error = error {
                        } else if let image = item as? UIImage {
                            self.image2 = image
                        }
                    semaphore.signal()
                }
                semaphore.wait()
            let cropViewController = CropViewController(croppingStyle: .default, image: self.image2)
            cropViewController.delegate = self
            // アスペクト比を何でプリセットするか
            cropViewController.aspectRatioPreset = .preset16x9
            cropViewController.aspectRatioPickerButtonHidden = true
            cropViewController.resetButtonHidden = true
            cropViewController.cancelButtonHidden = false
            cropViewController.rotateButtonsHidden = true
            cropViewController.doneButtonHidden = false
            cropViewController.cropView.cropBoxResizeEnabled = false
            present(cropViewController, animated: true)
            return
        }
        self.num = 0
        self.removeAllSubviews(parentView: self.postscrollview)
        if picked == .video {
            self.CommitBtn.tintColor = .gray
            self.ActivityIndicator.startAnimating()
            plusview2.isHidden = true
            guard let provider = results.first?.itemProvider else { return }
            guard let typeIdentifier = provider.registeredTypeIdentifiers.first else { return }
            
            if provider.hasItemConformingToTypeIdentifier(typeIdentifier) {
                provider.loadFileRepresentation(forTypeIdentifier: typeIdentifier) { [self] (url, error) in
                    if let url = url {
                        if let error = error {
                            print("*** error: \(error)")
                        }
                        let fileName = "\(Int(Date().timeIntervalSince1970)).\(url.pathExtension)"
                        let newUrl = URL(fileURLWithPath: NSTemporaryDirectory() + fileName)
                        try? FileManager.default.copyItem(at: url, to: newUrl)
                        self.newurl = newUrl
                        self.videosetter = 1
                        
                        self.asset = AVURLAsset(url: self.newurl)
                        let imageGenerator = AVAssetImageGenerator(asset: self.asset)
                        imageGenerator.appliesPreferredTrackTransform = true
                        imageGenerator.requestedTimeToleranceAfter = .zero
                        imageGenerator.requestedTimeToleranceBefore = .zero
                        do {
                            let cgimage = try imageGenerator.copyCGImage(at: self.capturingTime, actualTime: nil)
                            self.image = UIImage(cgImage: cgimage)
                            self.addimage()
                        } catch {
                            print(self.asset.duration)
                            print("error desu yo")
                        }
                        
                        // ローディングインジケータの非表示
                        DispatchQueue.main.async {
                            self.ActivityIndicator.stopAnimating()
                            plusview2.isHidden = false
                        }
                    }
                }
            }
        }

//        else{
//            seter = .image
//            self.CommitBtn2.tintColor = .gray
//            self.num = 0
//            let semaphore = DispatchSemaphore(value: 0)
//            // 画像が選択されたらPickerを閉じて、選択した画像を反映
//            results.enumerated().forEach { index, result in
//                result.itemProvider.loadObject(ofClass: UIImage.self) { item, error in
//                        if let error = error {
//                            self.num += 1
//                            debugPrint(error.localizedDescription)
//                        } else if let image = item as? UIImage {
//                            self.images.append(image)
//                            print("1")
//                        }
//                    semaphore.signal()
//                }
//                semaphore.wait()
//                print("2")
//                if((results.count - self.num) == self.images.count){
//                    self.seter = .image
//                    addimage()
//                    print("3")
//                }
//            }
//        }
    }
    
    
    func addimage(){
        self.removeAllSubviews(parentView: self.postscrollview)
//        for index in 0 ..< (self.images.count){
            DispatchQueue.main.async { [self] in
                let imageView = UIImageView(frame: CGRect(x:self.imagediff/2, y:0, width: screenWidth*13/15 - self.imagediff, height: screenHeight/3))
                imageView.image = self.image
                imageView.layer.cornerRadius = imageView.frame.size.width * 0.01
                imageView.clipsToBounds = true
                imageView.contentMode = .scaleAspectFit
                imageView.translatesAutoresizingMaskIntoConstraints = false
                imageView.isUserInteractionEnabled = true
                self.postscrollview.addSubview(imageView)
                let cancelview = UIImageView()
                cancelview.image = UIImage(systemName: "multiply.circle.fill")
                cancelview.preferredSymbolConfiguration =
                UIImage.SymbolConfiguration.preferringMulticolor()
                cancelview.frame = CGRect(x:imageView.frame.size.width - screenWidth/10, y: screenWidth/25, width: screenWidth/15, height: screenWidth/15)
//                cancelview.frame = CGRect(x:screenWidth*13/15 * CGFloat(index) + imageView.frame.size.width - screenWidth/10, y: screenWidth/25, width: screenWidth/15, height: screenWidth/15)
                cancelview.tintColor = UIColor(.black)
                cancelview.isUserInteractionEnabled = true
                let tap = UITapGestureRecognizer(target: self, action: #selector(self.tapView(_:)))
                tap.delegate = self
                cancelview.tag = 1
                tap.numberOfTapsRequired = 1
                cancelview.addGestureRecognizer(tap)
                self.postscrollview.addSubview(cancelview)
//                if(seter == .video){
                    let playview = UIImageView()
                    playview.image = UIImage(systemName: "play.circle.fill")
                    playview.frame = CGRect(x: imageView.frame.size.width/2 - screenWidth/20, y: imageView.frame.size.height/2 - screenWidth/20, width: screenWidth/10, height: screenWidth/10)
                    imageView.addSubview(playview)
                    playview.tintColor = UIColor(.white)
                    let tap2 = UITapGestureRecognizer(target: self, action: #selector(self.govideo))
                    tap2.delegate = self
                    tap2.numberOfTapsRequired = 1
                    imageView.addGestureRecognizer(tap2)
//                }
            }
//        }
    }
    
    func addimage2(){
//        for index in 0 ..< (self.images.count){
            DispatchQueue.main.async { [self] in
                let imageView = UIImageView(frame: CGRect(x:0, y:0, width: screenWidth*13/15, height: screenWidth*13/15/16*9))
                imageView.image = self.image2
                imageView.clipsToBounds = true
                imageView.contentMode = .scaleAspectFit
                imageView.translatesAutoresizingMaskIntoConstraints = false
                imageView.isUserInteractionEnabled = true
                self.imageView.addSubview(imageView)
//                imageView.image = self.image2
                let cancelview = UIImageView()
                cancelview.image = UIImage(systemName: "multiply.circle.fill")
                cancelview.preferredSymbolConfiguration =
                UIImage.SymbolConfiguration.preferringMulticolor()
                cancelview.frame = CGRect(x:imageView.frame.size.width - screenWidth/10, y: screenWidth/25, width: screenWidth/15, height: screenWidth/15)
                cancelview.tintColor = UIColor(.black)
                cancelview.isUserInteractionEnabled = true
                let tap = UITapGestureRecognizer(target: self, action: #selector(self.tapView2(_:)))
                tap.delegate = self
                cancelview.tag = 2
                tap.numberOfTapsRequired = 1
                cancelview.addGestureRecognizer(tap)
                self.imageView.addSubview(cancelview)
            }
//        }
    }
    
    
    
}

extension Postvideoviewcontroller: UITextViewDelegate {
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let existingLines = textView.text.components(separatedBy: .newlines)//既に存在する改行数
        let newLines = text.components(separatedBy: .newlines)//新規改行数
        let linesAfterChange = existingLines.count + newLines.count - 1 //最終改行数。-1は編集したら必ず1改行としてカウントされるから。
        return linesAfterChange <= 25 && textView.text.count + (text.count - range.length) <= maxWordCount
    }
    
    func textViewDidChange(_ textView: UITextView) {
        let existingLines = textView.text.components(separatedBy: .newlines)//既に存在する改行数
        if existingLines.count <= 25 {
            self.wordCountLabel.text = "\(maxWordCount - textView.text.count)"
        }

        self.fitssize = self.posttext.sizeThatFits(CGSize(width: screenWidth*13/15, height: screenWidth/2))
        if(self.fitssize.height < screenWidth/2){
            textviewheight = self.posttext.frame.size.height
            self.posttext.frame = CGRect(x:screenWidth/15, y:screenWidth/7, width: screenWidth*13/15, height: self.fitssize.height)
            postscrollview.frame.origin.y = self.fitssize.height + screenWidth/7 + screenWidth*13/15/16*9 + 70
            imageView.frame.origin.y = screenWidth/7 + 40 + self.fitssize.height
            thumbnaillabel.frame.origin.y = screenWidth/7 + 20 + self.fitssize.height
            videolabel.frame.origin.y = self.fitssize.height + screenWidth/7 + screenWidth*13/15/16*9 + 50
            coinfield.frame.origin.y = self.fitssize.height + screenWidth/7 + screenWidth*13/15/16*9 + 100 + screenHeight/3
            membercoin.frame.origin.y = self.fitssize.height + screenWidth/7 + screenWidth*13/15/16*9 + 100 + screenHeight/3
            membercoin2.frame.origin.y = self.fitssize.height + screenWidth/7 + screenWidth*13/15/16*9 + 100 + screenHeight/3
        }else{
            self.posttext.frame = CGRect(x:screenWidth/15, y:screenWidth/7, width: screenWidth*13/15, height: screenWidth/2)
            postscrollview.frame.origin.y = screenWidth/2 + screenWidth/7 + screenWidth*13/15/16*9 + 70
            imageView.frame.origin.y = screenWidth/7 + 40 + screenWidth/2
            thumbnaillabel.frame.origin.y = screenWidth/7 + 20 + screenWidth/2
            videolabel.frame.origin.y = screenWidth/2 + screenWidth/7 + screenWidth*13/15/16*9 + 50
            coinfield.frame.origin.y = screenWidth/2 + screenWidth/7  + screenWidth*13/15/3*4 + 100 + screenHeight/3
            membercoin.frame.origin.y = screenWidth/2 + screenWidth/7 + screenWidth*13/15/16*9 + 100 + screenHeight/3
            membercoin2.frame.origin.y = screenWidth/2 + screenWidth/7 + screenWidth*13/15/16*9 + 100 + screenHeight/3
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






   
